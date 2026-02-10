import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

// Preferences service provider
final preferencesServiceProvider = Provider((ref) => PreferencesService());

// Language provider
final languageProvider = StateProvider<String>((ref) => 'English');

// Theme mode provider
final themeProvider = StateProvider<String>((ref) => 'Dark');

// Load preferences on app start
final preferencesLoaderProvider = FutureProvider<Map<String, String>>((ref) async {
  final prefsService = ref.watch(preferencesServiceProvider);
  final language = await prefsService.getLanguage();
  final theme = await prefsService.getTheme();

  // Update providers
  ref.read(languageProvider.notifier).state = language;
  ref.read(themeProvider.notifier).state = theme;

  return {
    'language': language,
    'theme': theme,
  };
});