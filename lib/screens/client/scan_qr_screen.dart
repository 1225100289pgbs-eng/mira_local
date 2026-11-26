import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/confirmation_dialog.dart';
import 'business_profile_screen.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  bool _busy = false;

  void _handle(String code) {
    if (_busy) return;
    _busy = true;
    final state = context.read<AppState>();
    final b = state.businessFromQr(code.trim());
    if (b == null) {
      showMessage(context, 'Código QR no válido', error: true);
      Future.delayed(const Duration(seconds: 2), () => _busy = false);
      return;
    }
    if (!b.visibleToClients) {
      showMessage(context, 'Este emprendimiento no está disponible por ahora',
          error: true);
      Future.delayed(const Duration(seconds: 2), () => _busy = false);
      return;
    }
    state.registerScan(b);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => BusinessProfileScreen(businessId: b.id)),
    );
  }

  Future<void> _manual() async {
    final code = await promptDialog(
      context,
      title: 'Ingresar código',
      label: 'Código del QR',
      hint: 'miralocal:emprendimiento:b1',
      confirmLabel: 'Abrir',
    );
    if (code == null || !mounted) return;
    _busy = false;
    _handle(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                for (final barcode in capture.barcodes) {
                  final value = barcode.rawValue;
                  if (value != null) {
                    _handle(value);
                    break;
                  }
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: 'Ingresar código manualmente',
              outlined: true,
              onPressed: _manual,
            ),
          ),
        ],
      ),
    );
  }
}