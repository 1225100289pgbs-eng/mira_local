import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/business_card.dart';
import '../../widgets/common.dart';
import '../../widgets/confirmation_dialog.dart';
import '../entrepreneur/business_form_screen.dart';
import '../entrepreneur/owner_panel_screen.dart';
import '../profile_screen.dart';
import 'business_profile_screen.dart';
import 'scan_qr_screen.dart';

/// Vista del cliente: una sola pantalla con buscador, categorías y lista.
class ClientShell extends StatefulWidget {
  const ClientShell({super.key, this.fromPanel = false});

  /// true cuando un emprendedor entra aquí desde su panel con "Ver como cliente".
  final bool fromPanel;

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  final _search = TextEditingController();
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _logout() {
    context.read<AppState>().logoutOwner();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _startBusiness() async {
    final state = context.read<AppState>();
    if (state.currentOwner == null) {
      final login = await confirmDialog(
        context,
        title: 'Inicia sesión',
        message: 'Necesitas una cuenta para registrar tu negocio.',
        confirmLabel: 'Ir a iniciar sesión',
      );
      if (login && mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
      return;
    }
    final ok = await confirmDialog(
      context,
      title: '¿Registrar tu negocio?',
      message:
          'Tu cuenta pasará a ser de emprendedor cuando termines el registro de tu emprendimiento.',
      confirmLabel: 'Continuar',
    );
    if (!ok || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BusinessFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentOwner;
    final results =
        state.searchVisible(query: _search.text, categoryId: _categoryId);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mira Local',
                          style: AppTheme.titulo(26, color: AppColors.terracota)),
                      const Text('Descubre lo que hay para ti',
                          style: TextStyle(color: AppColors.gris)),
                    ],
                  ),
                  TextButton(
                    onPressed: user == null
                        ? _logout
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ProfileScreen()),
                            ),
                    child: Text(user == null ? 'Iniciar sesión' : 'Mi perfil'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration:
                    const InputDecoration(hintText: 'Buscar emprendimientos'),
              ),
            ),
            ChipFilter<String>(
              options: state.categories.map((c) => c.id).toList(),
              selected: _categoryId,
              labelOf: state.categoryName,
              onSelected: (v) => setState(() => _categoryId = v),
            ),
            Expanded(
              child: results.isEmpty
                  ? const EmptyState(
                      'No encontramos emprendimientos con esos filtros.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final b = results[i];
                        return BusinessCard(
                          business: b,
                          categoryName: state.categoryName(b.categoryId),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BusinessProfileScreen(businessId: b.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: PrimaryButton(
                label: 'Escanear QR de un negocio',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScanQrScreen()),
                ),
              ),
            ),
            if (user == null ||
                user.role == UserRole.cliente ||
                (user.role == UserRole.emprendedor && state.ownerBusiness == null))
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: PrimaryButton(
                  label: 'Quiero registrar mi negocio',
                  outlined: true,
                  onPressed: _startBusiness,
                ),
              ),
            if (user != null &&
                user.role == UserRole.emprendedor &&
                state.ownerBusiness != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: PrimaryButton(
                  label: widget.fromPanel ? 'Volver a mi negocio' : 'Ir a mi negocio',
                  outlined: true,
                  onPressed: () => widget.fromPanel
                      ? Navigator.pop(context)
                      : Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const OwnerPanelScreen()),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}