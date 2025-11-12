// lib/core/services/app_review_service.dart
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A service to manage when and how to show the in-app review prompt.
class AppReviewService {
  final InAppReview _inAppReview = InAppReview.instance;
  final SharedPreferences _prefs;

  // Use a key to store the user's action count in SharedPreferences.
  static const String _actionCountKey = 'app_review_action_count';
  // Define how many actions are needed before showing the prompt.
  static const int _actionsUntilPrompt = 5;

  AppReviewService(this._prefs);

  /// Increments the user action counter. If the count reaches the threshold,
  /// it will request an in-app review.
  Future<void> incrementAndRequestReview() async {
    // Get the current action count, defaulting to 0 if it doesn't exist.
    int currentCount = _prefs.getInt(_actionCountKey) ?? 0;
    currentCount++;

    if (currentCount >= _actionsUntilPrompt) {
      // The threshold has been reached. Request a review.
      // The OS may or may not show the dialog based on its own internal logic.
      if (await _inAppReview.isAvailable()) {
        _inAppReview.requestReview();
      }
      // Reset the counter so the user isn't prompted again immediately.
      await _prefs.setInt(_actionCountKey, 0);
    } else {
      // The threshold hasn't been reached yet, just save the new count.
      await _prefs.setInt(_actionCountKey, currentCount);
    }
  }

  /// A method to directly open the app's store listing. This is a good
  /// fallback to have in a "Rate Us" button in your settings page.
  Future<void> openStoreListing() async {
    if (await _inAppReview.isAvailable()) {
      // The appStoreId is only needed for iOS.
      _inAppReview.openStoreListing(appStoreId: 'YOUR_APP_STORE_ID');
    }
  }
}
