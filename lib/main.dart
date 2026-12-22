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
      home: const PantallaBienvenida(),
    );
  }
}

class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});

  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _opacidad;
  late final Animation<double> _escala;
  bool _navegando = false;

  static const Color _amarillo = Color(0xFFFCD116);
  static const Color _azul = Color(0xFF003893);
  static const Color _rojo = Color(0xFFCE1126);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _opacidad = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _escala = Tween<double>(begin: 0.80, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
      ),
    );

    _animController.forward();
    Future.delayed(const Duration(milliseconds: 3200), _irAlInicio);
  }

  void _irAlInicio() {
    if (_navegando || !mounted) return;
    _navegando = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PantallaInicio()),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) {
            _irAlInicio();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: _irAlInicio,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1604),
                  Color(0xFF0A0F24),
                  Color(0xFF1E080B),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(height: 6, color: _amarillo),
                      Container(height: 3, color: _azul),
                      Container(height: 3, color: _rojo),
                    ],
                  ),
                ),
                Center(
                  child: FadeTransition(
                    opacity: _opacidad,
                    child: ScaleTransition(
                      scale: _escala,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const SweepGradient(
                                colors: [_amarillo, _azul, _rojo, _amarillo],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _amarillo.withOpacity(0.35),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: _rojo.withOpacity(0.25),
                                  blurRadius: 40,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                color: Color(0xFF0D0D14),
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'logo.png',
                                  height: 120,
                                  width: 120,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [_amarillo, Colors.white, _rojo],
                            ).createShader(bounds),
                            child: const Text(
                              'NETLYD IPTV',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 72,
                              height: 44,
                              child: Column(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Container(color: _amarillo),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Container(color: _azul),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Container(color: _rojo),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [_amarillo, _azul, _rojo],
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF12121E),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Text(
                                'Created by CG',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          AnimatedBuilder(
                            animation: _animController,
                            builder: (context, _) {
                              return Container(
                                width: 180,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: _animController.value,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      gradient: const LinearGradient(
                                        colors: [_amarillo, _azul, _rojo],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Presiona OK o toca para entrar',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(height: 3, color: _rojo),
                      Container(height: 3, color: _azul),
                      Container(height: 6, color: _amarillo),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
  final TextEditingController _servidorController = TextEditingController(
    text: 'http://redworld.pro:8880',
  );
  final TextEditingController _usuarioController = TextEditingController(
    text: 'netlyd2027',
  );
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
      appBar: AppBar(
        title: Text(
          widget.serie.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _episodios.isEmpty
                  ? const Center(child: Text('No hay episodios disponibles.'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                      itemCount: _episodios.length,
                      itemBuilder: (context, index) {
                        final ep = _episodios[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: const Color(0xFF181824),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              focusColor:
                                  const Color(0xFF00BFA5).withOpacity(0.35),
                              hoverColor:
                                  const Color(0xFF00BFA5).withOpacity(0.20),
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
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.06),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00BFA5)
                                            .withOpacity(0.18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Color(0xFF00E5C3),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        ep.nombre,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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

    final urlLimpia = widget.lista[nuevoIndice].url.trim();
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(urlLimpia),
      httpHeaders: const {
        'User-Agent': 'VLC/3.0.18 LibVLC/3.0.18',
      },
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
      setState(
        () => _errorVideo = 'Error al reproducir:\n$e\n\nURL: $urlLimpia',
      );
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
      backgroundColor: const Color(0xFF14141F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: widget.lista.length,
          itemBuilder: (context, index) {
            final item = widget.lista[index];
            final seleccionado = index == _indiceActual;
            return ListTile(
              leading: Icon(
                seleccionado ? Icons.play_arrow_rounded : Icons.tv_rounded,
                color: seleccionado ? const Color(0xFF7C4DFF) : Colors.white54,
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
                          icon: const Icon(Icons.arrow_back_rounded,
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
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(
                                () => _llenarPantalla = !_llenarPantalla);
                          },
                        ),
                        IconButton(
                          tooltip: 'Lista rápida',
                          icon: const Icon(Icons.list_rounded,
                              color: Colors.white),
                          onPressed: _abrirListaRapida,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
                              icon: const Icon(Icons.skip_previous_rounded),
                              onPressed: _indiceActual > 0
                                  ? () => _cambiarCanal(-1)
                                  : null,
                            ),
                            if (!widget.esEnVivo) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                iconSize: 32,
                                color: Colors.white,
                                icon: const Icon(Icons.replay_10_rounded),
                                onPressed: () => _moverTiempo(-10),
                              ),
                            ],
                            const SizedBox(width: 12),
                            IconButton(
                              iconSize: 52,
                              color: Colors.white,
                              icon: Icon(
                                c.value.isPlaying
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_filled_rounded,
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
                                icon: const Icon(Icons.forward_10_rounded),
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
                              icon: const Icon(Icons.skip_next_rounded),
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
