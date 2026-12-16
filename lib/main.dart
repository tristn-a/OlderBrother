import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/theme_controller.dart';
import 'pages/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ThemeController.loadTheme();
  runApp(const NavigationBarApp());
}

final ThemeData focusLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF8F9FB), // Glare-free paper-white canvas
  colorScheme: const ColorScheme.light(
    primary: Color(0xFF4F46E5), // Deep Focus Indigo
    onPrimary: Colors.white,
    surface: Color(0xFFFFFFFF), // Pure White top banner & active cards
    onSurface: Color(0xFF111827), // High-contrast Deep Ink text
    surfaceContainerHighest: Color(0xFFFFFFFF), // Clean white containers
    onSurfaceVariant: Color(0xFF4B5563), // Calm Slate secondary text
    outlineVariant: Color(0xFFE4E7EC), // Crisp 1px divider & card border
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFFFFFFF),
    foregroundColor: Color(0xFF111827),
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
);


class NavigationBarApp extends StatelessWidget {
  const NavigationBarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Older Brother',
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6B63FF),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6B63FF),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
