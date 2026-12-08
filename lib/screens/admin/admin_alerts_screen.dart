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
    // Obtiene los avisos pendientes y escucha los cambios para actualizar la pantalla.
    final alerts = context.watch<AppState>().adminAlerts;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),

      // Si no hay avisos, muestra un mensaje indicando que no existen pendientes.
      body: alerts.isEmpty
          ? const EmptyState('No tienes pendientes por atender.')
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Muestra la cantidad de avisos pendientes.
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${alerts.length} pendiente(s) por atender',
                    style: const TextStyle(color: AppColors.gris),
                  ),
                ),

                // Recorre los avisos para mostrar cada uno.
                for (final a in alerts)
                  AppCard(
                    // Diferencia visualmente las solicitudes de reactivación
                    // de los avisos de nuevos emprendimientos.
                    borderColor: a.type == AdminAlertType.reactivationRequest
                        ? AppColors.terracota
                        : AppColors.pendiente,

                    // Al seleccionar un aviso, abre el detalle del emprendimiento.
                    onTap: () => Navigator.push(
                      context,
                      adminRoute(AdminBusinessDetailScreen(businessId: a.businessId)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Muestra el título del aviso con un color según su tipo.
                        StatusBadge(
                          text: a.title,
                          color: a.type == AdminAlertType.reactivationRequest
                              ? AppColors.terracota
                              : AppColors.pendiente,
                        ),
                        const SizedBox(height: 8),

                        // Presenta los detalles del aviso.
                        Text(a.detail, maxLines: 3, overflow: TextOverflow.ellipsis),

                        // Muestra la fecha solamente si está disponible.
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