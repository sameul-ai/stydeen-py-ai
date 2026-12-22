import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A4 Verification du code a 6 chiffres
class OtpScreen extends StatefulWidget {
  final String email;
  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _verify(String code) async {
    if (code.length != 6) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await apiClient.dio.post('/auth/email/verify', data: {
        'email': widget.email,
        'code': code,
      });
      final data = res.data as Map<String, dynamic>;
      await apiClient.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      final needsProfile = data['needsProfile'] == true;
      if (mounted) context.go(needsProfile ? '/a5' : '/b1');
    } catch (_) {
      setState(() => _error = 'Code incorrect ou expire.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Verifiez votre boite de reception', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.s8),
            Text(widget.email, style: TextStyle(color: c.text2)),
            const SizedBox(height: AppSpacing.s24),
            TextField(
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onChanged: (v) {
                if (v.length == 6) _verify(v);
              },
              decoration: InputDecoration(
                hintText: '000000',
                filled: true,
                fillColor: c.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                  borderSide: BorderSide(color: c.border),
                ),
              ),
            ),
            if (_error != null) Text(_error!, style: TextStyle(color: c.danger)),
            const SizedBox(height: AppSpacing.s16),
            PrimaryButton(
              label: 'Continuer',
              loading: _loading,
              onPressed: _codeCtrl.text.length == 6 ? () => _verify(_codeCtrl.text) : null,
            ),
            TextButton(
              onPressed: () => context.go('/a3'),
              child: Text('Changer d adresse', style: TextStyle(color: c.accent)),
            ),
          ],
        ),
      ),
    );
  }
}
