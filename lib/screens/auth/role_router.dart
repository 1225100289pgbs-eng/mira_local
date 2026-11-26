import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../state/app_state.dart';
import '../admin/admin_dashboard_screen.dart';
import '../admin/admin_route.dart';
import '../client/client_shell.dart';
import '../entrepreneur/owner_panel_screen.dart';

/// Pantalla de inicio según el rol. Un emprendedor sin negocio va a la vista de cliente.
Route<void> routeForUser(AppState state) {
  final role = state.currentOwner?.role ?? UserRole.cliente;
  switch (role) {
    case UserRole.cliente:
      return MaterialPageRoute<void>(builder: (_) => const ClientShell());
    case UserRole.emprendedor:
      if (state.ownerBusiness == null) {
        return MaterialPageRoute<void>(builder: (_) => const ClientShell());
      }
      return MaterialPageRoute<void>(builder: (_) => const OwnerPanelScreen());
    case UserRole.administrador:
      return adminRoute<void>(const AdminDashboardScreen());
  }
}