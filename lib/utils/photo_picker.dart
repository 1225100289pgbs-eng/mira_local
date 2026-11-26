import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/common.dart';

/// Máximo de fotografías por negocio (cada una se guarda comprimida en Firestore).
const int maxBusinessPhotos = 5;

/// Pide galería o cámara y devuelve la foto comprimida como texto (data URI).
Future<String?> pickPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Elegir de la galería'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            title: const Text('Tomar una foto'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 40,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > 110 * 1024) {
      if (context.mounted) {
        showMessage(context, 'La foto es muy pesada, elige otra', error: true);
      }
      return null;
    }
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  } catch (_) {
    if (context.mounted) {
      showMessage(context, 'No se pudo abrir la cámara o la galería', error: true);
    }
    return null;
  }
}