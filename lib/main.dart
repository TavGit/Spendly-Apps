import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/finance_provider.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/categories.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpendlyApp());
}

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({super.key});

  ThemeData _buildLightTheme() {
    final baseTheme = ThemeData.light(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppCategories.emerald,
      brightness: Brightness.light,
      surface: AppCategories.lightSurface,
      onSurface: AppCategories.lightTextPrimary,
      onSurfaceVariant: AppCategories.lightTextSecondary,
      outlineVariant: AppCategories.lightBorder,
    );

    return baseTheme.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppCategories.lightBg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppCategories.lightTextPrimary,
        displayColor: AppCategories.lightTextPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppCategories.lightBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppCategories.lightTextPrimary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppCategories.lightSurface,
        indicatorColor: AppCategories.lightNavPill,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppCategories.emerald);
          }
          return const IconThemeData(color: AppCategories.lightTextSecondary);
        }),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppCategories.emeraldDark,
      brightness: Brightness.dark,
      surface: AppCategories.darkSurface,
      onSurface: AppCategories.darkTextPrimary,
      onSurfaceVariant: AppCategories.darkTextSecondary,
      outlineVariant: AppCategories.darkBorder,
    );

    return baseTheme.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppCategories.darkBg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppCategories.darkTextPrimary,
        displayColor: AppCategories.darkTextPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppCategories.darkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppCategories.darkTextPrimary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppCategories.darkSurface,
        indicatorColor: AppCategories.darkNavPill,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppCategories.emeraldDark);
          }
          return const IconThemeData(color: AppCategories.darkTextSecondary);
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = ThemeProvider();
            WidgetsBinding.instance.addPostFrameCallback((_) => provider.init());
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = LanguageProvider();
            WidgetsBinding.instance.addPostFrameCallback((_) => provider.init());
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = FinanceProvider();
            WidgetsBinding.instance.addPostFrameCallback((_) => provider.init());
            return provider;
          },
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Spendly',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: _buildLightTheme(),
            darkTheme: _buildDarkTheme(),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
