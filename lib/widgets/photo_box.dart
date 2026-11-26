import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Fotografía: muestra la imagen real si el texto es una foto guardada (data URI)
/// y, si no, un bloque de color con la descripción.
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

  final String? label;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final double radius;
  final bool large;

  static const _tones = [
    Color(0xFFF3D9C9),
    Color(0xFFEBD8B5),
    Color(0xFFD9E3D0),
    Color(0xFFE6D2C3),
    Color(0xFFDCD3E3),
    Color(0xFFF0CFC4),
  ];

  static final Map<String, Uint8List> _cache = {};

  static Uint8List? _bytesOf(String value) {
    if (!value.startsWith('data:image')) return null;
    final cached = _cache[value];
    if (cached != null) return cached;
    try {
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
    final bytes = text == null ? null : _bytesOf(text);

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

    final shown = (text != null && text.startsWith('data:')) ? 'Foto' : text;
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