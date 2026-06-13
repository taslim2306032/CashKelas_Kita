import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cash_class/services/firebase_config.dart';
import 'package:cash_class/screens/login_screen.dart';
import 'package:cash_class/screens/dashboard_screen.dart';
import 'package:cash_class/screens/add_transaction_screen.dart';
import 'package:cash_class/screens/edit_transaction_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: FirebaseConfig.currentPlatform,
      );
    } catch (e) {
      debugPrint("Gagal menginisialisasi Firebase: $e");
    }
  } else {
    debugPrint("Firebase belum terkonfigurasi. Berjalan dalam mode penyimpanan offline.");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashClass',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Dark slate background
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF10B981), // Emerald
          secondary: Color(0xFF34D399), // Mint Green
          surface: Color(0xFF1E293B), // Slate Grey Card
          background: Color(0xFF0F172A),
          error: Colors.redAccent,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/add_transaction': (context) => const AddTransactionScreen(),
        '/edit_transaction': (context) => const EditTransactionScreen(),
      },
    );
  }
}
