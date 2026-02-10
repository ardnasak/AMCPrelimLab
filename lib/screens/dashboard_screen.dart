import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/persona.dart';
import '../providers/persona_provider.dart';
import '../providers/preferences_provider.dart';
import '../providers/chat_provider.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'account_switcher_screen.dart';
import 'initial_preferences_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _saveCurrentAccount();
  }

  // Simple translation helper
  String _translate(String text, String language) {
    final translations = {
      'Japanese': {
        'Select Your AI Persona': 'AIペルソナを選択',
        'Each persona is specialized in their domain': '各ペルソナは専門分野に特化しています',
        'Change Preferences': '設定を変更',
        'Preferences': '設定',
        'Switch Account': 'アカウントを切り替え',
        'Logout': 'ログアウト',
        'Are you sure you want to logout?': 'ログアウトしてもよろしいですか？',
        'Cancel': 'キャンセル',
        'Translator': '翻訳者',
        'Games': 'ゲーム',
        'Sports': 'スポーツ',
        'Chef': 'シェフ',
        'Musician': 'ミュージシャン',
      },
      'Spanish': {
        'Select Your AI Persona': 'Selecciona tu Persona de IA',
        'Each persona is specialized in their domain': 'Cada persona está especializada en su dominio',
        'Change Preferences': 'Cambiar preferencias',
        'Preferences': 'Preferencias',
        'Switch Account': 'Cambiar cuenta',
        'Logout': 'Cerrar sesión',
        'Are you sure you want to logout?': '¿Estás seguro de que deseas cerrar sesión?',
        'Cancel': 'Cancelar',
        'Translator': 'Traductor',
        'Games': 'Juegos',
        'Sports': 'Deportes',
        'Chef': 'Chef',
        'Musician': 'Músico',
      },
      'French': {
        'Select Your AI Persona': 'Sélectionnez votre Persona IA',
        'Each persona is specialized in their domain': 'Chaque persona est spécialisée dans son domaine',
        'Change Preferences': 'Changer les préférences',
        'Preferences': 'Préférences',
        'Switch Account': 'Changer de compte',
        'Logout': 'Se déconnecter',
        'Are you sure you want to logout?': 'Êtes-vous sûr de vouloir vous déconnecter?',
        'Cancel': 'Annuler',
        'Translator': 'Traducteur',
        'Games': 'Jeux',
        'Sports': 'Sports',
        'Chef': 'Chef',
        'Musician': 'Musicien',
      },
      'German': {
        'Select Your AI Persona': 'Wählen Sie Ihre KI-Persona',
        'Each persona is specialized in their domain': 'Jede Persona ist auf ihren Bereich spezialisiert',
        'Change Preferences': 'Einstellungen ändern',
        'Preferences': 'Einstellungen',
        'Switch Account': 'Konto wechseln',
        'Logout': 'Abmelden',
        'Are you sure you want to logout?': 'Möchten Sie sich wirklich abmelden?',
        'Cancel': 'Abbrechen',
        'Translator': 'Übersetzer',
        'Games': 'Spiele',
        'Sports': 'Sport',
        'Chef': 'Koch',
        'Musician': 'Musiker',
      },
      'Chinese': {
        'Select Your AI Persona': '选择您的AI角色',
        'Each persona is specialized in their domain': '每个角色都专注于自己的领域',
        'Change Preferences': '更改偏好',
        'Preferences': '偏好设置',
        'Switch Account': '切换账户',
        'Logout': '登出',
        'Are you sure you want to logout?': '您确定要登出吗？',
        'Cancel': '取消',
        'Translator': '翻译员',
        'Games': '游戏',
        'Sports': '体育',
        'Chef': '厨师',
        'Musician': '音乐家',
      },
    };

    if (language == 'English') return text;
    return translations[language]?[text] ?? text;
  }

  Future<void> _saveCurrentAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final prefsService = PreferencesService();
      await prefsService.saveAccount(
        user.email ?? '',
        user.displayName ?? 'User',
      );
    }
  }

  // ✅ FIX #1: Properly logout with state cleanup and navigation
  Future<void> _handleLogout(BuildContext context, bool isDark) async {
    final language = ref.read(languageProvider);
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        title: Text(
          _translate('Logout', language),
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        content: Text(
          _translate('Are you sure you want to logout?', language),
          style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              _translate('Cancel', language),
              style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_translate('Logout', language), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // ✅ Clear all chat sessions and state before logout
      ref.read(currentSessionProvider.notifier).state = {};

      // Clear selected persona
      ref.read(selectedPersonaProvider.notifier).state = null;

      // Sign out from Firebase
      await AuthService().signOut();

      // ✅ Navigate directly to login screen and clear all previous routes
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false, // Remove all previous routes
        );
      }
    }
  }

  Future<void> _resetPreferences(BuildContext context) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = ref.read(themeProvider);
        final isDark = theme == 'Dark';

        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          title: Text(
            'Reset Preferences',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          content: Text(
            'Go back to preferences screen to change your language and theme?',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Go to Preferences',
                style: TextStyle(
                  color: isDark ? Colors.teal : Colors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldReset == true) {
      // Clear the preference flag so welcome screen shows again
      final prefsService = PreferencesService();
      await prefsService.clearPreferences();

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const InitialPreferencesScreen(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = ref.watch(themeProvider);
    final isDark = theme == 'Dark';
    final language = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1a2634) : Colors.blue[700],
        foregroundColor: Colors.white,
        title: Column(
          children: [
            Text(_translate('Select Your AI Persona', language)),
            const SizedBox(height: 4),
            Text(
              _translate('Each persona is specialized in their domain', language),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'preferences',
                  child: Row(
                    children: [
                      Icon(
                        Icons.settings,
                        color: isDark ? Colors.teal : Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _translate('Change Preferences', language),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'switch',
                  child: Row(
                    children: [
                      Icon(
                        Icons.swap_horiz,
                        color: isDark ? Colors.teal : Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _translate('Switch Account', language),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _translate('Logout', language),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
            onSelected: (String value) {
              if (value == 'logout') {
                _handleLogout(context, isDark);
              } else if (value == 'switch') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AccountSwitcherScreen(),
                  ),
                );
              } else if (value == 'preferences') {
                _resetPreferences(context);
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
              const Color(0xFF1a2634),
              const Color(0xFF2d3e50),
            ]
                : [
              Colors.blue[50]!,
              Colors.blue[100]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: PersonaData.personas.length,
                  itemBuilder: (context, index) {
                    final persona = PersonaData.personas[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: PersonaCard(
                        persona: persona,
                        isDark: isDark,
                        onTap: () {
                          ref.read(selectedPersonaProvider.notifier).state = persona;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChatScreen(),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PersonaCard extends ConsumerWidget {
  final Persona persona;
  final bool isDark;
  final VoidCallback onTap;

  const PersonaCard({
    Key? key,
    required this.persona,
    required this.isDark,
    required this.onTap,
  }) : super(key: key);

  String _translate(String text, String language) {
    final translations = {
      'Japanese': {
        'Translator': '翻訳者',
        'Games': 'ゲーム',
        'Sports': 'スポーツ',
        'Chef': 'シェフ',
        'Musician': 'ミュージシャン',
      },
      'Spanish': {
        'Translator': 'Traductor',
        'Games': 'Juegos',
        'Sports': 'Deportes',
        'Chef': 'Chef',
        'Musician': 'Músico',
      },
      'French': {
        'Translator': 'Traducteur',
        'Games': 'Jeux',
        'Sports': 'Sports',
        'Chef': 'Chef',
        'Musician': 'Musicien',
      },
      'German': {
        'Translator': 'Übersetzer',
        'Games': 'Spiele',
        'Sports': 'Sport',
        'Chef': 'Koch',
        'Musician': 'Musiker',
      },
      'Chinese': {
        'Translator': '翻译员',
        'Games': '游戏',
        'Sports': '体育',
        'Chef': '厨师',
        'Musician': '音乐家',
      },
    };

    if (language == 'English') return text;
    return translations[language]?[text] ?? text;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                persona.color.withOpacity(0.7),
                persona.color.withOpacity(0.9),
              ],
            ),
          ),
          child: Row(
            children: [
              // Celebrity Image replacing the icon - on the left
              Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        persona.personaImagePath,
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to icon if image fails to load
                          return Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              persona.icon,
                              size: 40,
                              color: persona.color,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Persona name on the right
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _translate(persona.name, language),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(1, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}