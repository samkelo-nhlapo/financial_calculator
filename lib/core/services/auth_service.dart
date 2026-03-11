// lib/core/services/auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> canAuthenticate() async {
    try {
      final canCheckBiometrics = await _auth.canCheckBiometrics;
      return canCheckBiometrics || await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      debugPrint('Error checking authentication capabilities: $e');
      return false;
    }
  }

  Future<bool> authenticate({required String localizedReason}) async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: localizedReason,
        persistAcrossBackgrounding: true,
      );
      return didAuthenticate;
    } on LocalAuthException catch (e) {
      debugPrint('Authentication error: ${e.code.name} - ${e.description}');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Authentication platform error: ${e.code} - ${e.message}');
      return false;
    }
  }
}
