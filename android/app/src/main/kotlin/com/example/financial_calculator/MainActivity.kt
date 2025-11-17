package com.example.financial_calculator

// --- FIX: Import FlutterFragmentActivity instead of FlutterActivity ---
import io.flutter.embedding.android.FlutterFragmentActivity

// --- FIX: Ensure the class extends FlutterFragmentActivity ---
class MainActivity: FlutterFragmentActivity() {
    // This class can be empty. Its purpose is to correctly configure the Android entry point
    // for plugins that require a FragmentActivity, like local_auth.
}
