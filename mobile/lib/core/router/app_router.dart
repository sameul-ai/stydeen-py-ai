import 'package:go_router/go_router.dart';
import '../../features/startup/splash_screen.dart';
import '../../features/startup/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/profile_setup_screen.dart';
import '../../features/auth/permissions_screen.dart';
import '../../features/chat/home_screen.dart';
import '../../features/chat/conversation_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/workspace/projects_screen.dart';
import '../../features/workspace/memories_screen.dart';
import '../../features/workspace/plans_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/a1',
  routes: [
    GoRoute(path: '/a1', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/a2', builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: '/a3', builder: (_, __) => const LoginScreen()),
    GoRoute(
      path: '/a4',
      builder: (_, state) => OtpScreen(email: (state.extra as String?) ?? ''),
    ),
    GoRoute(path: '/a5', builder: (_, __) => const ProfileSetupScreen()),
    GoRoute(path: '/a6', builder: (_, __) => const PermissionsScreen()),
    GoRoute(path: '/b1', builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/b2/:id',
      builder: (_, state) => ConversationScreen(
        conversationId: state.pathParameters['id']!,
        initialPrompt: state.extra as String?,
      ),
    ),
    GoRoute(path: '/f1', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/g1', builder: (_, __) => const ProjectsScreen()),
    GoRoute(path: '/g6', builder: (_, __) => const MemoriesScreen()),
    GoRoute(path: '/g7', builder: (_, __) => const PlansScreen()),
  ],
);
