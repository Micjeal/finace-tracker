import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'services/theme_service.dart';
import 'providers/transaction_provider.dart';
import 'services/hive_service.dart';
import 'features/splash/splash_screen.dart';
import 'features/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await ThemeService().initialize();
  runApp(const FinanceTrackerApp());
}

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeService()),
        ChangeNotifierProvider(create: (context) => TransactionProvider()),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          return _buildMaterialApp(themeService);
        },
      ),
    );
  }

  Widget _buildMaterialApp(ThemeService themeService) {
    final textTheme = GoogleFonts.interTextTheme();
    
    return MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981), // Emerald Green
          brightness: Brightness.light,
          primary: const Color(0xFF10B981),
          secondary: const Color(0xFF3B82F6), // Blue
          surface: const Color(0xFFF9FAFB),
          background: const Color(0xFFF9FAFB),
        ),
        textTheme: textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: textTheme.titleLarge?.copyWith(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: const IconThemeData(color: Colors.black87),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
          surface: const Color(0xFF1F2937),
          background: const Color(0xFF111827),
        ),
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF1F2937),
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: const Color(0xFF374151),
        ),
      ),
      themeMode: themeService.themeMode,
      home: _getInitialPage(),
    );
  }

  Widget _getInitialPage() {
    return const SplashScreen();
  }
}


