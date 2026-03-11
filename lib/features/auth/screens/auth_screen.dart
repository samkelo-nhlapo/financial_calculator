import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:financial_calculator/core/services/auth_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/screens/expense_screen.dart'; // Your main screen
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:financial_calculator/core/widgets/glass_background.dart';
import 'package:financial_calculator/core/widgets/glass_container.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // This state controls the UI (showing loading spinner vs. retry button)
  bool _isAuthenticating = true;

  @override
  void initState() {
    super.initState();
    // Start the auth check right after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleAuthCheck();
    });
  }

  /// This is the core logic that decides what to do on startup.
  Future<void> _handleAuthCheck() async {
    // Show loading spinner if user retries
    if (!_isAuthenticating) {
      setState(() {
        _isAuthenticating = true;
      });
    }

    // Get the services we need from Provider
    final localStorage = context.read<LocalStorageService>();
    final authService = context.read<AuthService>();
    final l10n = AppLocalizations.of(context)!;

    // Check our conditions
    final isFirstTime = await localStorage.isFirstLaunch();
    final authIsEnabled = localStorage.isAuthEnabled();

    // SCENARIO 1: First-time user. Let them in immediately.
    if (isFirstTime) {
      _navigateToHome();
      return;
    }

    // SCENARIO 2: Returning user, but they have NOT enabled auth in settings. Let them in.
    if (!authIsEnabled) {
      _navigateToHome();
      return;
    }

    // SCENARIO 3: Returning user AND auth IS enabled. Now, we authenticate.
    final bool didAuthenticate = await authService.authenticate(
      localizedReason: l10n.authenticateFinanceReason,
    );

    // Don't update the state if the widget is gone.
    if (!mounted) return;

    if (didAuthenticate) {
      _navigateToHome();
    } else {
      // If auth fails, show an error and stop the loading indicator
      // to reveal the 'Retry' button.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.authenticationFailed),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isAuthenticating = false;
      });
    }
  }

  /// Navigates to the main app screen and removes the AuthScreen from the stack.
  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ExpenseScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // This UI provides feedback to the user during the authentication process.
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: GlassContainer(
            borderRadius: BorderRadius.circular(28),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.securingSession,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Show a spinner while checking, or a button if it fails
                _isAuthenticating
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        icon: const Icon(Icons.fingerprint),
                        label: Text(l10n.retryLogin),
                        onPressed:
                            _handleAuthCheck, // Pressing retries the whole check
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
