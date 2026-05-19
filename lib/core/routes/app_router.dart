import 'package:flutter/material.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/verification/presentation/screens/verification_screen.dart';
import '../../features/politicians/presentation/screens/politicians_list_screen.dart';
import '../../features/politicians/presentation/screens/politician_detail_screen.dart';
import '../../features/news_detail/presentation/screens/news_detail_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/bookmarks/presentation/screens/bookmarks_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard.dart';
import '../../navigation/main_navigation.dart';

/// Centralized route management for CivicLens
class AppRouter {
  AppRouter._();

  // Route names
  static const String login = '/login';
  static const String signup = '/signup';
  static const String profile = '/profile';
  static const String main = '/main';
  static const String home = '/home';
  static const String verification = '/verification';
  static const String politicians = '/politicians';
  static const String politicianDetail = '/politician-detail';
  static const String newsDetail = '/news-detail';
  static const String search = '/search';
  static const String bookmarks = '/bookmarks';
  static const String admin = '/admin';

  /// Generate routes based on route settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _buildRoute(const LoginScreen(), settings);

      case signup:
        return _buildRoute(const SignupScreen(), settings);

      case profile:
        return _buildRoute(const ProfileScreen(), settings);

      case main:
        return _buildRoute(const MainNavigation(), settings);

      case home:
        return _buildRoute(const HomeScreen(), settings);

      case verification:
        return _buildRoute(const VerificationScreen(), settings);

      case politicians:
        return _buildRoute(const PoliticiansListScreen(), settings);

      case politicianDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          PoliticianDetailScreen(politicianId: args?['id'] ?? ''),
          settings,
        );

      case newsDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          NewsDetailScreen(newsId: args?['id'] ?? ''),
          settings,
        );

      case search:
        return _buildRoute(const SearchScreen(), settings);

      case bookmarks:
        return _buildRoute(const BookmarksScreen(), settings);

      case admin:
        return _buildRoute(const AdminDashboard(), settings);

      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  /// Build a route with smooth page transition
  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        var fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
