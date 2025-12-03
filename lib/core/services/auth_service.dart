// lib/core/services/auth_service.dart
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> canAuthenticate() async {
    try {
      // Simple check for device support
      final bool isSupported = await _auth.isDeviceSupported();
      if (!isSupported) return false;

      // Check available biometrics
      final List<BiometricType> availableBiometrics =
      await _auth.getAvailableBiometrics();

      return availableBiometrics.isNotEmpty;
    } on PlatformException catch (e) {
      print('Error checking authentication capabilities: $e');
      return false;
    }
  }

  Future<bool> authenticate({required String localizedReason}) async {
    try {
      // Try without the options parameter first
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: localizedReason,
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      print('Authentication error: ${e.code} - ${e.message}');
      return false;
    }
  }
}