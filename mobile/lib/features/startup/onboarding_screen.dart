import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';

/// A2 Presentation (3 pages)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    (
      icon: 'logo_star',
      title: 'Discuter et creer',
      body: 'Redigez des documents, analysez des fichiers, ecrivez du code et creez des artefacts dans une seule interface.',
    ),
    (
      icon: 'folder',
      title: 'Chercher avec sources',
      body: 'Posez vos questions et obtenez des reponses appuyees par des sources verifiables et des recherches approfondies.',
    ),
    (
      icon: 'mic',
      title: 'Parler en direct',
      body: 'Echangez mains libres avec la voix en temps reel, la camera et le partage d ecran.',
    ),
  ];

  void _next() {
    if (_page < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: const Cubic(0.2, 0, 0, 1),
      );
    } else {
      context.go('/a3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/a3'),
                child: Text('Passer', style: TextStyle(color: c.accent)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) {
                  final p = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StydenIcon(p.icon, size: 120, color: c.accent),
                        const SizedBox(height: AppSpacing.s32),
                        Text(p.title, style: Theme.of(context).textTheme.headlineLarge, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.s12),
                        Text(
                          p.body,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.text2),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page ? c.accent : c.border,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: PrimaryButton(
                label: _page == 2 ? 'Commencer' : 'Continuer',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
