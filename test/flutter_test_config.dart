import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final font = rootBundle.load('assets/fonts/ahem.ttf');
  final fontLoader = FontLoader('ahem')..addFont(font);
  await fontLoader.load();

  await testMain();
}
