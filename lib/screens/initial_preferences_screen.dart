import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/preferences_service.dart';
import '../providers/preferences_provider.dart';
import '../providers/chat_provider.dart';
import 'dashboard_screen.dart';

class InitialPreferencesScreen extends ConsumerStatefulWidget {
  const InitialPreferencesScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<InitialPreferencesScreen> createState() => _InitialPreferencesScreenState();
}

class _InitialPreferencesScreenState extends ConsumerState<InitialPreferencesScreen> {
  String selectedLanguage = 'English';
  String selectedTheme = 'Dark';
  bool _isLoadingUser = true;
  bool _isLoadingPreferences = true;
  String _greeting = 'Good Morning';
  String _userName = 'there';

  final List<Map<String, dynamic>> languages = [
    {'name': 'English', 'flag': '🇺🇸'},
    {'name': 'Japanese', 'flag': '🇯🇵'},
    {'name': 'Spanish', 'flag': '🇪🇸'},
    {'name': 'French', 'flag': '🇫🇷'},
    {'name': 'German', 'flag': '🇩🇪'},
    {'name': 'Chinese', 'flag': '🇨🇳'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedPreferences();
    _loadUserData();
    // ✅ FIX #3: Update current user provider when preferences screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      ref.read(currentUserProvider.notifier).state = userId;
    });
  }

  // ✅ FIXED: Load CURRENT USER's saved preferences with better error handling
  Future<void> _loadSavedPreferences() async {
    try {
      // Wait a bit to ensure Firebase Auth is ready
      await Future.delayed(const Duration(milliseconds: 300));

      final prefsService = ref.read(preferencesServiceProvider);

      // Get current user's saved preferences
      final savedLanguage = await prefsService.getLanguage();
      final savedTheme = await prefsService.getTheme();

      print('📖 Loading preferences for current user:');
      print('   Language: $savedLanguage');
      print('   Theme: $savedTheme');

      // Update local state to show saved preferences
      if (mounted) {
        setState(() {
          selectedLanguage = savedLanguage;
          selectedTheme = savedTheme;
          _isLoadingPreferences = false;
        });
      }

      // Also update the providers to keep them in sync
      ref.read(languageProvider.notifier).state = savedLanguage;
      ref.read(themeProvider.notifier).state = savedTheme;

      print('✅ Loaded and applied preferences: $savedLanguage, $savedTheme');
    } catch (e) {
      print('❌ Error loading preferences: $e');
      if (mounted) {
        setState(() {
          // Keep defaults on error
          selectedLanguage = 'English';
          selectedTheme = 'Dark';
          _isLoadingPreferences = false;
        });
      }
    }
  }

  // Load user data with proper error handling
  Future<void> _loadUserData() async {
    try {
      // Wait a bit for Firebase Auth to fully initialize
      await Future.delayed(const Duration(milliseconds: 500));

      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Reload user data to ensure it's fresh
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;

        print('🔍 User loaded: ${refreshedUser?.email}');
        print('🔍 Display name: ${refreshedUser?.displayName}');

        setState(() {
          _greeting = _getGreeting();
          _userName = _getUserFirstName(refreshedUser);
          _isLoadingUser = false;
        });

        print('✅ Welcome screen showing: $_greeting, $_userName!');
      } else {
        print('⚠️ No user found');
        setState(() {
          _greeting = _getGreeting();
          _userName = 'there';
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
      setState(() {
        _greeting = _getGreeting();
        _userName = 'there';
        _isLoadingUser = false;
      });
    }
  }

  // Get personalized greeting based on time of day
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  // Get user's first name from display name with better error handling
  String _getUserFirstName(User? user) {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      // Get first word of display name
      final firstName = user.displayName!.split(' ').first.trim();
      print('📛 Using display name: $firstName');
      return firstName.isNotEmpty ? firstName : 'there';
    }

    // Fallback to email username if display name is not set
    if (user?.email != null && user!.email!.isNotEmpty) {
      final emailName = user.email!.split('@').first;
      // Capitalize first letter
      if (emailName.isNotEmpty) {
        final capitalized = emailName[0].toUpperCase() + emailName.substring(1);
        print('📧 Using email name: $capitalized');
        return capitalized;
      }
    }

    print('⚠️ Using fallback: there');
    return 'there'; // Final fallback
  }

  // ✅ FIXED: Save preferences for CURRENT USER with providers update
  Future<void> _saveAndContinue() async {
    final prefsService = ref.read(preferencesServiceProvider);

    print('💾 Saving preferences:');
    print('   Language: $selectedLanguage');
    print('   Theme: $selectedTheme');

    // Save preferences for current user
    await prefsService.saveLanguage(selectedLanguage);
    await prefsService.saveTheme(selectedTheme);
    await prefsService.markPreferencesAsSet();

    // Update providers immediately
    ref.read(languageProvider.notifier).state = selectedLanguage;
    ref.read(themeProvider.notifier).state = selectedTheme;

    print('✅ Preferences saved and providers updated');

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = selectedTheme == 'Dark';

    // Show loading spinner while preferences or user data is loading
    if (_isLoadingPreferences || _isLoadingUser) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // Welcome Message with Greeting
              Text(
                '👋 $_greeting, $_userName!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Let\'s personalize your experience',
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Language Selection
              Text(
                'Select Your Language',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? const Color(0xFF374151) : Colors.grey[300]!,
                  ),
                ),
                child: Column(
                  children: languages.map((lang) {
                    final isSelected = selectedLanguage == lang['name'];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedLanguage = lang['name'];
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? const Color(0xFF4B5563) : Colors.blue[50])
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(
                              lang['flag'],
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              lang['name'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: isDark ? Colors.teal : Colors.blue,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),

              // Theme Selection
              Text(
                'Select Your Theme',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ThemeCard(
                      title: 'Dark',
                      icon: Icons.dark_mode,
                      isSelected: selectedTheme == 'Dark',
                      isDarkMode: true,
                      onTap: () {
                        setState(() {
                          selectedTheme = 'Dark';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ThemeCard(
                      title: 'Light',
                      icon: Icons.light_mode,
                      isSelected: selectedTheme == 'Light',
                      isDarkMode: false,
                      onTap: () {
                        setState(() {
                          selectedTheme = 'Light';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Continue Button
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF4B5563) : Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'Continue to Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final bool isDarkMode;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isDarkMode ? Colors.teal : Colors.blue)
                : (isDarkMode ? const Color(0xFF374151) : Colors.grey[300]!),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: isSelected
                  ? (isDarkMode ? Colors.teal : Colors.blue)
                  : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 8),
              Icon(
                Icons.check_circle,
                color: isDarkMode ? Colors.teal : Colors.blue,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}