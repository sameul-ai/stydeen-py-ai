import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';
import 'app_drawer.dart';

/// B1 Accueil (nouvelle conversation)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ctrl = TextEditingController();
  bool _incognito = false;
  bool _sending = false;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon apres-midi';
    return 'Bonsoir';
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final res = await apiClient.withRetry(
        () => apiClient.dio.post('/conversations', data: {'incognito': _incognito}),
      );
      final conv = res.data as Map<String, dynamic>;
      _ctrl.clear();
      if (mounted) {
        context.go('/b2/${conv['id']}', extra: text);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Une erreur est survenue. Reessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: _incognito ? c.surfaceAlt : c.bg,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const StydenIcon('menu'),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: StydenIcon('ghost', color: _incognito ? c.accent : c.text),
            onPressed: () => setState(() => _incognito = !_incognito),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_incognito)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: c.accentSoft,
                child: Text(
                  'Cette conversation ne sera pas enregistree.',
                  style: TextStyle(color: c.text, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StydenIcon('logo_star', size: 40, color: c.accent),
                      const SizedBox(height: AppSpacing.s12),
                      Text(_greeting(), style: Theme.of(context).textTheme.displayLarge),
                      const SizedBox(height: AppSpacing.s24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: ['Rediger', 'Apprendre', 'Coder', 'Rechercher en profondeur']
                            .map((label) => ActionChip(
                                  label: Text(label),
                                  backgroundColor: c.surface,
                                  side: BorderSide(color: c.border),
                                  onPressed: () {
                                    _ctrl.text = '$label : ';
                                    _ctrl.selection = TextSelection.fromPosition(
                                      TextPosition(offset: _ctrl.text.length),
                                    );
                                  },
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppRadii.composer),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        minLines: 1,
                        maxLines: 6,
                        decoration: const InputDecoration(
                          hintText: 'Ecrivez votre message',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _sending ? null : _send,
                      icon: StydenIcon('send', color: c.accent),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
