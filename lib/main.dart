import 'package:financial_calculator/app.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/logger_service.dart'; // 1. Add this import
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  // Ensure that Flutter bindings are initialized before calling native code.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Set up the logger before running the app.
  LoggerService.setup();

  // Initialize SharedPreferences for the ThemeService
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeService(prefs),
        ),
        // You can add other providers here if needed
      ],
      child: const MyApp(),
    ),
  );
}
