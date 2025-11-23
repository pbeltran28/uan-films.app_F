import 'package:flutter/material.dart';
import '../../ui/users/login_screen.dart';
import '../../ui/users/register_screen.dart';
import '../../ui/users/forgot_password_screen.dart';
import '../../ui/users/reset_password_screen.dart';
import '../../ui/components/main_screen_wrapper.dart';
import '../../ui/components/splash_wrapper.dart';
import '../../ui/movies/movie_details_screen.dart';
import '../../ui/movies/rate_movie_screen.dart';
import '../../ui/movies/add_movie_screen.dart';
import '../../ui/movies/edit_movie_screen.dart';
import '../../ui/settings/edit_profile_screen.dart';
import '../../ui/settings/change_password_screen.dart';
import '../../ui/settings/user_stats_screen.dart';
import '../../ui/settings/appearance_screen.dart';
import '../../ui/settings/privacy_screen.dart';
import '../../ui/settings/notifications_screen.dart';
import '../../ui/settings/notification_list_screen.dart';
import '../../ui/settings/privacy_policy_screen.dart';
import '../../ui/settings/help_support_screen.dart';
import '../../ui/settings/faq_screen.dart';
import '../../ui/settings/tutorials_screen.dart';
import '../../ui/settings/contact_screen.dart';

/// Rutas de la aplicación
class AppRouter {
  AppRouter._();

  // Nombres de rutas
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String home = '/home';
  static const String search = '/search';
  static const String myList = '/my-list';
  static const String profile = '/profile';
  static const String movieDetails = '/movie-details';
  static const String rateMovie = '/rate-movie';
  static const String addMovie = '/add-movie';
  static const String editMovie = '/edit-movie';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String userStats = '/user-stats';
  static const String appearance = '/appearance';
  static const String privacy = '/privacy';
  static const String notifications = '/notifications';
  static const String notificationList = '/notification-list';
  static const String privacyPolicy = '/privacy-policy';
  static const String helpSupport = '/help-support';
  static const String faq = '/faq';
  static const String tutorials = '/tutorials';
  static const String contact = '/contact';

  /// Mapa de rutas
  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashWrapper(),
        login: (context) => const LoginScreen(),
        register: (context) => const RegisterScreen(),
        forgotPassword: (context) => const ForgotPasswordScreen(),
        resetPassword: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map<String, String>) {
            return ResetPasswordScreen(
              email: args['email'],
              token: args['token'],
            );
          }
          return const ResetPasswordScreen();
        },
        home: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final initialIndex = args is int ? args : 0;
          return MainScreenWrapper(initialIndex: initialIndex);
        },
        search: (context) => const MainScreenWrapper(initialIndex: 1),
        myList: (context) => const MainScreenWrapper(initialIndex: 2),
        profile: (context) => const MainScreenWrapper(initialIndex: 3),
        movieDetails: (context) => const MovieDetailsScreen(),
        rateMovie: (context) => const RateMovieScreen(),
        addMovie: (context) => const AddMovieScreen(),
        editMovie: (context) => const EditMovieScreen(),
        editProfile: (context) => const EditProfileScreen(),
        changePassword: (context) => const ChangePasswordScreen(),
        userStats: (context) => const UserStatsScreen(),
        appearance: (context) => const AppearanceScreen(),
        privacy: (context) => const PrivacyScreen(),
        notifications: (context) => const NotificationsScreen(),
        notificationList: (context) => const NotificationListScreen(),
        privacyPolicy: (context) => const PrivacyPolicyScreen(),
        helpSupport: (context) => const HelpSupportScreen(),
        faq: (context) => const FaqScreen(),
        tutorials: (context) => const TutorialsScreen(),
        contact: (context) => const ContactScreen(),
      };
}

