import 'package:flutter/material.dart';

/// Diálogo de confirmación para acciones destructivas de alto impacto
/// (por ejemplo, borrar un equipo, que arrastra en cascada a sus jugadores).
///
/// El botón de confirmar usa el color de error y queda claramente separado del
/// de cancelar, para que la acción peligrosa no se ejecute por accidente.
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String textoCancelar = 'Cancelar',
  String textoConfirmar = 'Borrar',
}) async {
  final scheme = Theme.of(context).colorScheme;

  final resultado = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(textoCancelar),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(textoConfirmar),
        ),
      ],
    ),
  );

  return resultado ?? false;
}
