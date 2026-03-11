// This service is all about asking the user to review the app.
// It waits until the user has opened the app a few times before asking,
// so we're not annoying them.
import 'package:financial_calculator/core/config/app_metadata.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppReviewService {
  // This is the plugin that actually shows the in-app review dialog.
  final InAppReview _inAppReview = InAppReview.instance;
  // This is where we save small bits of data, like how many times the user has performed an action.
  final SharedPreferences _prefs;

  // This is the key we use to save the action count in SharedPreferences.
  static const String _actionCountKey = 'app_review_action_count';
  // This is the number of actions the user needs to perform before we ask for a review.
  static const int _actionsUntilPrompt = 5;

  AppReviewService(this._prefs);

  // This method is called whenever the user does something we want to count towards a review prompt.
  // It increases the count and, if it's high enough, asks for a review.
  Future<void> incrementAndRequestReview() async {
    // Get the current count from storage, or start at 0 if it's not there.
    int currentCount = _prefs.getInt(_actionCountKey) ?? 0;
    currentCount++;

    // If the user has performed enough actions...
    if (currentCount >= _actionsUntilPrompt) {
      // ...and if the review dialog is available to be shown...
      if (await _inAppReview.isAvailable()) {
        // ...then we show it.
        _inAppReview.requestReview();
      }
      // Reset the count so we don't ask again right away.
      await _prefs.setInt(_actionCountKey, 0);
    } else {
      // If they haven't done enough actions yet, just save the new count.
      await _prefs.setInt(_actionCountKey, currentCount);
    }
  }

  // This method opens the app's page on the App Store or Google Play Store.
  Future<void> openStoreListing() async {
    if (await _inAppReview.isAvailable()) {
      await _inAppReview.openStoreListing(
        appStoreId:
            AppMetadata.appStoreId.isEmpty ? null : AppMetadata.appStoreId,
      );
    }
  }
}
