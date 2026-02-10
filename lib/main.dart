import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'widgets/auth_wrapper.dart';
import 'providers/preferences_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ======================================================================
  // 🔧 PREFERENCE RESET (OPTIONAL - FOR TESTING ONLY)
  // ======================================================================
  // Uncomment the 3 lines below ONLY if you want to:
  // - Test the welcome screen again
  // - Reset all user preferences
  // - Clear saved account data
  //
  // IMPORTANT: Comment them out again after one run!
  // ======================================================================

  // final prefs = await SharedPreferences.getInstance();
  // await prefs.clear();
  // print('✅ ALL PREFERENCES CLEARED - Welcome screen will show');

  runApp(
    const ProviderScope(
      child: ChatApp(),
    ),
  );
}

class ChatApp extends ConsumerWidget {
  const ChatApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch theme preference
    final theme = ref.watch(themeProvider);
    final isDark = theme == 'Dark';

    return MaterialApp(
      title: 'Multi-Persona AI Chat',
      theme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
        cardColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        useMaterial3: true,
        colorScheme: isDark
            ? const ColorScheme.dark(
          primary: Color(0xFF6B7280),
          secondary: Color(0xFF4B5563),
          surface: Color(0xFF2A2A2A),
          background: Color(0xFF1A1A1A),
        )
            : const ColorScheme.light(
          primary: Color(0xFF2196F3),
          secondary: Color(0xFF1976D2),
          surface: Colors.white,
          background: Color(0xFFF5F5F5),
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: isDark ? Colors.white : Colors.black87),
          bodyMedium: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
        ),
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}