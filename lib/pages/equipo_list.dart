import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../services/equipo_service.dart';
import '../widgets/imagen_red.dart';
import '../widgets/confirmar_dialogo.dart';
import '../widgets/feedback.dart';
import 'equipo_form.dart';
import 'equipo_detail.dart';

class EquipoList extends StatefulWidget {
  const EquipoList({super.key});

  @override
  State<EquipoList> createState() => _EquipoListState();
}

class _EquipoListState extends State<EquipoList> {
  String _error = '';
  bool _cargando = false;
  List<EquipoModel> _equipos = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _cargando = true;
      _error = '';
    });

    try {
      final data = await EquipoService.getAll();
      if (mounted) setState(() => _equipos = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _abrirFormulario({EquipoModel? equipo}) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EquipoForm(equipo: equipo)),
    );
    if (guardado == true && mounted) {
      mostrarExito(context, equipo == null ? 'Equipo creado' : 'Cambios guardados');
    }
    _cargarDatos();
  }

  Future<void> _abrirDetalle(EquipoModel equipo) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EquipoDetail(equipo: equipo)),
    );
    // Al volver recargamos por si se editó o borró el equipo.
    _cargarDatos();
  }

  Future<void> _borrar(EquipoModel equipo) async {
    final confirmar = await confirmarAccion(
      context,
      titulo: 'Borrar equipo',
      mensaje: '¿Borrar el equipo "${equipo.nombre}"?\n\n'
          'Se borrarán también todos sus jugadores.',
    );

    if (!confirmar || equipo.id == null) return;

    try {
      setState(() => _cargando = true);
      await EquipoService.delete(equipo.id!);
      if (mounted) mostrarExito(context, 'Equipo borrado');
      _cargarDatos();
    } catch (e) {
      if (mounted) {
        setState(() => _cargando = false);
        mostrarError(context, 'No se pudo borrar: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        // Header de la app: marca "API - CRUD" con la sección actual debajo.
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('API - CRUD'),
            Text(
              'Equipos',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          // Pista de uso: se ve como tooltip (hover / long-press) y también al
          // tocar el icono (más descubrible en móvil).
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Selecciona un equipo para ver sus jugadores',
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    duration: Duration(seconds: 3),
                    content: Text('Selecciona un equipo para ver sus jugadores'),
                  ),
                );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Equipo'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? _VistaError(mensaje: _error, onReintentar: _cargarDatos)
              : RefreshIndicator(
                  onRefresh: _cargarDatos,
                  child: _equipos.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 96),
                            _VistaVacia(onCrear: () => _abrirFormulario()),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 88, top: 8),
                          itemCount: _equipos.length,
                          itemBuilder: (context, index) {
                            final equipo = _equipos[index];
                            return _EquipoCard(
                              equipo: equipo,
                              onTap: () => _abrirDetalle(equipo),
                              onEditar: () => _abrirFormulario(equipo: equipo),
                              onBorrar: () => _borrar(equipo),
                            );
                          },
                        ),
                ),
    );
  }
}

/// Tarjeta de un equipo con su banner de imagen.
class _EquipoCard extends StatelessWidget {
  final EquipoModel equipo;
  final VoidCallback onTap;
  final VoidCallback onEditar;
  final VoidCallback onBorrar;

  const _EquipoCard({
    required this.equipo,
    required this.onTap,
    required this.onEditar,
    required this.onBorrar,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Arma el subtítulo con los datos que existan (ciudad · estadio).
    final subtitulo = [
      if ((equipo.ciudad ?? '').isNotEmpty) equipo.ciudad,
      if ((equipo.estadio ?? '').isNotEmpty) equipo.estadio,
    ].join('  ·  ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagenRed(
              url: equipo.imagenUrl,
              height: 140,
              semanticLabel: 'Banner del equipo ${equipo.nombre ?? ''}',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          equipo.nombre ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (subtitulo.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitulo,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Editar equipo',
                    onPressed: onEditar,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    tooltip: 'Borrar equipo',
                    onPressed: onBorrar,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado vacío: mensaje amable + acción para crear el primer equipo.
class _VistaVacia extends StatelessWidget {
  final VoidCallback onCrear;

  const _VistaVacia({required this.onCrear});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_outlined, size: 64, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'Aún no hay equipos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Crea tu primer equipo para empezar.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCrear,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo equipo'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista de error con botón para reintentar.
class _VistaError extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const _VistaError({required this.mensaje, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Verifica que la API esté corriendo y que la URL en '
              'lib/config.dart sea la correcta.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
