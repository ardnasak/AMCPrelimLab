import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/chat_message.dart';
import '../models/persona.dart';
import '../models/chat_session.dart';
import '../providers/chat_provider.dart';
import '../providers/persona_provider.dart';
import '../providers/preferences_provider.dart';
import '../services/gemini_service.dart';
import '../services/response_validator.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  String? _currentSessionId;
  bool _isInitialized = false;
  String? _lastPersonaId;

  // Translation helper for chat screen
  String _translate(String text, String language) {
    final translations = {
      'Japanese': {
        'Menu': 'メニュー',
        'Translator': '翻訳者',
        'Games': 'ゲーム',
        'Sports': 'スポーツ',
        'Chef': 'シェフ',
        'Musician': 'ミュージシャン',
        'New': '新規',
        'Language & Translation': '言語と翻訳',
        'Video & Board Games': 'ビデオ＆ボードゲーム',
        'Athletic Training': 'アスレチックトレーニング',
        'Cooking & Recipes': '料理とレシピ',
        'Music Theory': '音楽理論',
        'History Chats': 'チャット履歴',
        'New conversation': '新しい会話',
        'Start chatting with': 'チャットを開始',
        'Back to Dashboard': 'ダッシュボードに戻る',
        'New chat started': '新しいチャットが開始されました',
        'is thinking...': '考え中...',
        'Error loading messages': 'メッセージの読み込みエラー',
        'Start New Chat': '新しいチャットを開始',
        'No persona selected': 'ペルソナが選択されていません',
        'Delete': '削除',
        'Cancel': 'キャンセル',
        'Delete Chat': 'チャットを削除',
        'Are you sure you want to delete this chat?': 'このチャットを削除してもよろしいですか？',
        'Chat deleted': 'チャットが削除されました',
      },
      'Spanish': {
        'Menu': 'Menú',
        'Translator': 'Traductor',
        'Games': 'Juegos',
        'Sports': 'Deportes',
        'Chef': 'Chef',
        'Musician': 'Músico',
        'New': 'Nuevo',
        'Language & Translation': 'Idioma y Traducción',
        'Video & Board Games': 'Videojuegos y Juegos de Mesa',
        'Athletic Training': 'Entrenamiento Atlético',
        'Cooking & Recipes': 'Cocina y Recetas',
        'Music Theory': 'Teoría Musical',
        'History Chats': 'Historial de Chats',
        'New conversation': 'Nueva conversación',
        'Start chatting with': 'Comenzar a chatear con',
        'Back to Dashboard': 'Volver al Panel',
        'New chat started': 'Nuevo chat iniciado',
        'is thinking...': 'está pensando...',
        'Error loading messages': 'Error al cargar mensajes',
        'Start New Chat': 'Iniciar Nuevo Chat',
        'No persona selected': 'No hay persona seleccionada',
        'Delete': 'Eliminar',
        'Cancel': 'Cancelar',
        'Delete Chat': 'Eliminar Chat',
        'Are you sure you want to delete this chat?': '¿Estás seguro de que deseas eliminar este chat?',
        'Chat deleted': 'Chat eliminado',
      },
      'French': {
        'Menu': 'Menu',
        'Translator': 'Traducteur',
        'Games': 'Jeux',
        'Sports': 'Sports',
        'Chef': 'Chef',
        'Musician': 'Musicien',
        'New': 'Nouveau',
        'Language & Translation': 'Langue et Traduction',
        'Video & Board Games': 'Jeux Vidéo et de Société',
        'Athletic Training': 'Entraînement Athlétique',
        'Cooking & Recipes': 'Cuisine et Recettes',
        'Music Theory': 'Théorie Musicale',
        'History Chats': 'Historique des Chats',
        'New conversation': 'Nouvelle conversation',
        'Start chatting with': 'Commencer à chatter avec',
        'Back to Dashboard': 'Retour au Tableau de Bord',
        'New chat started': 'Nouveau chat démarré',
        'is thinking...': 'réfléchit...',
        'Error loading messages': 'Erreur de chargement des messages',
        'Start New Chat': 'Démarrer un Nouveau Chat',
        'No persona selected': 'Aucune personne sélectionnée',
        'Delete': 'Supprimer',
        'Cancel': 'Annuler',
        'Delete Chat': 'Supprimer le Chat',
        'Are you sure you want to delete this chat?': 'Êtes-vous sûr de vouloir supprimer ce chat?',
        'Chat deleted': 'Chat supprimé',
      },
      'German': {
        'Menu': 'Menü',
        'Translator': 'Übersetzer',
        'Games': 'Spiele',
        'Sports': 'Sport',
        'Chef': 'Koch',
        'Musician': 'Musiker',
        'New': 'Neu',
        'Language & Translation': 'Sprache und Übersetzung',
        'Video & Board Games': 'Video- und Brettspiele',
        'Athletic Training': 'Sportliches Training',
        'Cooking & Recipes': 'Kochen und Rezepte',
        'Music Theory': 'Musiktheorie',
        'History Chats': 'Chat-Verlauf',
        'New conversation': 'Neue Konversation',
        'Start chatting with': 'Chatten beginnen mit',
        'Back to Dashboard': 'Zurück zum Dashboard',
        'New chat started': 'Neuer Chat gestartet',
        'is thinking...': 'denkt nach...',
        'Error loading messages': 'Fehler beim Laden der Nachrichten',
        'Start New Chat': 'Neuen Chat Starten',
        'No persona selected': 'Keine Persona ausgewählt',
        'Delete': 'Löschen',
        'Cancel': 'Abbrechen',
        'Delete Chat': 'Chat Löschen',
        'Are you sure you want to delete this chat?': 'Sind Sie sicher, dass Sie diesen Chat löschen möchten?',
        'Chat deleted': 'Chat gelöscht',
      },
      'Chinese': {
        'Menu': '菜单',
        'Translator': '翻译员',
        'Games': '游戏',
        'Sports': '体育',
        'Chef': '厨师',
        'Musician': '音乐家',
        'New': '新建',
        'Language & Translation': '语言和翻译',
        'Video & Board Games': '视频和桌游',
        'Athletic Training': '运动训练',
        'Cooking & Recipes': '烹饪和食谱',
        'Music Theory': '音乐理论',
        'History Chats': '聊天记录',
        'New conversation': '新对话',
        'Start chatting with': '开始聊天',
        'Back to Dashboard': '返回仪表板',
        'New chat started': '新聊天已开始',
        'is thinking...': '思考中...',
        'Error loading messages': '加载消息错误',
        'Start New Chat': '开始新聊天',
        'No persona selected': '未选择角色',
        'Delete': '删除',
        'Cancel': '取消',
        'Delete Chat': '删除聊天',
        'Are you sure you want to delete this chat?': '您确定要删除此聊天吗？',
        'Chat deleted': '聊天已删除',
      },
    };

    if (language == 'English') return text;
    return translations[language]?[text] ?? text;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSession();
    });
  }

  @override
  void didUpdateWidget(ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final persona = ref.read(selectedPersonaProvider);
      if (persona != null && mounted) {
        final sessions = ref.read(currentSessionProvider);
        final sessionId = sessions[persona.id];
        if (sessionId != null && sessionId != _currentSessionId) {
          setState(() {
            _currentSessionId = sessionId;
            _isInitialized = true;
          });
        } else if (!_isInitialized) {
          _initializeSession();
        }
      }
    });
  }

  Future<void> _initializeSession() async {
    print('🔄 INITIALIZING SESSION...');

    final persona = ref.read(selectedPersonaProvider);
    if (persona == null) {
      print('❌ No persona selected');
      return;
    }

    print('📋 Persona: ${persona.name} (${persona.id})');

    if (_lastPersonaId != null && _lastPersonaId != persona.id) {
      print('🔀 Switching personas');
      setState(() {
        _isInitialized = false;
        _currentSessionId = null;
      });
    }

    if (_isInitialized && _lastPersonaId == persona.id) {
      print('✅ Already initialized');
      return;
    }

    _lastPersonaId = persona.id;

    final sessions = ref.read(currentSessionProvider);
    final existingSessionId = sessions[persona.id];

    if (existingSessionId != null) {
      print('📌 Using existing session: $existingSessionId');
      setState(() {
        _currentSessionId = existingSessionId;
        _isInitialized = true;
      });
    } else {
      print('🔍 Looking for recent session...');
      final firestoreService = ref.read(firestoreServiceProvider);
      final recentSession = await firestoreService.getMostRecentSession(persona.id);

      if (recentSession != null) {
        print('📌 Found recent session: ${recentSession.id}');
        setState(() {
          _currentSessionId = recentSession.id;
          _isInitialized = true;
        });

        final updatedSessions = {...ref.read(currentSessionProvider)};
        updatedSessions[persona.id] = recentSession.id;
        ref.read(currentSessionProvider.notifier).state = updatedSessions;
      } else {
        // ✅✅✅ THIS IS THE FIX - CREATE SESSION AUTOMATICALLY ✅✅✅
        print('🆕 No session found - creating one automatically...');
        try {
          final newSessionId = await ref.read(chatProvider.notifier).createNewSession(persona.id);
          print('✅ New session created: $newSessionId');

          setState(() {
            _currentSessionId = newSessionId;  // ← NOW WE SET THE SESSION ID!
            _isInitialized = true;
          });

          final updatedSessions = {...ref.read(currentSessionProvider)};
          updatedSessions[persona.id] = newSessionId;
          ref.read(currentSessionProvider.notifier).state = updatedSessions;
        } catch (e) {
          print('❌ Error creating session: $e');
          setState(() {
            _isInitialized = true;
            // This will show error UI instead of infinite loading
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _createNewChat() async {
    final persona = ref.read(selectedPersonaProvider);
    if (persona == null) return;

    try {
      final sessionId = await ref.read(chatProvider.notifier).createNewSession(persona.id);

      setState(() {
        _currentSessionId = sessionId;
        _isInitialized = true;
        _lastPersonaId = persona.id;
      });

      final sessions = {...ref.read(currentSessionProvider)};
      sessions[persona.id] = sessionId;
      ref.read(currentSessionProvider.notifier).state = sessions;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_translate('New chat started', ref.read(languageProvider))),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isInitialized = true;
      });
      if (mounted) {
        _showErrorDialog('Failed to create new chat: $e');
      }
    }
  }

  Future<void> _handleSendMessage(String text) async {
    final persona = ref.read(selectedPersonaProvider);
    if (persona == null || _currentSessionId == null) return;

    final userMessage = ChatMessage(
      text: text,
      role: 'user',
      timestamp: DateTime.now(),
    );

    ref.read(chatProvider.notifier).addMessage(persona.id, userMessage);
    await ref.read(chatProvider.notifier).addMessageToFirestore(_currentSessionId!, userMessage);

    setState(() => _isLoading = true);
    _scrollToBottom();

    try {
      final history = ref.read(chatProvider.notifier).getHistory(persona.id);

      // Get user's language preference
      final language = ref.read(languageProvider);

      // Add language instruction to system prompt
      final languageInstruction = '''

CRITICAL LANGUAGE REQUIREMENT:
- You MUST respond ONLY in $language language.
- No matter what language the user writes in, ALWAYS respond in $language.
- If user writes in English but selected language is Japanese, respond in Japanese.
- If user writes in Japanese but selected language is English, respond in English.
''';

      final response = await GeminiService.sendMessage(
        systemPrompt: persona.systemPrompt + languageInstruction,
        conversationHistory: history.sublist(0, history.length - 1),
        newUserMessage: text,
      );

      final validation = ResponseValidator.validateResponse(persona.id, response);

      if (!validation.isValid && validation.violatingDomain != null) {
        _showViolationDialog(validation.suggestedPersona ?? 'another persona');
      }

      final responseWithDisclaimer = '$response\n\n${persona.disclaimer}';

      final aiMessage = ChatMessage(
        text: responseWithDisclaimer,
        role: 'model',
        timestamp: DateTime.now(),
      );

      ref.read(chatProvider.notifier).addMessage(persona.id, aiMessage);
      await ref.read(chatProvider.notifier).addMessageToFirestore(_currentSessionId!, aiMessage);

      _scrollToBottom();
    } catch (e) {
      _showErrorDialog('Failed to send message: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSendImage(File imageFile) async {
    final persona = ref.read(selectedPersonaProvider);
    if (persona == null || _currentSessionId == null) return;

    setState(() => _isLoading = true);
    _scrollToBottom();

    try {
      // Upload image to Firebase Storage
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('chat_images')
          .child(_currentSessionId!)
          .child(fileName);

      await storageRef.putFile(imageFile);
      final imageUrl = await storageRef.getDownloadURL();

      // Create message with image
      final userMessage = ChatMessage(
        text: '',
        role: 'user',
        timestamp: DateTime.now(),
        imageUrl: imageUrl,
        isImage: true,
      );

      ref.read(chatProvider.notifier).addMessage(persona.id, userMessage);
      await ref.read(chatProvider.notifier).addMessageToFirestore(_currentSessionId!, userMessage);

      // AI response
      final aiMessage = ChatMessage(
        text: 'I can see you sent an image! However, I can currently only process text messages. ${persona.disclaimer}',
        role: 'model',
        timestamp: DateTime.now(),
      );

      ref.read(chatProvider.notifier).addMessage(persona.id, aiMessage);
      await ref.read(chatProvider.notifier).addMessageToFirestore(_currentSessionId!, aiMessage);

      _scrollToBottom();
    } catch (e) {
      _showErrorDialog('Failed to send image: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showViolationDialog(String suggestedPersona) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Domain Violation Detected'),
        content: Text(
          'The AI may have provided information outside its domain. '
              'Consider switching to $suggestedPersona for better results.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _loadChatHistory(ChatSession session) {
    final persona = ref.read(selectedPersonaProvider);
    if (persona == null) return;

    setState(() => _currentSessionId = session.id);

    final updatedSessions = {...ref.read(currentSessionProvider)};
    updatedSessions[persona.id] = session.id;
    ref.read(currentSessionProvider.notifier).state = updatedSessions;

    Navigator.pop(context);
  }

  Future<void> _deleteSession(ChatSession session) async {
    final persona = ref.read(selectedPersonaProvider);
    if (persona == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chat'),
        content: const Text('Are you sure you want to delete this chat? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(chatProvider.notifier).deleteSession(session.id, persona.id);

      if (session.id == _currentSessionId) {
        await _createNewChat();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chat deleted')),
        );
      }
    }
  }

  void _showBurgerMenu() {
    final currentPersona = ref.read(selectedPersonaProvider);
    if (currentPersona == null) return;

    // Get language preference for translations
    final language = ref.read(languageProvider);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: _translate('Menu', language),
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Consumer(
          builder: (context, ref, child) {
            // Get theme preference
            final theme = ref.watch(themeProvider);
            final isDark = theme == 'Dark';

            // Get language preference
            final language = ref.watch(languageProvider);

            // Watch sessions for ALL personas
            final allSessionsAsync = Future.wait(
                PersonaData.personas.map((p) =>
                    ref.read(chatSessionsProvider(p.id).future)
                ).toList()
            );

            return Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.75,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                        blurRadius: 10,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                              const Color(0xFF1a2634),
                              const Color(0xFF2d3e50),
                            ]
                                : [
                              Colors.blue[700]!,
                              Colors.blue[900]!,
                            ],
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _translate('Menu', language),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _createNewChat();
                                    },
                                    icon: const Icon(Icons.add, size: 18),
                                    label: Text(_translate('New', language)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: currentPersona.color,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.close, color: Colors.white),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Personas List
                      Expanded(
                        child: ListView(
                          children: [
                            // All Personas
                            ...PersonaData.personas.map((persona) {
                              final isSelected = persona.id == currentPersona.id;
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? persona.color.withValues(alpha: 0.2)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: isSelected
                                      ? Border.all(color: persona.color, width: 2)
                                      : null,
                                ),
                                child: ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      persona.personaImagePath,
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(
                                          persona.icon,
                                          color: persona.color,
                                          size: 30,
                                        );
                                      },
                                    ),
                                  ),
                                  title: Text(
                                    _translate(persona.name, language),
                                    style: TextStyle(
                                      color: isDark ? Colors.white : Colors.black87,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  subtitle: Text(
                                    _translate(_getPersonaDescription(persona.id), language),
                                    style: TextStyle(
                                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  onTap: () {
                                    if (!isSelected) {
                                      ref.read(selectedPersonaProvider.notifier).state = persona;
                                      Navigator.pop(context);
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const ChatScreen(),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),

                            // Divider
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                              child: Divider(height: 1, color: Colors.grey),
                            ),

                            // History Chats Section Header
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text(
                                _translate('History Chats', language),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.grey[300] : Colors.black87,
                                ),
                              ),
                            ),

                            // History Chats List
                            FutureBuilder<List<List<ChatSession>>>(
                              future: allSessionsAsync,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }

                                if (snapshot.hasError) {
                                  return Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        const Icon(Icons.error_outline, color: Colors.red, size: 32),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Error loading history',
                                          style: TextStyle(color: Colors.grey[400], fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                // Combine all sessions from all personas
                                final allSessions = <ChatSession>[];
                                for (var sessionList in snapshot.data ?? []) {
                                  allSessions.addAll(sessionList);
                                }

                                // Sort by lastMessageAt (newest first)
                                allSessions.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));

                                if (allSessions.isEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Text(
                                      'No chat history yet.\nStart a new conversation!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  );
                                }

                                return Column(
                                  children: allSessions.map((session) {
                                    final isActive = session.id == _currentSessionId;
                                    // Find which persona this session belongs to
                                    final sessionPersona = PersonaData.personas.firstWhere(
                                          (p) => p.id == session.personaId,
                                      orElse: () => currentPersona,
                                    );

                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? sessionPersona.color.withValues(alpha: 0.15)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: isActive
                                            ? Border.all(color: sessionPersona.color, width: 1)
                                            : null,
                                      ),
                                      child: ListTile(
                                        dense: true,
                                        leading: ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.asset(
                                            sessionPersona.personaImagePath,
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Icon(
                                                sessionPersona.icon,
                                                color: sessionPersona.color,
                                                size: 20,
                                              );
                                            },
                                          ),
                                        ),
                                        title: Text(
                                          session.firstMessage ?? _translate('New conversation', language),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: isDark
                                                ? (isActive ? Colors.white : Colors.grey[400])
                                                : (isActive ? Colors.black87 : Colors.grey[600]),
                                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle: Row(
                                          children: [
                                            Text(
                                              _translate(sessionPersona.name, language),
                                              style: TextStyle(
                                                color: sessionPersona.color,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              ' • ${_formatTimestamp(session.lastMessageAt)}',
                                              style: TextStyle(
                                                color: isDark ? Colors.grey[600] : Colors.grey[500],
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                          onPressed: () => _deleteSession(session),
                                        ),
                                        onTap: isActive ? null : () {
                                          // Switch to the persona if different
                                          if (sessionPersona.id != currentPersona.id) {
                                            ref.read(selectedPersonaProvider.notifier).state = sessionPersona;
                                          }
                                          _loadChatHistory(session);
                                        },
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }

  String _getPersonaDescription(String id) {
    switch (id) {
      case 'translator':
        return 'Language & Translation';
      case 'games':
        return 'Video & Board Games';
      case 'sports':
        return 'Athletic Training';
      case 'chef':
        return 'Cooking & Recipes';
      case 'musician':
        return 'Music Theory';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final persona = ref.watch(selectedPersonaProvider);
    final language = ref.watch(languageProvider);

    if (persona == null) {
      return Scaffold(
        body: Center(child: Text(_translate('No persona selected', language))),
      );
    }

    if (_lastPersonaId != persona.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeSession();
      });
    }

    if (!_isInitialized || _currentSessionId == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu),
            onPressed: _showBurgerMenu,
            tooltip: _translate('Menu', language),
          ),
          title: Row(
            children: [
              Icon(persona.icon, color: Colors.white),
              const SizedBox(width: 8),
              Text(_translate(persona.name, language)),
            ],
          ),
          backgroundColor: persona.color,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.home),
              onPressed: () {
                Navigator.pop(context);
              },
              tooltip: _translate('Back to Dashboard', language),
            ),
          ],
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final messagesAsync = ref.watch(chatMessagesProvider(_currentSessionId!));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _showBurgerMenu,
          tooltip: _translate('Menu', language),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                persona.personaImagePath,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(persona.icon, color: Colors.white);
                },
              ),
            ),
            const SizedBox(width: 8),
            Text(_translate(persona.name, language)),
          ],
        ),
        backgroundColor: persona.color,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pop(context);
            },
            tooltip: _translate('Back to Dashboard', language),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: Image.asset(
                            persona.personaImagePath,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                persona.icon,
                                size: 80,
                                color: persona.color.withValues(alpha: 0.5),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${_translate('Start chatting with', language)} ${persona.personaName}',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final localHistory = ref.read(chatProvider.notifier).getHistory(persona.id);
                  if (localHistory.length != messages.length) {
                    ref.read(chatProvider.notifier).clearHistory(persona.id);
                    for (var message in messages) {
                      ref.read(chatProvider.notifier).addMessage(persona.id, message);
                    }
                    _scrollToBottom();
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return MessageBubble(
                      message: messages[index],
                      personaColor: persona.color,
                      personaImagePath: persona.personaImagePath,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(_translate('Error loading messages', language)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => _createNewChat(),
                      child: Text(_translate('Start New Chat', language)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      persona.personaImagePath,
                      width: 20,
                      height: 20,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(persona.color),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${persona.personaName} ${_translate('is thinking...', language)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          InputBar(
            onSendMessage: _handleSendMessage,
            onSendImage: _handleSendImage,
          ),
        ],
      ),
    );
  }
}