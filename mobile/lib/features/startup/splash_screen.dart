import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A1 Demarrage
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _resolveSession();
  }

  Future<void> _resolveSession() async {
    final access = await apiClient.readAccessToken();
    if (access != null && access.isNotEmpty) {
      if (mounted) context.go('/b1');
      return;
    }
    final refresh = await apiClient.readRefreshToken();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        final res = await apiClient.dio.post('/auth/refresh', data: {'refreshToken': refresh});
        final data = res.data as Map<String, dynamic>;
        await apiClient.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
        );
        if (mounted) context.go('/b1');
        return;
      } catch (_) {
        await apiClient.clearTokens();
      }
    }
    if (mounted) context.go('/a2');
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StydenIcon('logo_star', size: 64, color: c.accent),
            const SizedBox(height: AppSpacing.s16),
            Text('STYDEEN PY AI', style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
