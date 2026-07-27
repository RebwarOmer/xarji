import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'providers/auth_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/lock_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/debt_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation.dart';

void main() {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite database factory for Linux/macOS/Windows desktop platforms
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => LockProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => DebtProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Xarji Mobile',
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode,

            // LIGHT THEME STYLING (Stunning, modern slate/white aesthetics)
            theme: ThemeData(
              useMaterial3: true,
              fontFamily: 'Rudaw',
              brightness: Brightness.light,
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF1E293B),
                secondary: Color(0xFF10B981),
                surface: Colors.white,
                background: Color(0xFFF1F5F9),
                onBackground: Color(0xFF0F172A),
                onSurface: Color(0xFF0F172A),
              ),
              scaffoldBackgroundColor: const Color(0xFFF1F5F9),
              cardColor: Colors.white,
              dividerColor: const Color(0xFFE2E8F0),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Color(0xFF0F172A),
                elevation: 0,
              ),
              cardTheme: CardThemeData(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              textTheme: const TextTheme(
                bodyLarge: TextStyle(
                  color: Color(0xFF0F172A),
                  fontFamily: 'Rudaw',
                ),
                bodyMedium: TextStyle(
                  color: Color(0xFF334155),
                  fontFamily: 'Rudaw',
                ),
              ),
            ),

            // DARK THEME STYLING (Vibrant dark mode with mint/coral accents)
            darkTheme: ThemeData(
              useMaterial3: true,
              fontFamily: 'Rudaw',
              brightness: Brightness.dark,
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFFB8F4D2),
                secondary: Color(0xFFFF947A),
                surface: Color(0xFF111A2B),
                background: Color(0xFF0D1321),
                onBackground: Color(0xFFF1F5F9),
                onSurface: Color(0xFFF1F5F9),
              ),
              scaffoldBackgroundColor: const Color(0xFF0D1321),
              cardColor: const Color(0xFF111A2B),
              dividerColor: const Color(0xFF1E293B),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF111A2B),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              cardTheme: CardThemeData(
                color: const Color(0xFF111A2B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF1E293B)),
                ),
              ),
              textTheme: const TextTheme(
                bodyLarge: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontFamily: 'Rudaw',
                ),
                bodyMedium: TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontFamily: 'Rudaw',
                ),
              ),
            ),

            home: const AuthenticationWrapper(),
          );
        },
      ),
    );
  }
}

class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // If authenticated, show the Main Tab Controller, otherwise show Login
    if (authProvider.isAuthenticated) {
      return const MainNavigation();
    } else {
      return const LoginScreen();
    }
  }
}
