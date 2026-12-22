import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A6 Permissions expliquees
class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  Future<void> _request(Permission permission) async {
    await permission.request();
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
              Text('Autorisations', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.s24),
              _PermCard(
                icon: 'mic',
                title: 'Micro',
                description: 'Pour discuter par la voix en temps reel et dicter vos messages.',
                onAllow: () => _request(Permission.microphone),
                c: c,
              ),
              const SizedBox(height: AppSpacing.s12),
              _PermCard(
                icon: 'camera',
                title: 'Camera',
                description: 'Pour montrer un document ou partager votre vue en direct.',
                onAllow: () => _request(Permission.camera),
                c: c,
              ),
              const SizedBox(height: AppSpacing.s12),
              _PermCard(
                icon: 'bell',
                title: 'Notifications',
                description: 'Pour vous avertir lorsqu une tache ou recherche approfondie est terminee.',
                onAllow: () => _request(Permission.notification),
                c: c,
              ),
              const Spacer(),
              PrimaryButton(label: 'Continuer', onPressed: () => context.go('/b1')),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermCard extends StatelessWidget {
  final String icon;
  final String title;
  final String description;
  final VoidCallback onAllow;
  final AppColors c;

  const _PermCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onAllow,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          StydenIcon(icon, color: c.accent),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(description, style: TextStyle(color: c.text2, fontSize: 13)),
              ],
            ),
          ),
          TextButton(onPressed: onAllow, child: Text('Autoriser', style: TextStyle(color: c.accent))),
        ],
      ),
    );
  }
}
