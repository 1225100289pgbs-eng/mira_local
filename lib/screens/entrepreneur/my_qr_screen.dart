import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class MyQrScreen extends StatelessWidget {
  const MyQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final b = state.ownerBusiness;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi código QR')),
        body: const EmptyState('Primero registra tu emprendimiento.'),
      );
    }
    final code = state.qrCodeFor(b);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi código QR')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                Text(b.name, style: AppTheme.titulo(20)),
                const SizedBox(height: 16),
                QrImageView(
                  data: code,
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Imprímelo y ponlo en tu puesto o mostrador.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gris),
                ),
              ],
            ),
          ),
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Personas que llegaron por tu QR',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('${state.scanCount(b.id)}',
                    style: AppTheme.titulo(26, color: AppColors.terracota)),
              ],
            ),
          ),
          const Text(
            'El QR solo abre tu negocio cuando está activo y disponible.',
            style: TextStyle(color: AppColors.gris, fontSize: 13),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Copiar código',
            outlined: true,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              showMessage(context, 'Código copiado');
            },
          ),
        ],
      ),
    );
  }
}