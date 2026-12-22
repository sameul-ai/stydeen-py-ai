import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';

/// F1 Parametres
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final refresh = await apiClient.readRefreshToken();
    try {
      await apiClient.dio.post('/auth/logout', data: {'refreshToken': refresh ?? ''});
    } catch (_) {}
    await apiClient.clearTokens();
    if (context.mounted) context.go('/a3');
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Parametres')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Projets'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/g1'),
          ),
          ListTile(
            title: const Text('Souvenirs'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/g6'),
          ),
          const Divider(),
          ListTile(
            title: Text('Se deconnecter', style: TextStyle(color: c.danger)),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
