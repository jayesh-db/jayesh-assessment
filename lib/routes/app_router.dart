import 'package:go_router/go_router.dart';
import 'package:get/get.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../screens/home/home_page.dart';
import '../services/storage_service.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: _getInitialLocation(),
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
    ],
    redirect: (context, state) {
      final storage = Get.find<StorageService>();
      final isAuthenticated = storage.hasSession();

      final isLoginRoute = state.matchedLocation == '/login';
      final isRegisterRoute = state.matchedLocation == '/signup';

      if (!isAuthenticated && !isLoginRoute && !isRegisterRoute) {
        return '/login';
      }
      if (isAuthenticated && (isLoginRoute || isRegisterRoute)) {
        return '/home';
      }

      return null;
    },
  );

  static String _getInitialLocation() {
    try {
      final storage = Get.find<StorageService>();
      return storage.hasSession() ? '/home' : '/login';
    } catch (_) {
      return '/login';
    }
  }
}
