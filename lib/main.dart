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
    } catch
