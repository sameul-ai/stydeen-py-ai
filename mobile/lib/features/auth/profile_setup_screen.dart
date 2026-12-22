import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A5 Profil initial
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _selectedUses = <String>{};
  bool _loading = false;

  static const _uses = ['Travail', 'Etudes', 'Creation', 'Programmation', 'Autre'];

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _loading = true);
    try {
      await apiClient.dio.patch('/me', data: {
        'displayName': name,
        'primaryUses': _selectedUses.toList(),
      });
      if (mounted) context.go('/a6');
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
              Text('Comment dois-je vous appeler ?', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.s24),
              TextField(
                controller: _nameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Votre prenom',
                  filled: true,
                  fillColor: c.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.button),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _uses.map((u) {
                  final selected = _selectedUses.contains(u);
                  return FilterChip(
                    label: Text(u),
                    selected: selected,
                    selectedColor: c.accentSoft,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _selectedUses.add(u);
                        } else {
                          _selectedUses.remove(u);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Continuer',
                loading: _loading,
                onPressed: _nameCtrl.text.trim().isNotEmpty ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
