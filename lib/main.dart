import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const NetlydM3uApp());
}

class NetlydM3uApp extends StatelessWidget {
  const NetlydM3uApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NETLYD IPTV',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
          surface: const Color(0xFF181824),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0D14),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF181824),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withOpacity(0.05)),
          ),
        ),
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
  final int fechaAgregado;

  ElementoStream({
    required this.id,
    required this.nombre,
    required this.url,
    this.fechaAgregado = 0,
  });
}

class SerieItem {
  final String id;
  final String nombre;
  final int fechaAgregado;

  SerieItem({
    required this.id,
    required this.nombre,
    this.fechaAgregado = 0,
  });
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

  final FocusNode _servidorFocus = FocusNode();
  final FocusNode _usuarioFocus = FocusNode();
  final FocusNode _claveFocus = FocusNode();
  final FocusNode _entrarFocus = FocusNode();

  bool _cargando = false;
  bool _ocultarClave = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarCredencialesGuardadas();
  }

  Future<void> _cargarCredencialesGuardadas() async {
    final prefs = await SharedPreferences.getInstance();
    final servidor = prefs.getString('xtream_servidor') ?? '';
    final usuario = prefs.getString('xtream_usuario') ?? '';
    final clave = prefs.getString('xtream_clave') ?? '';

    if (servidor.isNotEmpty && usuario.isNotEmpty && clave.isNotEmpty) {
      setState(() {
        _servidorController.text = servidor;
        _usuarioController.text = usuario;
        _claveController.text = clave;
      });
      await _conectarXtream();
    }
  }

  Future<void> _guardarCredenciales(
      String servidor, String usuario, String clave) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('xtream_servidor', servidor);
    await prefs.setString('xtream_usuario', usuario);
    await prefs.setString('xtream_clave', clave);
  }

  KeyEventResult _manejarFlechas(
    FocusNode node,
    KeyEvent event, {
    FocusNode? arriba,
    FocusNode? abajo,
  }) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown && abajo != null) {
        FocusScope.of(context).requestFocus(abajo);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowUp && arriba != null) {
        FocusScope.of(context).requestFocus(arriba);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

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
            final extCruda =
                item['container_extension']?.toString().trim() ?? '';
            final ext = extCruda.isEmpty ? 'mp4' : extCruda.replaceAll('.', '');
            final added = int.tryParse(item['added']?.toString() ?? '') ??
                int.tryParse(id) ??
                0;
            if (id.isNotEmpty) {
              peliculas.add(ElementoStream(
                id: id,
                nombre: nombre,
                url: '$servidor/movie/$usuario/$clave/$id.$ext',
                fechaAgregado: added,
              ));
            }
          }
          // Ordenar de la más reciente (estrenos) a la más vieja
          peliculas.sort((a, b) => b.fechaAgregado.compareTo(a.fechaAgregado));
        }
      }

      final List<SerieItem> series = [];
      if (respuestas[2].statusCode == 200) {
        final data = jsonDecode(respuestas[2].body);
        if (data is List) {
          for (final item in data) {
            final id = item['series_id']?.toString() ?? '';
            final nombre = item['name']?.toString() ?? 'Serie';
            final modified =
                int.tryParse(item['last_modified']?.toString() ?? '') ??
                    int.tryParse(id) ??
                    0;
            if (id.isNotEmpty) {
              series.add(SerieItem(
                id: id,
                nombre: nombre,
                fechaAgregado: modified,
              ));
            }
          }
          // Ordenar de la más reciente a la más vieja
          series.sort((a, b) => b.fechaAgregado.compareTo(a.fechaAgregado));
        }
      }

      if (canales.isEmpty && peliculas.isEmpty && series.isEmpty) {
        setState(() => _error =
            'No se encontró contenido. Revisa el servidor, usuario o contraseña.');
      } else {
        await _guardarCredenciales(servidor, usuario, clave);
        if (!mounted) return;
        Navigator.pushReplacement(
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

  InputDecoration _estiloCampo({
    required String label,
    required IconData icono,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icono, color: Colors.white54),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFF181824),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF7C4DFF), width: 2.5),
      ),
    );
  }

  @override
  void dispose() {
    _servidorController.dispose();
    _usuarioController.dispose();
    _claveController.dispose();
    _servidorFocus.dispose();
    _usuarioFocus.dispose();
    _claveFocus.dispose();
    _entrarFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'logo.png',
                    height: 150,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Inicia sesión para ver TV, películas y series',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Focus(
                    onKeyEvent: (node, event) => _manejarFlechas(
                      node,
                      event,
                      abajo: _usuarioFocus,
                    ),
                    child: TextField(
                      controller: _servidorController,
                      focusNode: _servidorFocus,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_usuarioFocus);
                      },
                      decoration: _estiloCampo(
                        label: 'URL del servidor',
                        icono: Icons.dns_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Focus(
                    onKeyEvent: (node, event) => _manejarFlechas(
                      node,
                      event,
                      arriba: _servidorFocus,
                      abajo: _claveFocus,
                    ),
                    child: TextField(
                      controller: _usuarioController,
                      focusNode: _usuarioFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_claveFocus);
                      },
                      decoration: _estiloCampo(
                        label: 'Usuario',
                        icono: Icons.person_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Focus(
                    onKeyEvent: (node, event) => _manejarFlechas(
                      node,
                      event,
                      arriba: _usuarioFocus,
                      abajo: _entrarFocus,
                    ),
                    child: TextField(
                      controller: _claveController,
                      focusNode: _claveFocus,
                      obscureText: _ocultarClave,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_entrarFocus);
                      },
                      decoration: _estiloCampo(
                        label: 'Contraseña',
                        icono: Icons.lock_rounded,
                        suffix: IconButton(
                          icon: Icon(
                            _ocultarClave
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            color: Colors.white54,
                          ),
                          onPressed: () {
                            setState(() => _ocultarClave = !_ocultarClave);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Focus(
                    onKeyEvent: (node, event) => _manejarFlechas(
                      node,
                      event,
                      arriba: _claveFocus,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: _cargando
                          ? const Center(child: CircularProgressIndicator())
                          : FilledButton(
                              focusNode: _entrarFocus,
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.focused)) {
                                    return const Color(0xFF9C7AFF);
                                  }
                                  return const Color(0xFF7C4DFF);
                                }),
                                foregroundColor:
                                    WidgetStateProperty.all(Colors.white),
                                side:
                                    WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.focused)) {
                                    return const BorderSide(
                                        color: Colors.white, width: 2.5);
                                  }
                                  return BorderSide.none;
                                }),
                                shape: WidgetStateProperty.all(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              onPressed: _conectarXtream,
                              child: const Text(
                                'ENTRAR',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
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
  bool _buscando = false;
  int _indiceTab = 0;

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('xtream_servidor');
    await prefs.remove('xtream_usuario');
    await prefs.remove('xtream_clave');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PantallaInicio()),
      (route) => false,
    );
  }

  Widget _botonPestana(String texto, IconData icono, int indice) {
    final activo = _indiceTab == indice;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton.icon(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return const Color(0xFF9C7AFF);
              }
              return activo
                  ? const Color(0xFF7C4DFF)
                  : const Color(0xFF181824);
            }),
            foregroundColor: WidgetStateProperty.all(Colors.white),
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return const BorderSide(color: Colors.white, width: 2.5);
              }
              return BorderSide(
                color: activo
                    ? const Color(0xFF7C4DFF)
                    : Colors.white.withOpacity(0.08),
              );
            }),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          onPressed: () => setState(() => _indiceTab = indice),
          icon: Icon(icono, size: 18),
          label: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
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

    Widget cuerpo;
    if (_indiceTab == 0) {
      cuerpo = _listaReproducible(
        context,
        canalesFiltrados,
        Icons.live_tv_rounded,
        const Color(0xFF7C4DFF),
        esEnVivo: true,
      );
    } else if (_indiceTab == 1) {
      cuerpo = _listaReproducible(
        context,
        peliculasFiltradas,
        Icons.movie_rounded,
        const Color(0xFFFF6D00),
        esEnVivo: false,
      );
    } else {
      cuerpo = seriesFiltradas.isEmpty
          ? const Center(
              child: Text(
                'No se encontraron series.',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
              itemCount: seriesFiltradas.length,
              itemBuilder: (context, index) {
                final serie = seriesFiltradas[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: const Color(0xFF181824),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      focusColor: const Color(0xFF00BFA5).withOpacity(0.35),
                      hoverColor: const Color(0xFF00BFA5).withOpacity(0.20),
                      onTap: () {
                        FocusScope.of(context).unfocus();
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF00BFA5).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.video_library_rounded,
                                color: Color(0xFF00E5C3),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                serie.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white54,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: _buscando
            ? TextField(
                controller: _busquedaController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (valor) {
                  setState(() => _textoBusqueda = valor.trim());
                },
                onSubmitted: (_) {
                  FocusScope.of(context).nextFocus();
                },
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white54),
                ),
                style: const TextStyle(color: Colors.white),
              )
            : const Text(
                'NETLYD IPTV',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_buscando ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                if (_buscando) {
                  _busquedaController.clear();
                  _textoBusqueda = '';
                }
                _buscando = !_buscando;
              });
            },
          ),
          IconButton(
            tooltip: 'Cerrar sesión y borrar datos',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: Row(
              children: [
                _botonPestana(
                  'Canales (${canalesFiltrados.length})',
                  Icons.live_tv_rounded,
                  0,
                ),
                _botonPestana(
                  'Películas (${peliculasFiltradas.length})',
                  Icons.movie_rounded,
                  1,
                ),
                _botonPestana(
                  'Series (${seriesFiltradas.length})',
                  Icons.video_library_rounded,
                  2,
                ),
              ],
            ),
          ),
          Expanded(child: cuerpo),
        ],
      ),
    );
  }

  Widget _listaReproducible(
    BuildContext context,
    List<ElementoStream> lista,
    IconData icono,
    Color colorAcento, {
    required bool esEnVivo,
  }) {
    if (lista.isEmpty) {
      return const Center(
        child: Text(
          'No se encontraron resultados.',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final item = lista[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: const Color(0xFF181824),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              focusColor: const Color(0xFF7C4DFF).withOpacity(0.35),
              hoverColor: const Color(0xFF7C4DFF).withOpacity(0.20),
              onTap: () {
                FocusScope.of(context).unfocus();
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
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorAcento.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icono, color: colorAcento),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
            ),
          ),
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
                final extCruda =
                    ep['container_extension']?.toString().trim() ?? '';
                final ext =
                    extCruda.isEmpty ? 'mp4' : extCruda.replaceAll('.', '');
                if (id.isNotEmpty) {
                  lista.add(ElementoStream(
                    id: id,
                    nombre: 'T$temporada -$titulo',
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
