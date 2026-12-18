import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Reproductor M3U',
    home: PantallaInicio(),
  ));
}

// 1. Modelo de datos
class Canal {
  final String nombre;
  final String url;
  final String? logo;
  final String? grupo;

  Canal({
    required this.nombre,
    required this.url,
    this.logo,
    this.grupo,
  });
}

// 2. Lector (Parser) M3U
List<Canal> parsearM3U(String contenido) {
  List<Canal> canales = [];
  List<String> lineas = contenido.split('\n');

  String? nombreTemporal;
  String? logoTemporal;
  String? grupoTemporal;

  for (String linea in lineas) {
    linea = linea.trim();
    if (linea.startsWith('#EXTINF')) {
      nombreTemporal = linea.split(',').last.trim();
      logoTemporal = RegExp(r'tvg-logo="([^"]*)"').firstMatch(linea)?.group(1);
      grupoTemporal = RegExp(r'group-title="([^"]*)"').firstMatch(linea)?.group(1);
    } else if (linea.startsWith('http') && nombreTemporal != null) {
      canales.add(Canal(
        nombre: nombreTemporal,
        url: linea,
        logo: logoTemporal,
        grupo: grupoTemporal,
      ));
      nombreTemporal = null;
      logoTemporal = null;
      grupoTemporal = null;
    }
  }
  return canales;
}

// 3. Descarga desde URL
Future<List<Canal>> cargarCanalesDesdeUrl(String url) async {
  final respuesta = await http.get(Uri.parse(url));
  if (respuesta.statusCode == 200) {
    return parsearM3U(respuesta.body);
  } else {
    throw Exception('Error HTTP: ${respuesta.statusCode}');
  }
}

// 4. Agrupador por categorías
Map<String, List<Canal>> agruparPorCategoria(List<Canal> canales) {
  Map<String, List<Canal>> agrupados = {};
  for (var canal in canales) {
    final categoria = (canal.grupo != null && canal.grupo!.isNotEmpty)
        ? canal.grupo!
        : 'Otros';
    agrupados.putIfAbsent(categoria, () => []).add(canal);
  }
  return agrupados;
}

// 5. Pantalla de Inicio
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  final TextEditingController _urlController = TextEditingController();
  bool _cargando = false;

  Future<void> _cargarLista() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    setState(() => _cargando = true);
    try {
      List<Canal> canales = await cargarCanalesDesdeUrl(url);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PantallaLista(canales: canales),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cargar: $e')),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reproductor M3U')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Pega la URL de tu panel',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            _cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _cargarLista,
                    child: const Text('Cargar Canales'),
                  ),
          ],
        ),
      ),
    );
  }
}

// 6. Pantalla de Canales por Categoría
class PantallaLista extends StatelessWidget {
  final List<Canal> canales;
  const PantallaLista({super.key, required this.canales});

  @override
  Widget build(BuildContext context) {
    final agrupados = agruparPorCategoria(canales);
    final categorias = agrupados.keys.toList();

    return Scaffold(
      appBar: AppBar(title: Text('Canales (${canales.length})')),
      body: ListView.builder(
        itemCount: categorias.length,
        itemBuilder: (context, index) {
          final nombreCat = categorias[index];
          final listaCanales = agrupados[nombreCat]!;

          return ExpansionTile(
            title: Text('$nombreCat (${listaCanales.length})'),
            children: listaCanales.map((canal) {
              return ListTile(
                leading: canal.logo != null && canal.logo!.isNotEmpty
                    ? Image.network(
                        canal.logo!,
                        width: 40,
                        errorBuilder: (_, __, ___) => const Icon(Icons.tv),
                      )
                    : const Icon(Icons.tv),
                title: Text(canal.nombre),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PantallaReproductor(canal: canal),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// 7. Pantalla de Reproducción (Play/Pausa)
class PantallaReproductor extends StatefulWidget {
  final Canal canal;
  const PantallaReproductor({super.key, required this.canal});

  @override
  State<PantallaReproductor> createState() => _PantallaReproductorState();
}

class _PantallaReproductorState extends State<PantallaReproductor> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.canal.url))
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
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
      appBar: AppBar(title: Text(widget.canal.nombre)),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : const CircularProgressIndicator(),
      ),
      floatingActionButton: FloatingActionButton(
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
      ),
    );
  }
}
