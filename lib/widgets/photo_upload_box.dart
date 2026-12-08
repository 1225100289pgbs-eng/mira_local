import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'photo_box.dart';

/// Componente que permite subir o cambiar la fotografía.
class PhotoUploadBox extends StatelessWidget {
  const PhotoUploadBox({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 110,
  });

  // Contiene la fotografía seleccionada.
  final String? label;

  // Acción que se ejecuta al tocar el espacio de la fotografía.
  final VoidCallback onTap;

  // Altura del espacio donde se muestra o selecciona la foto.
  final double height;

  @override
  Widget build(BuildContext context) {

    // Comprueba si ya existe una fotografía seleccionada.
    final hasPhoto = label != null && label!.startsWith('data:image');

    // Si existe una foto, la muestra y permite cambiarla.
    if (hasPhoto) {
      return Column(
        children: [
          PhotoBox(label: label, width: double.infinity, height: height),
          TextButton(onPressed: onTap, child: const Text('Cambiar foto')),
        ],
      );
    }

    // Si todavía no hay fotografía, muestra el espacio para agregarla.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borde, width: 1.5),
        ),
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('+', style: TextStyle(fontSize: 28, color: AppColors.terracota)),
            Text('Subir foto', style: TextStyle(fontWeight: FontWeight.w600)),
            Text('Toca para elegir de galería o cámara',
                style: TextStyle(fontSize: 12, color: AppColors.gris)),
          ],
        ),
      ),
    );
  }
}