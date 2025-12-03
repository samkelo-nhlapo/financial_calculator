// --- FIX: Import your actual main screen ---
import 'package:financial_calculator/features/finance/screens/expense_screen.dart';
import 'package:financial_calculator/core/services/auth_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// AuthWrapper acts as a splash screen and an authentication gate.
///
/// It checks if the user needs to authenticate before accessing the main app.
/// This is the first UI the user sees.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure the context is ready
    // and to prevent UI jank during the initial frame build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleAuth();
    });
  }

  Future<void> _handleAuth() async {
    // Access the services using Provider. We set listen: false because
    // we only need to call methods, not react to changes here.
    final localStorage = context.read<LocalStorageService>();
    final authService = context.read<AuthService>();

    final isFirstLaunch = await localStorage.isFirstLaunch();
    final isAuthEnabled = localStorage.isAuthEnabled();

    // --- Core Authentication Logic ---

    // 1. First time user? Let them in directly.
    if (isFirstLaunch) {
      _navigateToHome();
      // Optionally, you could show a dialog after a delay
      // asking if they want to set up biometric login.
      return;
    }

    // 2. Returning user, but auth is not enabled? Let them in.
    if (!isAuthEnabled) {
      _navigateToHome();
      return;
    }

    // 3. Returning user and auth IS enabled. Trigger authentication.
    final isAuthenticated = await authService.authenticate(
      localizedReason: 'Please authenticate to access your financial data',
    );

    if (isAuthenticated) {
      _navigateToHome();
    } else {
      // Handle authentication failure.
      // For now, we can show a snackbar and let the user try again
      // by tapping a button. A real app might exit or show a PIN fallback.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToHome() {
    // We use pushReplacement to prevent the user from navigating
    // back to this splash/auth screen.

    // --- FIX: Replace the placeholder `AppBody` with your real screen `ExpenseScreen` ---
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ExpenseScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This is the splash screen UI. It's simple: a centered
    // loading indicator and a button to retry authentication if it fails.
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            const Text('Securing your session...'),
            const SizedBox(height: 48),
            // This button is only for retrying a failed login.
            // On first load, the user won't have time to see it.
            TextButton(
              onPressed: _handleAuth,
              child: const Text('Retry Login'),
            ),
          ],
        ),
      ),
    );
  }
}
