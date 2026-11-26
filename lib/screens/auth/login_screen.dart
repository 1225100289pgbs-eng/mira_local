import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/common.dart';
import '../../widgets/confirmation_dialog.dart';
import '../client/client_shell.dart';
import 'register_screen.dart';
import 'role_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final state = context.read<AppState>();
    final error = await state.login(_email.text, _password.text);
    if (error == null) await state.waitForBusinesses();
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      showMessage(context, error, error: true);
      return;
    }
    if (state.currentOwner == null) return;
    _password.clear();
    Navigator.push(context, routeForUser(state));
  }

  Future<void> _forgot() async {
    final email = await promptDialog(
      context,
      title: 'Recuperar contraseña',
      label: 'Correo electrónico',
      description: 'Te enviaremos un enlace para restablecerla.',
      confirmLabel: 'Enviar enlace',
      initial: _email.text.trim(),
    );
    if (email == null || !mounted) return;
    final error = await context.read<AppState>().sendPasswordReset(email);
    if (!mounted) return;
    if (error != null) {
      showMessage(context, error, error: true);
    } else {
      showMessage(context,
          'Si el correo está registrado, te enviamos un enlace. Revisa también spam.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 24),
            Text('Mira Local',
                style: AppTheme.titulo(34, color: AppColors.terracota)),
            const Text('Descubre. Conoce. Elige.',
                style: TextStyle(color: AppColors.gris)),
            const SizedBox(height: 32),
            Text('Iniciar sesión',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: _email,
                    label: 'Correo electrónico',
                    hint: 'tu@correo.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  AppTextField(
                    controller: _password,
                    label: 'Contraseña',
                    obscure: true,
                    validator: Validators.required,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _forgot,
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: _loading ? 'Entrando...' : 'Ingresar',
              onPressed: _loading ? null : _submit,
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Crear cuenta',
              outlined: true,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClientShell()),
              ),
              child: const Text('Continuar como invitado'),
            ),
          ],
        ),
      ),
    );
  }
}