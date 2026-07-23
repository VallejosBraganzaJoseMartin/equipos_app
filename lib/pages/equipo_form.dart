import 'dart:async';
import 'package:flutter/material.dart';
import '../models/equipo_model.dart';
import '../services/equipo_service.dart';
import '../widgets/imagen_red.dart';
import '../widgets/feedback.dart';

class EquipoForm extends StatefulWidget {
  final EquipoModel? equipo;

  const EquipoForm({super.key, this.equipo});

  @override
  State<EquipoForm> createState() => _EquipoFormState();
}

class _EquipoFormState extends State<EquipoForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _ciudadController = TextEditingController();
  final _estadioController = TextEditingController();
  final _fundacionController = TextEditingController();
  final _imagenUrlController = TextEditingController();
  bool _guardando = false;

  // Vista previa del banner: se actualiza con "debounce" para no re-descargar
  // la imagen en cada tecla mientras se escribe la URL.
  Timer? _debounce;
  String _previewUrl = '';

  bool get _esEdicion => widget.equipo != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final e = widget.equipo!;
      _nombreController.text = e.nombre ?? '';
      _ciudadController.text = e.ciudad ?? '';
      _estadioController.text = e.estadio ?? '';
      _fundacionController.text = e.fundacion?.toString() ?? '';
      _imagenUrlController.text = e.imagenUrl ?? '';
      _previewUrl = e.imagenUrl ?? '';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nombreController.dispose();
    _ciudadController.dispose();
    _estadioController.dispose();
    _fundacionController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  void _onUrlChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _previewUrl = value.trim());
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final fundacionTexto = _fundacionController.text.trim();
      final equipo = EquipoModel(
        id: widget.equipo?.id,
        nombre: _nombreController.text.trim(),
        ciudad: _ciudadController.text.trim(),
        estadio: _estadioController.text.trim(),
        fundacion: fundacionTexto.isEmpty ? null : int.tryParse(fundacionTexto),
        imagenUrl: _imagenUrlController.text.trim(),
      );

      if (_esEdicion) {
        await EquipoService.update(widget.equipo!.id!, equipo);
      } else {
        await EquipoService.create(equipo);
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
        title: Text(_esEdicion ? 'Editar equipo' : 'Nuevo equipo'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Vista previa del banner a partir de la URL escrita.
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ImagenRed(
                    url: _previewUrl,
                    height: 150,
                    semanticLabel: 'Vista previa del banner del equipo',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nombre *',
                    prefixIcon: Icon(Icons.shield_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa el nombre del equipo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ciudadController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Ciudad',
                    prefixIcon: Icon(Icons.location_city),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _estadioController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Estadio',
                    prefixIcon: Icon(Icons.stadium_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _fundacionController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Año de fundación',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final n = int.tryParse(value.trim());
                    if (n == null) return 'Ingresa un año válido';
                    if (n < 1800 || n > 2100) {
                      return 'Ingresa un año entre 1800 y 2100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imagenUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL de la imagen (banner)',
                    hintText: 'https://...',
                    helperText: 'La vista previa se actualiza al terminar de escribir.',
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
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_esEdicion ? 'Guardar cambios' : 'Crear equipo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
