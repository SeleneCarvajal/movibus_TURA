import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ApiUsersPage extends StatefulWidget {
  const ApiUsersPage({super.key});

  @override
  State<ApiUsersPage> createState() => _ApiUsersPageState();
}

class _ApiUsersPageState extends State<ApiUsersPage> {
  final ApiService api = ApiService();

  List<dynamic> items = [];
  int page = 1;
  int totalPages = 1;

  bool cargando = false;
  bool noHayMas = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _cargarPagina(); // carga inicial

    // Listener flexible: carga antes de llegar exactamente al final
    _scrollController.addListener(() {
      final pos = _scrollController.position;
      if (pos.pixels >= pos.maxScrollExtent - 200 && !cargando && !noHayMas) {
        _cargarPagina();
      }
    });
  }

  Future<void> _cargarPagina() async {
    if (cargando || noHayMas) return;

    setState(() => cargando = true);

    try {
      final data = await api.obtenerPersonajesPagina(page);

      // "info" tiene total de páginas en esta API
      final info = data['info'];
      final results = data['results'] as List<dynamic>? ?? [];

      setState(() {
        items.addAll(results);
        totalPages = info != null && info['pages'] != null ? info['pages'] as int : totalPages;
        page++;
        if (page > totalPages) noHayMas = true;
      });
    } catch (e) {
      // Si falla la petición, lo registramos y evitamos bucles infinitos
      debugPrint("Error cargando página $page: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al cargar datos: $e")),
        );
      }

    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildItem(dynamic character) {
    final name = character['name'] ?? 'Sin nombre';
    final species = character['species'] ?? '';
    final image = character['image'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: image != null
            ? CircleAvatar(backgroundImage: NetworkImage(image))
            : const CircleAvatar(child: Icon(Icons.person)),
        title: Text(name),
        subtitle: Text(species),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Personajes - Rick & Morty (API)")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: items.length + 1, // +1 para el loader o mensaje final
              itemBuilder: (context, index) {
                if (index == items.length) {
                  // zona final: loader o mensaje de "no hay más"
                  if (noHayMas) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text("No hay más datos")),
                    );
                  } else if (cargando) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else {
                    // espacio vacío mientras espera el trigger del scroll
                    return const SizedBox(height: 40);
                  }
                }

                final character = items[index];
                return _buildItem(character);
              },
            ),
          ),
        ],
      ),
    );
  }
}
