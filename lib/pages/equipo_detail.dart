import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../models/jugador_model.dart';
import '../services/equipo_service.dart';
import '../services/jugador_service.dart';
import '../widgets/imagen_red.dart';
import '../widgets/feedback.dart';
import 'equipo_form.dart';
import 'jugador_form.dart';

class EquipoDetail extends StatefulWidget {
  final EquipoModel equipo;

  const EquipoDetail({super.key, required this.equipo});

  @override
  State<EquipoDetail> createState() => _EquipoDetailState();
}

class _EquipoDetailState extends State<EquipoDetail> {
  late EquipoModel _equipo;
  List<JugadorModel> _jugadores = [];
  bool _cargando = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _equipo = widget.equipo;
    _cargarJugadores();
  }

  Future<void> _cargarJugadores() async {
    if (_equipo.id == null) return;
    setState(() {
      _cargando = true;
      _error = '';
    });
    try {
      final data = await EquipoService.getJugadores(_equipo.id!);
      if (mounted) setState(() => _jugadores = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _editarEquipo() async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EquipoForm(equipo: _equipo)),
    );
    if (guardado == true && mounted) {
      mostrarExito(context, 'Cambios guardados');
    }
    // Volver a leer el equipo por si cambiaron sus datos.
    if (_equipo.id != null) {
      try {
        final actualizado = await EquipoService.getById(_equipo.id!);
        if (mounted) setState(() => _equipo = actualizado);
      } catch (_) {
        // Si falla la recarga, dejamos los datos que ya teníamos.
      }
    }
  }

  Future<void> _abrirFormularioJugador({JugadorModel? jugador}) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => JugadorForm(
          jugador: jugador,
          equipoIdInicial: _equipo.id,
        ),
      ),
    );
    if (guardado == true && mounted) {
      mostrarExito(context, jugador == null ? 'Jugador creado' : 'Cambios guardados');
    }
    _cargarJugadores();
  }

  /// Borrado optimista con opción de deshacer: quitamos el jugador de la lista
  /// al instante y solo confirmamos el borrado en la API cuando el SnackBar se
  /// cierra sin que el usuario pulse "Deshacer".
  void _borrarJugador(JugadorModel jugador) {
    if (jugador.id == null) return;

    final index = _jugadores.indexOf(jugador);
    setState(() => _jugadores.remove(jugador));

    var deshacer = false;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: Text('Se borró a ${jugador.nombre}'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            deshacer = true;
            if (mounted) {
              setState(() => _jugadores.insert(
                    index.clamp(0, _jugadores.length),
                    jugador,
                  ));
            }
          },
        ),
      ),
    );

    controller.closed.then((_) async {
      if (deshacer) return;
      try {
        await JugadorService.delete(jugador.id!);
      } catch (e) {
        // Si la API falla, devolvemos el jugador a la lista y avisamos.
        if (mounted) {
          setState(() => _jugadores.insert(
                index.clamp(0, _jugadores.length),
                jugador,
              ));
          mostrarError(context, 'No se pudo borrar a ${jugador.nombre}: $e');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_equipo.nombre ?? 'Equipo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar equipo',
            onPressed: _editarEquipo,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormularioJugador(),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Jugador'),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarJugadores,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            // Banner del equipo.
            ImagenRed(
              url: _equipo.imagenUrl,
              height: 200,
              semanticLabel: 'Banner del equipo ${_equipo.nombre ?? ''}',
            ),
            _InfoEquipo(equipo: _equipo),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Jugadores (${_jugadores.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (_cargando)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: Text(_error)),
              )
            else if (_jugadores.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Este equipo no tiene jugadores.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ..._jugadores.map(
                (jugador) => _JugadorTile(
                  jugador: jugador,
                  onEditar: () => _abrirFormularioJugador(jugador: jugador),
                  onBorrar: () => _borrarJugador(jugador),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bloque con la información del equipo (ciudad, estadio, fundación).
class _InfoEquipo extends StatelessWidget {
  final EquipoModel equipo;

  const _InfoEquipo({required this.equipo});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filas = <Widget>[];

    void agregar(IconData icono, String? valor) {
      if (valor == null || valor.trim().isEmpty) return;
      filas.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icono, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(valor)),
            ],
          ),
        ),
      );
    }

    agregar(Icons.location_city, equipo.ciudad);
    agregar(Icons.stadium_outlined, equipo.estadio);
    agregar(Icons.calendar_today, equipo.fundacion?.toString());

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            equipo.nombre ?? '',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (filas.isEmpty)
            Text(
              'Sin información adicional.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            )
          else
            ...filas,
        ],
      ),
    );
  }
}

/// Fila de un jugador con su foto. Las acciones (editar / borrar) van en un
/// menú de desbordamiento para no saturar el área táctil de la fila.
class _JugadorTile extends StatelessWidget {
  final JugadorModel jugador;
  final VoidCallback onEditar;
  final VoidCallback onBorrar;

  const _JugadorTile({
    required this.jugador,
    required this.onEditar,
    required this.onBorrar,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final detalle = [
      if ((jugador.posicion ?? '').isNotEmpty) jugador.posicion,
      if ((jugador.nacionalidad ?? '').isNotEmpty) jugador.nacionalidad,
    ].join('  ·  ');

    return ListTile(
      leading: ClipOval(
        child: ImagenRed(
          url: jugador.imagenUrl,
          width: 48,
          height: 48,
          iconoVacio: Icons.person,
          semanticLabel: 'Foto de ${jugador.nombre ?? 'jugador'}',
        ),
      ),
      title: Text(jugador.nombre ?? ''),
      subtitle: detalle.isEmpty ? null : Text(detalle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (jugador.dorsal != null)
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${jugador.dorsal}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Más acciones',
            onSelected: (value) {
              if (value == 'editar') onEditar();
              if (value == 'borrar') onBorrar();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'editar',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Editar'),
                ),
              ),
              PopupMenuItem(
                value: 'borrar',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline, color: scheme.error),
                  title: Text('Borrar', style: TextStyle(color: scheme.error)),
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: onEditar,
    );
  }
}
