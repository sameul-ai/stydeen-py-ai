import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';

/// G7 Plans et abonnement (aucun prix code en dur, lit uniquement GET /plans)
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  List<dynamic> _plans = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await apiClient.dio.get('/plans');
      if (mounted) {
        setState(() {
          _plans = (res.data as List?) ?? [];
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_plans.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Abonnement')),
        body: Center(
          child: Text('Aucune offre configuree sur le serveur.', style: TextStyle(color: c.text2)),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Abonnement')),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.s16),
        itemCount: _plans.length,
        itemBuilder: (_, i) {
          final p = _plans[i] as Map<String, dynamic>;
          return Card(
            color: c.surface,
            child: ListTile(
              title: Text((p['displayName'] as String?) ?? ''),
              subtitle: Text((p['description'] as String?) ?? ''),
            ),
          );
        },
      ),
    );
  }
}
