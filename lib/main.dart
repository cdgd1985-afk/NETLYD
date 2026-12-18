import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      title: 'NETLYD IPTV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PantallaInicio(),
    );
  }
}

class ElementoStream {
  final String id;
  final String nombre;
  final String url;

  ElementoStream({required this.id, required this.nombre, required this.url});
}

class SerieItem {
  final String id;
  final String nombre;

  SerieItem({required this.id, required this.nombre});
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

  Future<void> _conectarXtream() async {
    var servidor = _servidorController.text.trim();
    final usuario = _usuarioController.text.trim();
    final clave = _claveController.text.trim();

    if (servidor.isEmpty || usuario.isEmpty || clave.isEmpty) {
      setState(() => _error = 'Completa servidor, usuario y contraseña.');
      return;
    }

    if (servidor.endsWith('/')) {
      servidor = servidor.substring(0, servidor.length - 1);
    }
    if (!servidor.startsWith('http://') && !servidor.startsWith('https://')) {
      servidor = 'http://$servidor';
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final baseApi =
          '$servidor/player_api.php?username=${Uri.encodeComponent(usuario)}&password=${Uri.encodeComponent(clave)}';

      final respuestas = await Future.wait([
        http.get(Uri.parse('$baseApi&action=get_live_streams')),
        http.get(Uri.parse('$baseApi&action=get_vod_streams')),
        http.get(Uri.parse('$baseApi&action=get_series')),
      ]);

      final List<ElementoStream> canales = [];
      if (respuestas[0].statusCode == 200) {
        final data = jsonDecode(respuestas[0].body);
        if (data is List) {
          for (final item in data) {
            final id = item['stream_id']?.toString() ?? '';
            final nombre = item['name']?.toString() ?? 'Canal';
            if (id.isNotEmpty) {
              canales.add(ElementoStream(
                id: id,
                nombre: nombre,
                url: '$servidor/live/$usuario/$clave/$id.ts',
              ));
            }
          }
        }
      }

      final List<ElementoStream> peliculas = [];
      if (respuestas[1].statusCode == 200) {
        final data = jsonDecode(respuestas[1].body);
        if (data is List) {
          for (final item in data) {
            final id = item['stream_id']?.toString() ?? '';
            final nombre = item['name']?.toString() ?? 'Película';
            final ext = item['container_extension']?.toString() ?? 'mp4';
            if (id.isNotEmpty) {
              peliculas.add(ElementoStream(
                id: id,
                nombre: nombre,
                url: '$servidor/movie/$usuario/$clave/$id.$ext',
              ));
            }
          }
        }
      }

      final List<SerieItem> series = [];
      if (respuestas[2].statusCode == 200) {
        final data = jsonDecode(respuestas[2].body);
        if (data is List) {
          for (final item in data) {
            final id = item['series_id']?.toString() ?? '';
            final nombre = item['name']?.toString() ?? 'Serie';
            if (id.isNotEmpty) {
              series.add(SerieItem(id: id, nombre: nombre));
            }
          }
        }
      }

      if (canales.isEmpty && peliculas.isEmpty && series.isEmpty) {
        setState(() => _error =
            'No se encontró contenido. Revisa el servidor, usuario o contraseña.');
      } else {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PantallaContenido(
              servidor: servidor,
              usuario: usuario,
              clave: clave,
              canales: canales,
              peliculas: peliculas,
              series: series,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = 'Error al conectar con el panel: $e');
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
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
                      onPressed: _conectarXtream,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text('Entrar'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class PantallaContenido extends StatefulWidget {
  final String servidor;
  final String usuario;
  final String clave;
  final List<ElementoStream> canales;
  final List<ElementoStream> peliculas;
  final List<SerieItem> series;

  const PantallaContenido({
    super.key,
    required this.servidor,
    required this.usuario,
    required this.clave,
    required this.canales,
    required this.peliculas,
    required this.series,
  });

  @override
  State<PantallaContenido> createState() => _PantallaContenidoState();
}

class _PantallaContenidoState extends State<PantallaContenido> {
  final TextEditingController _busquedaController = TextEditingController();
  String _textoBusqueda = '';

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _textoBusqueda.toLowerCase();

    final canalesFiltrados = widget.canales
        .where((c) => c.nombre.toLowerCase().contains(query))
        .toList();
    final peliculasFiltradas = widget.peliculas
        .where((p) => p.nombre.toLowerCase().contains(query))
        .toList();
    final seriesFiltradas = widget.series
        .where((s) => s.nombre.toLowerCase().contains(query))
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NETLYD IPTV'),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.live_tv),
                text: 'Canales (${canalesFiltrados.length})',
              ),
              Tab(
                icon: const Icon(Icons.movie),
                text: 'Películas (${peliculasFiltradas.length})',
              ),
              Tab(
                icon: const Icon(Icons.video_library),
                text: 'Series (${seriesFiltradas.length})',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _busquedaController,
                onChanged: (valor) {
                  setState(() => _textoBusqueda = valor.trim());
                },
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _textoBusqueda.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _busquedaController.clear();
                            setState(() => _textoBusqueda = '');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _listaReproducible(
                    context,
                    canalesFiltrados,
                    Icons.tv,
                    esEnVivo: true,
                  ),
                  _listaReproducible(
                    context,
                    peliculasFiltradas,
                    Icons.movie,
                    esEnVivo: false,
                  ),
                  seriesFiltradas.isEmpty
                      ? const Center(
                          child: Text('No se encontraron series.'),
                        )
                      : ListView.builder(
                          itemCount: seriesFiltradas.length,
                          itemBuilder: (context, index) {
                            final serie = seriesFiltradas[index];
                            return ListTile(
                              leading: const Icon(Icons.video_library),
                              title: Text(serie.nombre),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PantallaEpisodios(
                                      servidor: widget.servidor,
                                      usuario: widget.usuario,
                                      clave: widget.clave,
                                      serie: serie,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listaReproducible(
    BuildContext context,
    List<ElementoStream> lista,
    IconData icono, {
    required bool esEnVivo,
  }) {
    if (lista.isEmpty) {
      return const Center(child: Text('No se encontraron resultados.'));
    }
    return ListView.builder(
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final item = lista[index];
        return ListTile(
          leading: Icon(icono),
          title: Text(item.nombre),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PantallaReproductor(
                  lista: lista,
                  indiceInicial: index,
                  esEnVivo: esEnVivo,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class PantallaEpisodios extends StatefulWidget {
  final String servidor;
  final String usuario;
  final String clave;
  final SerieItem serie;

  const PantallaEpisodios({
    super.key,
    required this.servidor,
    required this.usuario,
    required this.clave,
    required this.serie,
  });

  @override
  State<PantallaEpisodios> createState() => _PantallaEpisodiosState();
}

class _PantallaEpisodiosState extends State<PantallaEpisodios> {
  bool _cargando = true;
  String? _error;
  List<ElementoStream> _episodios = [];

  @override
  void initState() {
    super.initState();
    _cargarEpisodios();
  }

  Future<void> _cargarEpisodios() async {
    try {
      final url =
          '${widget.servidor}/player_api.php?username=${Uri.encodeComponent(widget.usuario)}&password=${Uri.encodeComponent(widget.clave)}&action=get_series_info&series_id=${widget.serie.id}';
      final resp = await http.get(Uri.parse(url));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final List<ElementoStream> lista = [];
        if (data is Map && data['episodes'] is Map) {
          final Map episodiosPorTemp = data['episodes'];
          episodiosPorTemp.forEach((temporada, eps) {
            if (eps is List) {
              for (final ep in eps) {
                final id = ep['id']?.toString() ?? '';
                final titulo = ep['title']?.toString() ?? 'Episodio';
                final ext = ep['container_extension']?.toString() ?? 'mp4';
                if (id.isNotEmpty) {
                  lista.add(ElementoStream(
                    id: id,
                    nombre: 'T$temporada - $titulo',
                    url:
                        '${widget.servidor}/series/${widget.usuario}/${widget.clave}/$id.$ext',
                  ));
                }
              }
            }
          });
        }
        setState(() {
          _episodios = lista;
          _cargando = false;
        });
      } else {
        setState(() {
          _error = 'Error al cargar episodios (${resp.statusCode})';
          _cargando = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'No se pudieron cargar los episodios: $e';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.serie.nombre)),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _episodios.isEmpty
                  ? const Center(child: Text('No hay episodios disponibles.'))
                  : ListView.builder(
                      itemCount: _episodios.length,
                      itemBuilder: (context, index) {
                        final ep = _episodios[index];
                        return ListTile(
                          leading: const Icon(Icons.play_circle_outline),
                          title: Text(ep.nombre),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PantallaReproductor(
                                  lista: _episodios,
                                  indiceInicial: index,
                                  esEnVivo: false,
                                ),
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
  final List<ElementoStream> lista;
  final int indiceInicial;
  final bool esEnVivo;

  const PantallaReproductor({
    super.key,
    required this.lista,
    required this.indiceInicial,
    this.esEnVivo = false,
  });

  @override
  State<PantallaReproductor> createState() => _PantallaReproductorState();
}

class _PantallaReproductorState extends State<PantallaReproductor> {
  VideoPlayerController? _controller;
  late int _indiceActual;
  bool _inicializado = false;
  bool _mostrarControles = true;
  bool _llenarPantalla = false;
  String? _errorVideo;

  ElementoStream get _actual => widget.lista[_indiceActual];

  @override
  void initState() {
    super.initState();
    _indiceActual = widget.indiceInicial;
    // Oculta la barra de estado y navegación del sistema para más espacio
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _cargarStream(_indiceActual);
  }

  Future<void> _cargarStream(int nuevoIndice) async {
    final anterior = _controller;
    anterior?.removeListener(_actualizarUI);

    setState(() {
      _indiceActual = nuevoIndice;
      _inicializado = false;
      _errorVideo = null;
    });

    await anterior?.dispose();

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.lista[nuevoIndice].url),
    );
    _controller = controller;
    controller.addListener(_actualizarUI);

    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() => _inicializado = true);
      await controller.play();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorVideo = 'Error al reproducir: $e');
    }
  }

  void _cambiarCanal(int direccion) {
    final nuevo = _indiceActual + direccion;
    if (nuevo >= 0 && nuevo < widget.lista.length) {
      _cargarStream(nuevo);
    }
  }

  void _abrirListaRapida() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) {
        return ListView.builder(
          itemCount: widget.lista.length,
          itemBuilder: (context, index) {
            final item = widget.lista[index];
            final seleccionado = index == _indiceActual;
            return ListTile(
              leading: Icon(
                seleccionado ? Icons.play_arrow : Icons.tv,
                color: seleccionado ? Colors.deepPurpleAccent : Colors.white70,
              ),
              title: Text(
                item.nombre,
                style: TextStyle(
                  color: seleccionado ? Colors.white : Colors.white70,
                  fontWeight:
                      seleccionado ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                if (index != _indiceActual) {
                  _cargarStream(index);
                }
              },
            );
          },
        );
      },
    );
  }

  void _actualizarUI() {
    if (mounted) {
      setState(() {});
    }
  }

  void _moverTiempo(int segundos) {
    final c = _controller;
    if (c == null || !_inicializado) return;
    final actual = c.value.position;
    final total = c.value.duration;
    var nuevo = actual + Duration(seconds: segundos);
    if (nuevo < Duration.zero) {
      nuevo = Duration.zero;
    } else if (total > Duration.zero && nuevo > total) {
      nuevo = total;
    }
    c.seekTo(nuevo);
  }

  String _formatearDuracion(Duration d) {
    String dosDigitos(int n) => n.toString().padLeft(2, '0');
    final horas = d.inHours;
    final minutos = dosDigitos(d.inMinutes.remainder(60));
    final segundos = dosDigitos(d.inSeconds.remainder(60));
    if (horas > 0) {
      return '$horas:$minutos:$segundos';
    }
    return '$minutos:$segundos';
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller?.removeListener(_actualizarUI);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final posicion =
        (_inicializado && c != null) ? c.value.position : Duration.zero;
    final duracion =
        (_inicializado && c != null) ? c.value.duration : Duration.zero;
    final maxSegundos =
        duracion.inSeconds > 0 ? duracion.inSeconds.toDouble() : 1.0;
    final posSegundos = posicion.inSeconds.toDouble().clamp(0.0, maxSegundos);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          setState(() => _mostrarControles = !_mostrarControles);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video a pantalla completa con opción de ajustar o llenar
            Center(
              child: _errorVideo != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _errorVideo!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : (_inicializado && c != null)
                      ? SizedBox.expand(
                          child: FittedBox(
                            fit: _llenarPantalla
                                ? BoxFit.cover
                                : BoxFit.contain,
                            child: SizedBox(
                              width: c.value.size.width > 0
                                  ? c.value.size.width
                                  : 1280,
                              height: c.value.size.height > 0
                                  ? c.value.size.height
                                  : 720,
                              child: VideoPlayer(c),
                            ),
                          ),
                        )
                      : const CircularProgressIndicator(),
            ),

            // Barra superior flotante
            if (_mostrarControles)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            _actual.nombre,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: _llenarPantalla
                              ? 'Ajustar a pantalla'
                              : 'Llenar pantalla',
                          icon: Icon(
                            _llenarPantalla
                                ? Icons.fullscreen_exit
                                : Icons.fullscreen,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(
                                () => _llenarPantalla = !_llenarPantalla);
                          },
                        ),
                        IconButton(
                          tooltip: 'Lista rápida',
                          icon: const Icon(Icons.list, color: Colors.white),
                          onPressed: _abrirListaRapida,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Controles inferiores flotantes
            if (_mostrarControles && _inicializado && c != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!widget.esEnVivo && duracion.inSeconds > 0) ...[
                          Slider(
                            value: posSegundos,
                            min: 0,
                            max: maxSegundos,
                            onChanged: (valor) {
                              c.seekTo(Duration(seconds: valor.toInt()));
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatearDuracion(posicion),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  _formatearDuracion(duracion),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Anterior',
                              iconSize: 34,
                              color: _indiceActual > 0
                                  ? Colors.white
                                  : Colors.white38,
                              icon: const Icon(Icons.skip_previous),
                              onPressed: _indiceActual > 0
                                  ? () => _cambiarCanal(-1)
                                  : null,
                            ),
                            if (!widget.esEnVivo) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                iconSize: 32,
                                color: Colors.white,
                                icon: const Icon(Icons.replay_10),
                                onPressed: () => _moverTiempo(-10),
                              ),
                            ],
                            const SizedBox(width: 12),
                            IconButton(
                              iconSize: 48,
                              color: Colors.white,
                              icon: Icon(
                                c.value.isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_filled,
                              ),
                              onPressed: () {
                                setState(() {
                                  c.value.isPlaying ? c.pause() : c.play();
                                });
                              },
                            ),
                            if (!widget.esEnVivo) ...[
                              const SizedBox(width: 12),
                              IconButton(
                                iconSize: 32,
                                color: Colors.white,
                                icon: const Icon(Icons.forward_10),
                                onPressed: () => _moverTiempo(10),
                              ),
                            ],
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Siguiente',
                              iconSize: 34,
                              color: _indiceActual < widget.lista.length - 1
                                  ? Colors.white
                                  : Colors.white38,
                              icon: const Icon(Icons.skip_next),
                              onPressed:
                                  _indiceActual < widget.lista.length - 1
                                      ? () => _cambiarCanal(1)
                                      : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
