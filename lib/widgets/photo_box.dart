import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Muestra la fotografía guardada o un espacio de color con una descripción
/// cuando todavía no hay una imagen disponible.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    this.label,
    this.width,
    this.height,
    this.aspectRatio,
    this.radius = 14,
    this.large = false,
  });

  // Contiene la fotografía codificada o el texto que se mostrará si no hay imagen.
  final String? label;

  final double? width;
  final double? height;
  final double? aspectRatio;
  final double radius;
  final bool large;

  // Colores utilizados como fondo cuando no hay una fotografía disponible.
  static const _tones = [
    Color(0xFFF3D9C9),
    Color(0xFFEBD8B5),
    Color(0xFFD9E3D0),
    Color(0xFFE6D2C3),
    Color(0xFFDCD3E3),
    Color(0xFFF0CFC4),
  ];

  // Guarda las imágenes ya convertidas para evitar decodificarlas nuevamente.
  static final Map<String, Uint8List> _cache = {};

  // Convierte el texto Base64 en bytes para poder mostrar la fotografía.
  static Uint8List? _bytesOf(String value) {
    // Comprueba que el contenido corresponda a una imagen.
    if (!value.startsWith('data:image')) return null;

    // Busca si la imagen ya fue convertida anteriormente.
    final cached = _cache[value];
    if (cached != null) return cached;

    try {
      // Decodifica la imagen y guarda el resultado en la caché.
      final bytes = base64Decode(value.substring(value.indexOf(',') + 1));
      _cache[value] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = label;

    // Obtiene la imagen convertida a bytes, si existe.
    final bytes = text == null ? null : _bytesOf(text);

    // Si hay una fotografía válida, la muestra dentro del espacio establecido.
    if (bytes != null) {
      final image = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
      );

      if (aspectRatio != null) {
        return AspectRatio(aspectRatio: aspectRatio!, child: image);
      }
      return SizedBox(width: width, height: height, child: image);
    }

    // Si no hay una imagen válida, muestra un texto como descripción.
    final shown = (text != null && text.startsWith('data:')) ? 'Foto' : text;

    // Selecciona un color de fondo para representar la fotografía faltante.
    final color = shown == null
        ? AppColors.borde
        : _tones[shown.codeUnits.fold<int>(0, (a, b) => a + b) % _tones.length];

    var side = double.infinity;
    if (width != null && width! < side) side = width!;
    if (height != null && height! < side) side = height!;
    final tiny = side < 70;
    final sized = side.isFinite;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'FOTO',
          style: GoogleFonts.outfit(
            fontSize: large ? 14 : (tiny ? 9 : 10),
            fontWeight: FontWeight.w700,
            letterSpacing: tiny ? 1 : 1.5,
            color: AppColors.tinta.withValues(alpha: 0.4),
          ),
        ),
        if (!tiny)
          Text(
            shown ?? 'Sin fotografía',
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: large ? 18 : 12,
              color: AppColors.tinta.withValues(alpha: 0.6),
            ),
          ),
      ],
    );

    // Construye el espacio que se mostrará cuando no exista una imagen.
    final box = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.all(tiny ? 2 : 8),
      child: sized
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: side - (tiny ? 4 : 16),
                child: content,
              ),
            )
          : content,
    );

    if (aspectRatio != null) {
      return AspectRatio(aspectRatio: aspectRatio!, child: box);
    }
    return SizedBox(width: width, height: height, child: box);
  }
}