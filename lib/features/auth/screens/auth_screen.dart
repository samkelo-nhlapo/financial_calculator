// lib/features/auth/screens/auth_screen.dart
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  // --- FIX 1: Start in an authenticating state ---
  // The user should see a loading indicator immediately.
  bool _isAuthenticating = true;

  @override
  void initState() {
    super.initState();
    // Automatically trigger authentication when the screen loads
    _authenticate();
  }

  Future<void> _authenticate() async {
    // We are already in an authenticating state, but this prevents re-entry if the button is pressed.
    if (!_isAuthenticating) {
      setState(() {
        _isAuthenticating = true;
      });
    }

    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to login',
        biometricOnly: false,
      );
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authentication error: ${e.message}')),
        );
      }
    }

    // If the widget is no longer in the tree, we shouldn't attempt to update its state.
    if (!mounted) return;

    if (authenticated) {
      // If successful, navigate to the main screen.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ExpenseScreen()),
      );
    } else {
      // If auth is cancelled or fails, stop the loading indicator to show the 'Unlock' button.
      setState(() {
        _isAuthenticating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Authentication Required',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.0),
              child: Text(
                'Please unlock to continue to your financial calculator.',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            // --- FIX 2: Show EITHER the button OR the spinner ---
            // This provides immediate feedback to the user.
            _isAuthenticating
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
              icon: const Icon(Icons.fingerprint),
              label: const Text('Unlock Again'), // Wording is clearer for a retry
              onPressed: _authenticate,
            ),
          ],
        ),
      ),
    );
  }
}
