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

    if (servidor.isNotEmpty || usuario.isNotEmpty || clave.isNotEmpty) {
      setState(() {
        _servidorController.text = servidor;
        _usuarioController.text = usuario;
        _claveController.text = clave;
      });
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
        http.get(Uri.parse('$baseApi&action=get_series')), ]);        final List<ElementoStream> canales = []; if (respuestas[0].statusCode == 200) { final data = jsonDecode(respuestas[0].body); if (data is List) { for (final item in data) { final id = item['stream_id']?.toString() ?? ''; final nombre = item['name']?.toString() ?? 'Canal'; if (id.isNotEmpty) { canales.add(ElementoStream( id: id, nombre: nombre, url: '$
