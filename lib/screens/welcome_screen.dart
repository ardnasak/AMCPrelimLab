import 'package:shared_preferences/shared_preferences.dart';

/// UTILITY TO RESET WELCOME SCREEN
/// Run this once if you want to see the welcome screen again
///
/// HOW TO USE:
/// 1. In your main.dart, call this before runApp():
///    await WelcomeScreenReset.reset();
/// 2. Or create a debug button somewhere to call it
/// 3. After running once, remove the call

class WelcomeScreenReset {
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('has_seen_welcome');
    print('✅ Welcome screen flag cleared - user will see welcome screen on next login');
  }

  static Future<void> forceShow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_welcome', false);
    print('✅ Welcome screen will be shown on next login');
  }
}