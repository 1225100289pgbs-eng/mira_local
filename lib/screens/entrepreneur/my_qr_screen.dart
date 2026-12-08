
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

// Pantalla donde el emprendedor puede consultar su código QR.
class MyQrScreen extends StatelessWidget {
  const MyQrScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // Escucha los cambios de AppState.
    // Si los datos cambian, esta pantalla se actualiza automáticamente.
    final state = context.watch<AppState>();

    // Obtiene el negocio que pertenece al emprendedor que inició sesión.
    final b = state.ownerBusiness;

    // Comprueba si el emprendedor todavía no tiene un negocio registrado.
    if (b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi código QR')),

        // Muestra un mensaje indicando que primero debe registrar su negocio.
        body: const EmptyState('Primero registra tu emprendimiento.'),
      );
    }

    // Obtiene el texto o enlace que se utilizará para generar el código QR.
    final code = state.qrCodeFor(b);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi código QR')),

      // ListView permite mostrar el contenido y desplazarse si es necesario.
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // Primera tarjeta: muestra el nombre del negocio y su código QR.
          AppCard(
            child: Column(
              children: [
                Text(b.name, style: AppTheme.titulo(20)),
                const SizedBox(height: 16),

                // Genera y muestra el código QR utilizando el texto de 'code'.
                QrImageView(
                  data: code,
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                ),

                const SizedBox(height: 12),

                // Indicación para que el emprendedor imprima su código QR.
                const Text(
                  'Imprímelo y ponlo en tu puesto o mostrador.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gris),
                ),
              ],
            ),
          ),

          // Segunda tarjeta: muestra cuántas personas llegaron mediante el QR.
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Personas que llegaron por tu QR',
                    style: TextStyle(fontWeight: FontWeight.w600)),

                // Obtiene el número de escaneos registrados para este negocio.
                Text('${state.scanCount(b.id)}',
                    style: AppTheme.titulo(26, color: AppColors.terracota)),
              ],
            ),
          ),

          // Aclara que el QR solo funciona si el negocio está activo y disponible.
          const Text(
            'El QR solo abre tu negocio cuando está activo y disponible.',
            style: TextStyle(color: AppColors.gris, fontSize: 13),
          ),

          const SizedBox(height: 16),

          // Botón para copiar el código QR en forma de texto.
          PrimaryButton(
            label: 'Copiar código',
            outlined: true,
            onPressed: () {

              // Copia el contenido de 'code' al portapapeles del dispositivo.
              Clipboard.setData(ClipboardData(text: code));

              // Muestra un mensaje para confirmar que se copió.
              showMessage(context, 'Código copiado');
            },
          ),
        ],
      ),
    );
  }
}
