import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/services/firebase_options.dart';
import 'core/theme/theme_controller.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ThemeController.loadTheme();
  runApp(const NavigationBarApp());
}

final ThemeData focusLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color.fromARGB(255, 188, 225, 255), //background color
  colorScheme: const ColorScheme.light(
    primary: Color.fromARGB(180, 0, 0, 0), //nav bar active tab background, filter/sort border and icon, open course button background
    onPrimary: Color.fromARGB(255, 220, 220, 220), //nav bar active tab icon itself, course open button text
    surface: Color.fromARGB(255, 240, 248, 255), //course box backgrounds, filter sheet background, setting sheet background
    onSurface: Color.fromARGB(180, 0, 0, 0), //text on/in course boxes and top banner
    surfaceContainerHighest: Color.fromARGB(255, 210, 234, 253), //nav bar background, top banner background, filter/sort background, icon layout background
    onSurfaceVariant: Color.fromARGB(160, 0, 0, 0), //nav bar inactive icons, course info text, course category text, # of skills on page text
    outlineVariant: Color.fromARGB(190, 0, 0, 0), //outline of icon sorting button, top banner outline, outline of reviews
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 210, 234, 253), //top banner when you open a course
    foregroundColor: Color.fromARGB(180, 0, 0, 0), //top banner text when you open a course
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
          theme: focusLightTheme,
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6B63FF),
              brightness: Brightness.dark,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
