import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PreferencesService {
  // Get current user's UID for per-user preferences
  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  // Generate user-specific keys
  String _userKey(String baseKey) {
    final userId = _userId;
    if (userId == null) return baseKey; // Fallback to global key if no user
    return '${userId}_$baseKey';
  }

  static const String _languageKey = 'preferred_language';
  static const String _themeKey = 'preferred_theme';
  static const String _hasSetPreferencesKey = 'has_set_preferences';
  static const String _savedAccountsKey = 'saved_accounts';

  // ✅ FIXED: Check if CURRENT USER has set preferences (user-specific)
  Future<bool> hasSetPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_hasSetPreferencesKey);
    final hasSet = prefs.getBool(userSpecificKey) ?? false;
    print('🔍 Checking preferences for user: $_userId');
    print('🔍 Key: $userSpecificKey');
    print('🔍 Has set: $hasSet');
    return hasSet;
  }

  // ✅ FIXED: Mark that CURRENT USER has set preferences (user-specific)
  Future<void> markPreferencesAsSet() async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_hasSetPreferencesKey);
    await prefs.setBool(userSpecificKey, true);
    print('✅ Marked preferences as set for user: $_userId (key: $userSpecificKey)');
  }

  // ✅ FIXED: Save language preference for CURRENT USER (user-specific)
  Future<void> saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_languageKey);
    await prefs.setString(userSpecificKey, language);
    print('💾 Saved language "$language" for user: $_userId (key: $userSpecificKey)');
  }

  // ✅ FIXED: Get language preference for CURRENT USER (user-specific)
  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_languageKey);
    final language = prefs.getString(userSpecificKey) ?? 'English';
    print('📖 Retrieved language "$language" for user: $_userId (key: $userSpecificKey)');
    return language;
  }

  // ✅ FIXED: Save theme preference for CURRENT USER (user-specific)
  Future<void> saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_themeKey);
    await prefs.setString(userSpecificKey, theme);
    print('💾 Saved theme "$theme" for user: $_userId (key: $userSpecificKey)');
  }

  // ✅ FIXED: Get theme preference for CURRENT USER (user-specific)
  Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final userSpecificKey = _userKey(_themeKey);
    final theme = prefs.getString(userSpecificKey) ?? 'Dark';
    print('📖 Retrieved theme "$theme" for user: $_userId (key: $userSpecificKey)');
    return theme;
  }

  // Save account for quick switch (this remains global across all users)
  Future<void> saveAccount(String email, String displayName) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await getSavedAccounts();

    // Create account entry
    final accountEntry = '$email|$displayName';

    // Add if not already present
    if (!accounts.any((acc) => acc['email'] == email)) {
      accounts.add({'email': email, 'name': displayName});

      // Save as string list
      final accountStrings = accounts.map((acc) => '${acc['email']}|${acc['name']}').toList();
      await prefs.setStringList(_savedAccountsKey, accountStrings);
      print('💾 Saved account: $email');
    }
  }

  // Get saved accounts (global)
  Future<List<Map<String, String>>> getSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final accountStrings = prefs.getStringList(_savedAccountsKey) ?? [];

    return accountStrings.map((str) {
      final parts = str.split('|');
      return {
        'email': parts[0],
        'name': parts.length > 1 ? parts[1] : 'User',
      };
    }).toList();
  }

  // Remove account from saved list (global)
  Future<void> removeAccount(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await getSavedAccounts();

    accounts.removeWhere((acc) => acc['email'] == email);

    final accountStrings = accounts.map((acc) => '${acc['email']}|${acc['name']}').toList();
    await prefs.setStringList(_savedAccountsKey, accountStrings);
    print('🗑️ Removed account: $email');
  }

  // ✅ FIXED: Clear preferences for CURRENT USER only (user-specific)
  Future<void> clearPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey(_hasSetPreferencesKey));
    await prefs.remove(_userKey(_languageKey));
    await prefs.remove(_userKey(_themeKey));
    print('🗑️ Cleared preferences for user: $_userId');
  }

  // NEW: Clear ALL preferences for ALL users (use with caution - for testing only)
  Future<void> clearAllPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('🗑️ Cleared ALL preferences for ALL users');
  }
}