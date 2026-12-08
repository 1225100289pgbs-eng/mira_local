
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/confirmation_dialog.dart';
import 'business_profile_screen.dart';

// Pantalla que permite al cliente escanear un código QR.
class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {

  // Bandera para evitar procesar varias veces el mismo código.
  bool _busy = false;

  // Procesa el texto que se obtiene al escanear un código QR.
  void _handle(String code) {

    // Si ya se está procesando un código, no hace nada.
    if (_busy) return;

    // Indica que comenzó el procesamiento.
    _busy = true;

    // Obtiene AppState sin escuchar sus cambios.
    final state = context.read<AppState>();

    // Busca el negocio correspondiente al código escaneado.
    final b = state.businessFromQr(code.trim());

    // Comprueba si el código corresponde a un negocio.
    if (b == null) {
      showMessage(context, 'Código QR no válido', error: true);

      // Después de dos segundos permite volver a escanear.
      Future.delayed(const Duration(seconds: 2), () => _busy = false);
      return;
    }

    // Comprueba si el negocio está activo y disponible para los clientes.
    if (!b.visibleToClients) {
      showMessage(context, 'Este emprendimiento no está disponible por ahora',
          error: true);

      // Libera la bandera para permitir otro intento.
      Future.delayed(const Duration(seconds: 2), () => _busy = false);
      return;
    }

    // Registra el escaneo del código QR en AppState y Firestore.
    state.registerScan(b);

    // Abre el perfil del negocio y reemplaza la pantalla del escáner.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => BusinessProfileScreen(businessId: b.id)),
    );
  }

  // Permite ingresar manualmente el contenido del código QR.
  Future<void> _manual() async {

    // Abre un cuadro de diálogo para escribir el código.
    final code = await promptDialog(
      context,
      title: 'Ingresar código',
      label: 'Código del QR',
      hint: 'miralocal:emprendimiento:b1',
      confirmLabel: 'Abrir',
    );

    // Si se cancela el diálogo o la pantalla ya no está activa, termina.
    if (code == null || !mounted) return;

    // Libera la bandera para poder procesar el código manual.
    _busy = false;

    // Envía el código al mismo método que utiliza el escáner.
    _handle(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),

      body: Column(
        children: [

          // Ocupa el espacio disponible y muestra la cámara.
          Expanded(
            child: MobileScanner(

              // Se ejecuta cuando la cámara detecta uno o varios códigos.
              onDetect: (capture) {

                // Recorre los códigos detectados.
                for (final barcode in capture.barcodes) {

                  // Obtiene el texto del código QR.
                  final value = barcode.rawValue;

                  // Comprueba que el código tenga contenido.
                  if (value != null) {

                    // Envía el texto para validar y procesar el negocio.
                    _handle(value);
                    break;
                  }
                }
              },
            ),
          ),

          // Espacio inferior donde se encuentra el botón de ingreso manual.
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: 'Ingresar código manualmente',
              outlined: true,

              // Ejecuta el método para ingresar el código manualmente.
              onPressed: _manual,
            ),
          ),
        ],
      ),
    );
  }
}
