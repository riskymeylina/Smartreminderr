import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/book_detail/book_detail_screen.dart';
import '../../screens/wishlist/wishlist_screen.dart';
import '../../screens/borrowing/borrowing_screen.dart';
import '../../screens/reminder/reminder_screen.dart';
import '../../screens/location/location_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/return/return_screen.dart';
import '../../models/book_model.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String search = '/search';
  static const String bookDetail = '/book-detail';
  static const String wishlist = '/wishlist';
  static const String borrowing = '/borrowing';
  static const String reminder = '/reminder';
  static const String location = '/location';
  static const String history = '/history';
  static const String notifications = '/notifications';
  static const String returnBook = '/return';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashScreen(), settings);
      case login:
        return _fadeRoute(const LoginScreen(), settings);
      case register:
        return _slideRoute(const RegisterScreen(), settings);
      case dashboard:
        return _fadeRoute(const DashboardScreen(), settings);
      case search:
        return _slideRoute(const SearchScreen(), settings);
      case bookDetail:
        final book = settings.arguments as BookModel?;
        return _slideRoute(BookDetailScreen(book: book), settings);
      case wishlist:
        return _slideRoute(const WishlistScreen(), settings);
      case borrowing:
        return _slideRoute(const BorrowingScreen(), settings);
      case reminder:
        return _slideRoute(const ReminderScreen(), settings);
      case location:
        return _slideRoute(const LocationScreen(), settings);
      case history:
        return _slideRoute(const HistoryScreen(), settings);
      case notifications:
        return _slideRoute(const NotificationsScreen(), settings);
      case returnBook:
        return _slideRoute(const ReturnScreen(), settings);
      default:
        return _fadeRoute(const LoginScreen(), settings);
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
