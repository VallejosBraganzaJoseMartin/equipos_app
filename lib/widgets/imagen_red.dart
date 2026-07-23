import 'package:flutter/material.dart';

/// Muestra una imagen a partir de una URL, manejando los tres casos:
///  - URL vacía o nula  -> icono de "sin imagen".
///  - Cargando           -> indicador de progreso.
///  - Error al cargar    -> icono de "sin imagen".
///
/// Se usa tanto para los banners de los equipos como para las fotos de los
/// jugadores (recortándola con ClipOval / ClipRRect desde afuera).
///
/// Los colores del marcador se toman del [ColorScheme] del tema, para que
/// funcione bien tanto en modo claro como oscuro.
class ImagenRed extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData iconoVacio;

  /// Descripción para lectores de pantalla (accesibilidad).
  final String? semanticLabel;

  const ImagenRed({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconoVacio = Icons.image_not_supported_outlined,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget marcador() {
      final contenido = Container(
        width: width,
        height: height,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(iconoVacio, color: scheme.onSurfaceVariant, size: 40),
      );
      // Si hay descripción, la exponemos como imagen a los lectores de pantalla.
      return semanticLabel == null
          ? contenido
          : Semantics(label: semanticLabel, image: true, child: contenido);
    }

    if (url == null || url!.trim().isEmpty) {
      return marcador();
    }

    return Image.network(
      url!,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => marcador(),
    );
  }
}
