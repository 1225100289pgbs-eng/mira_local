import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/business.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/confirmation_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
        text: context.read<AppState>().currentOwner?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppState>().updateProfile(_name.text);
    showMessage(context, 'Perfil actualizado');
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(
      context,
      title: '¿Cerrar sesión?',
      message: 'Volverás a la pantalla de inicio de sesión.',
      confirmLabel: 'Cerrar sesión',
    );
    if (!ok || !mounted) return;
    context.read<AppState>().logoutOwner();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentOwner;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi perfil')),
        body: const EmptyState('Inicia sesión para ver tu perfil.'),
      );
    }
    final roleLabel = user.role == UserRole.cliente
        ? 'Cliente'
        : user.role == UserRole.emprendedor
            ? 'Emprendedor'
            : 'Administrador';

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Text('Tipo de cuenta: $roleLabel',
                    style: const TextStyle(color: AppColors.gris)),
              ],
            ),
          ),
          const SectionTitle('Mis datos'),
          Form(
            key: _formKey,
            child: AppTextField(
              controller: _name,
              label: 'Nombre completo',
              validator: Validators.required,
            ),
          ),
          PrimaryButton(label: 'Guardar cambios', onPressed: _save),
          const SizedBox(height: 8),
          const Text(
            'Si olvidaste tu contraseña, usa "¿Olvidaste tu contraseña?" en la pantalla de inicio de sesión.',
            style: TextStyle(color: AppColors.gris, fontSize: 13),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Cerrar sesión',
            outlined: true,
            destructive: true,
            onPressed: _logout,
          ),
        ],
      ),
    );
  }
}