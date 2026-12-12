import 'package:flutter/material.dart';
import 'pages/home.dart';

void main() => runApp(const NavigationBarApp());

class NavigationBarApp extends StatelessWidget {
  const NavigationBarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        //background color of all pages
        scaffoldBackgroundColor: Colors.white,

        //replaces flutters default purple with light blue for ui
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightBlue,
          brightness: Brightness.light,
          surface: Colors.white,
        ),
      ),
      home: NavigationExample());
  }
}