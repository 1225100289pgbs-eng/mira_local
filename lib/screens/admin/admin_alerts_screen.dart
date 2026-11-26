import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/admin_alert.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/status_badge.dart';
import 'admin_business_detail_screen.dart';
import 'admin_route.dart';

/// Buzón del administrador: avisos de negocios nuevos y solicitudes de reactivación.
class AdminAlertsScreen extends StatelessWidget {
  const AdminAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<AppState>().adminAlerts;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: alerts.isEmpty
          ? const EmptyState('No tienes pendientes por atender.')
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${alerts.length} pendiente(s) por atender',
                    style: const TextStyle(color: AppColors.gris),
                  ),
                ),
                for (final a in alerts)
                  AppCard(
                    borderColor: a.type == AdminAlertType.reactivationRequest
                        ? AppColors.terracota
                        : AppColors.pendiente,
                    onTap: () => Navigator.push(
                      context,
                      adminRoute(AdminBusinessDetailScreen(businessId: a.businessId)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(
                          text: a.title,
                          color: a.type == AdminAlertType.reactivationRequest
                              ? AppColors.terracota
                              : AppColors.pendiente,
                        ),
                        const SizedBox(height: 8),
                        Text(a.detail, maxLines: 3, overflow: TextOverflow.ellipsis),
                        if (a.date != null) ...[
                          const SizedBox(height: 6),
                          Text(formatDate(a.date!),
                              style: const TextStyle(
                                  color: AppColors.gris, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}