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

  // Colores oficiales de la bandera de Colombia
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

    // Avanza automáticamente al login después de 3.2 segundos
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
                // Franja tricolor superior decorativa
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

                // Contenido principal animado
                Center(
                  child: FadeTransition(
                    opacity: _opacidad,
                    child: ScaleTransition(
                      scale: _escala,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo con resplandor tricolor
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

                          // Título NETLYD IPTV con degradado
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

                          // Bandera de Colombia (proporción 2:1:1)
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

                          // Etiqueta "Created by CG" con borde tricolor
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

                          // Barra de carga tricolor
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

                // Franja tricolor inferior decorativa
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
  final List<ElementoStream
