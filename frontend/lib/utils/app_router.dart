import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/app_logo_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/user_login_screen.dart';
import '../screens/auth/admin_login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/questionnaire/questionnaire_screen.dart';
import '../screens/recommendations/recommendations_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/user_management_screen.dart';
import '../screens/admin/career_management_screen.dart';
import '../screens/admin/add_career_form_screen.dart';
import '../screens/admin/analytics_screen.dart';
import '../screens/admin/admin_profile_screen.dart';
import '../screens/career/career_detail_screen.dart';
import '../screens/dashboard/saved_careers_screen.dart';
import '../screens/dashboard/careers_screen.dart';
import '../screens/legal/terms_conditions_screen.dart';
import '../screens/legal/privacy_policy_screen.dart';
import '../widgets/main_layout.dart';
import '../widgets/admin_main_layout.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/backend_config_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/app-logo',
    routes: [
      GoRoute(
        path: '/app-logo',
        builder: (context, state) => const AppLogoScreen(),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/user-login',
        builder: (context, state) => const UserLoginScreen(),
      ),
      GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/questionnaire',
        builder: (context, state) => const QuestionnaireScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(
            currentPath: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/careers',
            builder: (context, state) => const CareersScreen(),
          ),
          GoRoute(
            path: '/saved-careers',
            builder: (context, state) => const SavedCareersScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/backend-config',
        builder: (context, state) => const BackendConfigScreen(),
      ),
      GoRoute(
        path: '/recommendations',
        builder: (context, state) => const RecommendationsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          // AdminMainLayout will handle role checking internally
          return AdminMainLayout(
            currentPath: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/admin-dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (context, state) => const UserManagementScreen(),
          ),
          GoRoute(
            path: '/admin/careers',
            builder: (context, state) => const CareerManagementScreen(),
          ),
          GoRoute(
            path: '/admin/careers/add',
            builder: (context, state) => const AddCareerFormScreen(),
          ),
          GoRoute(
            path: '/admin/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/admin/profile',
            builder: (context, state) => const AdminProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/career/:careerId',
        builder: (context, state) {
          final careerId = int.parse(state.pathParameters['careerId']!);
          return CareerDetailScreen(careerId: careerId);
        },
      ),
      GoRoute(
        path: '/terms-conditions',
        builder: (context, state) => const TermsConditionsScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}

