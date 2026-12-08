import 'dart:convert'; // Permite convertir los datos de la imagen a texto.

import 'package:flutter/material.dart'; // Proporciona los componentes visuales de Flutter.
import 'package:image_picker/image_picker.dart'; // Permite seleccionar imágenes de la galería o cámara.

import '../widgets/common.dart'; // Importa funciones y componentes comunes de la aplicación.

/// Máximo de fotografías que puede tener cada emprendimiento.
const int maxBusinessPhotos = 5;

/// Permite elegir una fotografía y devuelve su contenido convertido a texto.
Future<String?> pickPhoto(BuildContext context) async {
  // Muestra un menú en la parte inferior para elegir el origen de la fotografía.
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Opción para seleccionar una fotografía de la galería.
          ListTile(
            title: const Text('Elegir de la galería'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),

          // Opción para tomar una fotografía con la cámara.
          ListTile(
            title: const Text('Tomar una foto'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    ),
  );

  // Si el usuario no seleccionó ninguna opción, termina la función.
  if (source == null) return null;

  try {
    // Abre la cámara o galería y obtiene la fotografía seleccionada.
    // También establece el tamaño máximo y la calidad de la imagen.
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 40,
    );

    // Si no se obtuvo ninguna fotografía, termina la función.
    if (file == null) return null;

    // Lee el contenido de la fotografía y lo obtiene en bytes.
    final bytes = await file.readAsBytes();

    // Comprueba que la fotografía no supere los 110 KB.
    if (bytes.length > 110 * 1024) {
      // Verifica que la pantalla siga activa antes de mostrar el mensaje.
      if (context.mounted) {
        showMessage(context, 'La foto es muy pesada, elige otra', error: true);
      }
      return null;
    }

    // Convierte los bytes de la fotografía a texto usando Base64.
    // Agrega el formato JPEG para identificar el tipo de imagen.
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';

  } catch (_) {
    // Si ocurre un error, comprueba que la pantalla siga activa.
    if (context.mounted) {
      // Informa al usuario que no se pudo abrir la cámara o galería.
      showMessage(context, 'No se pudo abrir la cámara o la galería', error: true);
    }

    // Indica que no se pudo obtener la fotografía.
    return null;
  }
}