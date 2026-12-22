import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A3 Connexion
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  bool get _validEmail => RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(_emailCtrl.text.trim());

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (!_validEmail) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await apiClient.withRetry(() => apiClient.dio.post('/auth/email/start', data: {'email': email}));
      if (mounted) context.go('/a4', extra: email);
    } catch (e) {
      setState(() => _error = 'Une erreur est survenue. Reessayez.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s32),
              StydenIcon('logo_star', size: 40, color: c.accent),
              const SizedBox(height: AppSpacing.s16),
              Text('Bienvenue', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.s24),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Votre adresse e-mail',
                  filled: true,
                  fillColor: c.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(_error!, style: TextStyle(color: c.danger, fontSize: 13)),
              ],
              const SizedBox(height: AppSpacing.s16),
              PrimaryButton(
                label: 'Continuer avec l e-mail',
                loading: _loading,
                onPressed: _validEmail ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
