import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/walkthrough_screen.dart';

void main() {
  runApp(const LabFlowAnimationApp());
}

class LabFlowAnimationApp extends StatelessWidget {
  const LabFlowAnimationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LabFlow Walkthrough',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A499),
          secondary: Color(0xFF1565C0),
          surface: Color(0xFF131A2E),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFFE0E4EF),
        ),
        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.dark().textTheme,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF131A2E),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            side: BorderSide(color: Color(0x1AFFFFFF)),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFE0E4EF)),
      ),
      home: const WalkthroughScreen(),
    );
  }
}
