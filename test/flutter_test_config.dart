import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  http.Client httpClient = MockClient((_) async {
    return http.Response('', 404);
  });
  HttpOverrides.global = TestHttpOverrides(httpClient);

  final font = rootBundle.load('assets/fonts/ahem.ttf');
  final fontLoader = FontLoader('ahem')..addFont(font);
  await fontLoader.load();

  await testMain();
}

class TestHttpOverrides extends HttpOverrides {
  final http.Client client;

  TestHttpOverrides(this.client);
}
