import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// C1 Menu lateral
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  List<dynamic> _conversations = [];
  bool _hasPlans = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await apiClient.dio.get('/conversations');
      final plansRes = await apiClient.dio.get('/plans');
      if (mounted) {
        setState(() {
          _conversations = (res.data as List?) ?? [];
          _hasPlans = ((plansRes.data as List?) ?? []).isNotEmpty;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Drawer(
      backgroundColor: c.surfaceAlt,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StydenIcon('logo_star', size: 24, color: c.accent),
                  const SizedBox(width: 8),
                  Text('STYDEEN PY AI', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              PrimaryButton(
                label: 'Nouvelle conversation',
                onPressed: () {
                  Navigator.pop(context);
                  context.go('/b1');
                },
              ),
              const SizedBox(height: AppSpacing.s16),
              _NavRow(icon: 'folder', label: 'Projets', onTap: () => context.push('/g1')),
              _NavRow(icon: 'brain', label: 'Souvenirs', onTap: () => context.push('/g6')),
              if (_hasPlans)
                _NavRow(icon: 'settings', label: 'Abonnement', onTap: () => context.push('/g7')),
              _NavRow(icon: 'settings', label: 'Parametres', onTap: () => context.push('/f1')),
              const Divider(),
              Expanded(
                child: _conversations.isEmpty
                    ? Center(
                        child: Text(
                          'Aucune conversation pour l instant',
                          style: TextStyle(color: c.text2),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _conversations.length,
                        itemBuilder: (_, i) {
                          final conv = _conversations[i] as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              (conv['title'] as String?) ?? 'Nouvelle conversation',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/b2/${conv['id']}');
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _NavRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: StydenIcon(icon, size: 20),
      title: Text(label),
      onTap: onTap,
    );
  }
}
