import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

void main() {
  runApp(const NetlydM3uApp());
}

class NetlydM3uApp extends StatelessWidget {
  const NetlydM3uApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NETLYD M3U',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PantallaInicio(),
    );
  }
}

class CanalM3u {
  final String nombre;
  final String url;

  CanalM3u({required this.nombre, required this.url});
}

class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  final TextEditingController _servidorController = TextEditingController();
  final TextEditingController _usuarioController = TextEditingController();
  final TextEditingController _claveController = TextEditingController();
  bool _cargando = false;
  String? _error;

  Future<void> _cargarXtream() async {
    var servidor = _servidorController.text.trim();
    final usuario = _usuarioController.text.trim();
    final clave = _claveController.text.trim();

    if (servidor.isEmpty || usuario.isEmpty || clave.isEmpty) {
      setState(() => _error = 'Completa servidor, usuario y contraseña.');
      return;
    }

    // Quita la barra final si el usuario la escribió
    if (servidor.endsWith('/')) {
      servidor = servidor.substring(0, servidor.length - 1);
    }
    // Agrega http:// si no lo incluye
    if (!servidor.startsWith('http://') && !servidor.startsWith('https://')) {
      servidor = 'http://$servidor';
    }

    final urlTexto =
        '$servidor/get.php?username=${Uri.encodeComponent(usuario)}&password=${Uri.encodeComponent(clave)}&type=m3u_plus&output=mpegts';

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final respuesta = await http.get(Uri.parse(urlTexto));
      if (respuesta.statusCode == 200) {
        final canales = _parsearM3u(respuesta.body);
        if (canales.isEmpty) {
          setState(() => _error =
              'No se encontraron canales. Revisa tu usuario o contraseña.');
        } else {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PantallaCanales(canales: canales),
            ),
          );
        }
      } else {
        setState(() => _error = 'Error del servidor: ${respuesta.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'No se pudo conectar con el servidor: $e');
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  List<CanalM3u> _parsearM3u(String contenido) {
    final lineas = contenido.split(RegExp(r'\r?\n'));
    final List<CanalM3u> canales = [];
    String? nombreActual;

    for (final linea in lineas) {
      final limpia = linea.trim();
      if (limpia.startsWith('#EXTINF:')) {
        final comaIndex = limpia.lastIndexOf(',');
        nombreActual = comaIndex != -1
            ? limpia.substring(comaIndex + 1).trim()
            : 'Canal sin nombre';
      } else if (limpia.isNotEmpty && !limpia.startsWith('#')) {
        canales.add(
          CanalM3u(
            nombre: nombreActual ?? 'Canal ${canales.length + 1}',
            url: limpia,
          ),
        );
        nombreActual = null;
      }
    }
    return canales;
  }

  @override
  void dispose() {
    _servidorController.dispose();
    _usuarioController.dispose();
    _claveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NETLYD - Xtream Codes'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'logo.png',
                height: 160,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _servidorController,
                decoration: const InputDecoration(
                  labelText: 'URL del servidor (ej. http://tu-panel.com:8080)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _usuarioController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _claveController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              _cargando
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _cargarXtream,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text('Cargar Canales'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class PantallaCanales extends StatelessWidget {
  final List<CanalM3u> canales;

  const PantallaCanales({super.key, required this.canales});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Canales (${canales.length})'),
      ),
      body: ListView.builder(
        itemCount: canales.length,
        itemBuilder: (context, index) {
          final canal = canales[index];
          return ListTile(
            leading: const Icon(Icons.tv),
            title: Text(canal.nombre),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PantallaReproductor(canal: canal),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PantallaReproductor extends StatefulWidget {
  final CanalM3u canal;

  const PantallaReproductor({super.key, required this.canal});

  @override
  State<PantallaReproductor> createState() => _PantallaReproductorState();
}

class _PantallaReproductorState extends State<PantallaReproductor> {
  late VideoPlayerController _controller;
  bool _inicializado = false;
  String? _errorVideo;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.canal.url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _inicializado = true);
        _controller.play();
      }).catchError((e) {
        if (!mounted) return;
        setState(() => _errorVideo = 'Error al reproducir el canal: $e');
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.canal.nombre),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: _errorVideo != null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _errorVideo!,
                  style: const TextStyle(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              )
            : _inicializado
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const CircularProgressIndicator(),
      ),
      floatingActionButton: _inicializado
          ? FloatingActionButton(
              onPressed: () {
                setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                });
              },
              child: Icon(
                _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              ),
            )
          : null,
    );
  }
}
