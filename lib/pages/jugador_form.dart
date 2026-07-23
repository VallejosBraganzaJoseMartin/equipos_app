import 'dart:async';
import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../models/jugador_model.dart';
import '../services/equipo_service.dart';
import '../services/jugador_service.dart';
import '../widgets/imagen_red.dart';
import '../widgets/feedback.dart';

class JugadorForm extends StatefulWidget {
  final JugadorModel? jugador;

  /// Equipo preseleccionado cuando se crea un jugador desde el detalle.
  final int? equipoIdInicial;

  const JugadorForm({super.key, this.jugador, this.equipoIdInicial});

  @override
  State<JugadorForm> createState() => _JugadorFormState();
}

class _JugadorFormState extends State<JugadorForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _posicionController = TextEditingController();
  final _dorsalController = TextEditingController();
  final _nacionalidadController = TextEditingController();
  final _imagenUrlController = TextEditingController();

  List<EquipoModel> _equipos = [];
  int? _equipoIdSeleccionado;
  bool _cargandoEquipos = true;
  bool _guardando = false;
  String _errorCarga = '';

  // Vista previa de la foto con "debounce" (no re-descarga en cada tecla).
  Timer? _debounce;
  String _previewUrl = '';

  bool get _esEdicion => widget.jugador != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final j = widget.jugador!;
      _nombreController.text = j.nombre ?? '';
      _posicionController.text = j.posicion ?? '';
      _dorsalController.text = j.dorsal?.toString() ?? '';
      _nacionalidadController.text = j.nacionalidad ?? '';
      _imagenUrlController.text = j.imagenUrl ?? '';
      _previewUrl = j.imagenUrl ?? '';
      _equipoIdSeleccionado = j.equipoId;
    } else {
      _equipoIdSeleccionado = widget.equipoIdInicial;
    }
    _cargarEquipos();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nombreController.dispose();
    _posicionController.dispose();
    _dorsalController.dispose();
    _nacionalidadController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  void _onUrlChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _previewUrl = value.trim());
    });
  }

  Future<void> _cargarEquipos() async {
    setState(() {
      _cargandoEquipos = true;
      _errorCarga = '';
    });
    try {
      final data = await EquipoService.getAll();
      if (!mounted) return;
      setState(() {
        _equipos = data;
        // Si el equipo preseleccionado ya no está, no dejamos un valor inválido.
        final existe = data.any((e) => e.id == _equipoIdSeleccionado);
        if (!existe) _equipoIdSeleccionado = null;
      });
    } catch (e) {
      if (mounted) setState(() => _errorCarga = e.toString());
    } finally {
      if (mounted) setState(() => _cargandoEquipos = false);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final dorsalTexto = _dorsalController.text.trim();
      final jugador = JugadorModel(
        id: widget.jugador?.id,
        equipoId: _equipoIdSeleccionado,
        nombre: _nombreController.text.trim(),
        posicion: _posicionController.text.trim(),
        dorsal: dorsalTexto.isEmpty ? null : int.tryParse(dorsalTexto),
        nacionalidad: _nacionalidadController.text.trim(),
        imagenUrl: _imagenUrlController.text.trim(),
      );

      if (_esEdicion) {
        await JugadorService.update(widget.jugador!.id!, jugador);
      } else {
        await JugadorService.create(jugador);
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        mostrarError(context, 'No se pudo guardar: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar jugador' : 'Nuevo jugador'),
      ),
      body: _cargandoEquipos
          ? const Center(child: CircularProgressIndicator())
          : _errorCarga.isNotEmpty
              ? _ErrorCargaEquipos(
                  mensaje: _errorCarga,
                  onReintentar: _cargarEquipos,
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Vista previa de la foto (circular) a partir de la URL.
                          Center(
                            child: ClipOval(
                              child: ImagenRed(
                                url: _previewUrl,
                                width: 110,
                                height: 110,
                                iconoVacio: Icons.person,
                                semanticLabel: 'Vista previa de la foto del jugador',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            initialValue: _equipoIdSeleccionado,
                            decoration: const InputDecoration(
                              labelText: 'Equipo *',
                              prefixIcon: Icon(Icons.shield_outlined),
                            ),
                            items: _equipos
                                .map(
                                  (e) => DropdownMenuItem<int>(
                                    value: e.id,
                                    child: Text(e.nombre ?? ''),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _equipoIdSeleccionado = value),
                            validator: (value) =>
                                value == null ? 'Selecciona un equipo' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nombreController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nombre *',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Por favor ingresa el nombre del jugador';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _posicionController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Posición',
                              hintText: 'Portero, Defensa, Delantero...',
                              prefixIcon: Icon(Icons.sports_soccer),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _dorsalController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Dorsal',
                              prefixIcon: Icon(Icons.tag),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final n = int.tryParse(value.trim());
                              if (n == null) return 'Ingresa un número válido';
                              if (n < 0 || n > 999) {
                                return 'Ingresa un dorsal entre 0 y 999';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nacionalidadController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nacionalidad',
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _imagenUrlController,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: 'URL de la imagen (foto)',
                              hintText: 'https://...',
                              helperText:
                                  'La vista previa se actualiza al terminar de escribir.',
                              prefixIcon: Icon(Icons.image_outlined),
                            ),
                            onChanged: _onUrlChanged,
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _guardando ? null : _guardar,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _guardando
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _esEdicion
                                        ? 'Guardar cambios'
                                        : 'Crear jugador',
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

/// Vista de error cuando no se pudo cargar la lista de equipos del selector.
class _ErrorCargaEquipos extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const _ErrorCargaEquipos({required this.mensaje, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            const Text(
              'No se pudieron cargar los equipos',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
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
