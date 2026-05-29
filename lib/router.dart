import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

final supabase = Supabase.instance.client;

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}

final GoRouter router = GoRouter(
  initialLocation: '/splash',

  refreshListenable: GoRouterRefreshStream(
    supabase.auth.onAuthStateChange,
  ),

  redirect: (context, state) {
    final session = supabase.auth.currentSession;
    final isLoggedIn = session != null;

    final isAuthRoute = [
      '/login',
      '/register',
      '/forgot-password'
    ].contains(state.matchedLocation);

    final isResetRoute = state.matchedLocation == '/reset-password';

    if (isResetRoute) return null;

    if (!isLoggedIn && !isAuthRoute) return '/login';

    if (isLoggedIn && isAuthRoute) return '/home';

    return null;
  },

  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(path: '/forgot-password', builder: (_, __) => ForgotPasswordPage()),
    GoRoute(path: '/reset-password', builder: (_, __) => const ResetPasswordPage()),
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
  ],
);