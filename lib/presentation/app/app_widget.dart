import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/home/home_page.dart';
// import 'app_colors.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Time Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // AppColors.background
        fontFamily: GoogleFonts.inter().fontFamily,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFFF59E0B),
          surface: Color(0xFF1E293B),
          onSurface: Color(0xFFF8FAFC),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          elevation: 0,
        ),
        // cardTheme: CardTheme(
        //   color: const Color(0xFF1E293B),
        //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        // ),
      ), // Default to system theme
      home: const HomePage(),
    );
  }
}
