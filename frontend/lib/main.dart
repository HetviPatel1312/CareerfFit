import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/questionnaire_provider.dart';
import 'providers/career_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/app_router.dart';
import 'design/premium_design_system.dart';

void main() {
  runApp(const CareerPathwayApp());
}

class CareerPathwayApp extends StatelessWidget {
  const CareerPathwayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // Added ThemeProvider
        ChangeNotifierProvider(create: (_) => QuestionnaireProvider()),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProxyProvider<AuthProvider, AdminProvider>(
          create: (context) => AdminProvider(context.read<AuthProvider>()),
          update: (context, authProvider, previous) => AdminProvider(authProvider),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'Career Pathway',
            debugShowCheckedModeBanner: false,
            // Use ThemeProvider to control the mode
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              // Using system default font instead of 'Inter' to avoid font loading errors
              scaffoldBackgroundColor: PremiumDesignSystem.lightBackgroundPrimary,
              cardColor: PremiumDesignSystem.lightSurface,
              colorScheme: ColorScheme.light(
                primary: PremiumDesignSystem.accentPrimary,
                secondary: PremiumDesignSystem.accentSecondary,
                surface: PremiumDesignSystem.lightSurface,
                error: PremiumDesignSystem.accentRed,
                onPrimary: Colors.white,
                onSecondary: Colors.white,
                onSurface: PremiumDesignSystem.lightTextPrimary,
                onError: Colors.white,
              ),
              textTheme: TextTheme(
                displayLarge: PremiumDesignSystem.getHeading1(false),
                displayMedium: PremiumDesignSystem.getHeading2(false),
                displaySmall: PremiumDesignSystem.getHeading3(false),
                bodyLarge: PremiumDesignSystem.getBodyLarge(false),
                bodyMedium: PremiumDesignSystem.getBodyMedium(false),
                bodySmall: PremiumDesignSystem.getBodySmall(false),
                labelLarge: PremiumDesignSystem.getLabel(false),
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusLG),
                ),
                color: PremiumDesignSystem.lightSurface,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              // Using system default font instead of 'Inter' to avoid font loading errors
              scaffoldBackgroundColor: PremiumDesignSystem.darkBackgroundPrimary,
              cardColor: PremiumDesignSystem.darkSurface,
              colorScheme: ColorScheme.dark(
                primary: PremiumDesignSystem.accentPrimary,
                secondary: PremiumDesignSystem.accentSecondary,
                surface: PremiumDesignSystem.darkSurface,
                error: PremiumDesignSystem.accentRed,
                onPrimary: Colors.white,
                onSecondary: Colors.white,
                onSurface: PremiumDesignSystem.darkTextPrimary,
                onError: Colors.white,
              ),
              textTheme: TextTheme(
                displayLarge: PremiumDesignSystem.getHeading1(true),
                displayMedium: PremiumDesignSystem.getHeading2(true),
                displaySmall: PremiumDesignSystem.getHeading3(true),
                bodyLarge: PremiumDesignSystem.getBodyLarge(true),
                bodyMedium: PremiumDesignSystem.getBodyMedium(true),
                bodySmall: PremiumDesignSystem.getBodySmall(true),
                labelLarge: PremiumDesignSystem.getLabel(true),
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusLG),
                ),
                color: PremiumDesignSystem.darkSurface,
              ),
            ),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
