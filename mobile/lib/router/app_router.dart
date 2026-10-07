import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/features/achievements/achievements_screen.dart';
import 'package:why_not/features/auth/auth_screens.dart';
import 'package:why_not/features/explore/explore_screen.dart';
import 'package:why_not/features/home/home_screen.dart';
import 'package:why_not/features/map/map_screen.dart';
import 'package:why_not/features/mentor/mentor_review_screen.dart';
import 'package:why_not/features/mentor/mentor_screen.dart';
import 'package:why_not/features/missions/mission_screens.dart';
import 'package:why_not/features/notifications/notifications_screen.dart';
import 'package:why_not/features/onboarding/onboarding_screen.dart';
import 'package:why_not/features/profile/profile_screens.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/features/shell/app_shell.dart';
import 'package:why_not/shared/models/models.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final path = state.uri.path;
      const publicPaths = {'/login', '/register', '/forgot', '/reset'};

      if (session.status == AuthStatus.loading) {
        return path == '/splash' ? null : '/splash';
      }

      if (session.status == AuthStatus.unauthenticated) {
        return publicPaths.contains(path) ? null : '/login';
      }

      final onboarded = session.user?.onboardingCompleted ?? false;
      if (!onboarded) return path == '/onboarding' ? null : '/onboarding';
      const entryPaths = {'/splash', '/login', '/register', '/forgot', '/reset', '/onboarding'};
      if (entryPaths.contains(path)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/forgot', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: '/reset', builder: (_, state) => ResetPasswordScreen(initialToken: state.uri.queryParameters['token'])),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, _) => const ExploreScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/create', builder: (_, _) => const CreateMissionScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/achievements', builder: (_, _) => const AchievementsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
      GoRoute(
        path: '/mission',
        builder: (_, state) => MissionScreen(initial: state.extra is MissionModel ? state.extra as MissionModel : null),
      ),
      GoRoute(
        path: '/proof',
        builder: (_, state) => ProofScreen(mission: state.extra as MissionModel),
      ),
      GoRoute(
        path: '/result',
        builder: (_, state) => ResultScreen(result: state.extra as CompletionResult),
      ),
      GoRoute(
        path: '/skip',
        builder: (_, state) => SkipScreen(mission: state.extra as MissionModel),
      ),
      GoRoute(
        path: '/map',
        builder: (_, state) => MapScreen(mission: state.extra as MissionModel),
      ),
      GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/mentor', builder: (_, _) => const MentorScreen()),
      GoRoute(path: '/reviews', builder: (_, _) => const MentorReviewScreen()),
      GoRoute(path: '/mentor/reviews', builder: (_, _) => const MentorReviewScreen()),
      GoRoute(path: '/mentor/challenge', builder: (_, _) => const CreateMissionScreen(mentor: true)),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(sessionProvider, (previous, next) {
      final statusChanged = previous?.status != next.status;
      final onboardingChanged = previous?.user?.onboardingCompleted != next.user?.onboardingCompleted;
      if (statusChanged || onboardingChanged) _schedule();
    });
  }

  final Ref ref;
  bool _scheduled = false;

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      notifyListeners();
    });
  }
}
