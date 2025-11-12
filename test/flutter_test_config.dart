// test/flutter_test_config.dart

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A test configuration that runs for all tests in this package.
///
/// This configuration does two things:
/// 1. Initializes the Flutter binding for tests.
/// 2. Provides a mock HTTP client to prevent real network calls.
/// 3. Loads a fallback font ('Ahem') to prevent font-related test failures.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // --- THIS IS THE FIX ---
  // Step 1: Initialize the binding. This MUST be the first line.
  TestWidgetsFlutterBinding.ensureInitialized();
  // -------------------------

  // Step 2: Set up the mock HTTP client to prevent font download errors.
  http.Client httpClient = MockClient((_) async {
    return http.Response('', 404); // Not Found
  });
  HttpOverrides.global = TestHttpOverrides(httpClient);

  // Step 3: Load the fallback font for the test renderer.
  final font = rootBundle.load('assets/fonts/ahem.ttf');
  final fontLoader = FontLoader('ahem')..addFont(font);
  await fontLoader.load();

  // Step 4: Run the actual tests.
  await testMain();
}

/// A simple override for HTTP behavior in tests.
class TestHttpOverrides extends HttpOverrides {
  final http.Client client;

  TestHttpOverrides(this.client);

}
