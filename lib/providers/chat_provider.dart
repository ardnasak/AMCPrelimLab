import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/firestore_service.dart';

// ✅ FIX #3: Track current user to detect user changes
final currentUserProvider = StateProvider<String?>((ref) {
  return FirebaseAuth.instance.currentUser?.uid;
});

// Current session provider - tracks which session is active for each persona
final currentSessionProvider = StateProvider<Map<String, String?>>((ref) => {});

// Firestore service provider
final firestoreServiceProvider = Provider((ref) {
  // ✅ Watch for user changes and reset Firestore service
  ref.watch(currentUserProvider);
  return FirestoreService();
});

// Provider to get chat sessions for a specific persona
final chatSessionsProvider = StreamProvider.autoDispose.family<List<ChatSession>, String>((ref, personaId) {
  final firestoreService = ref.watch(firestoreServiceProvider);

  // ✅ Check if user is logged in before accessing Firestore
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) {
    print('⚠️ No user logged in - returning empty sessions list');
    return Stream.value([]);
  }

  print('📡 Loading chat sessions for persona: $personaId, user: $userId');
  return firestoreService.getChatSessions(personaId);
});

// Provider to get messages for a specific session
final chatMessagesProvider = StreamProvider.autoDispose.family<List<ChatMessage>, String>((ref, sessionId) {
  final firestoreService = ref.watch(firestoreServiceProvider);

  // ✅ Check if user is logged in before accessing Firestore
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) {
    print('⚠️ No user logged in - returning empty messages list');
    return Stream.value([]);
  }

  print('📡 Loading messages for session: $sessionId, user: $userId');
  return firestoreService.getMessages(sessionId);
});

// State for managing chat operations
class ChatState {
  final Map<String, List<ChatMessage>> chatHistories;

  ChatState({required this.chatHistories});

  ChatState copyWith({Map<String, List<ChatMessage>>? chatHistories}) {
    return ChatState(
      chatHistories: chatHistories ?? this.chatHistories,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final FirestoreService _firestoreService;
  final Ref _ref;

  ChatNotifier(this._firestoreService, this._ref) : super(ChatState(chatHistories: {})) {
    // ✅ Listen for user changes and clear all state
    _ref.listen<String?>(currentUserProvider, (previous, next) {
      if (previous != next) {
        // User changed - clear everything
        print('🔄 User changed from $previous to $next - clearing chat state');
        state = ChatState(chatHistories: {});
        _ref.read(currentSessionProvider.notifier).state = {};
      }
    });
  }

  void addMessage(String personaId, ChatMessage message) {
    final history = state.chatHistories[personaId] ?? [];
    final updatedHistory = [...history, message];

    state = state.copyWith(
      chatHistories: {...state.chatHistories, personaId: updatedHistory},
    );
  }

  List<ChatMessage> getHistory(String personaId) {
    return state.chatHistories[personaId] ?? [];
  }

  void clearHistory(String personaId) {
    final histories = {...state.chatHistories};
    histories.remove(personaId);
    state = state.copyWith(chatHistories: histories);
  }

  // ✅ Clear all chat history (used when logging out or switching users)
  void clearAllHistory() {
    state = ChatState(chatHistories: {});
  }

  void deleteMessage(String personaId, int messageIndex) {
    final history = state.chatHistories[personaId] ?? [];
    if (messageIndex >= 0 && messageIndex < history.length) {
      final updatedHistory = [...history];
      updatedHistory.removeAt(messageIndex);

      state = state.copyWith(
        chatHistories: {...state.chatHistories, personaId: updatedHistory},
      );
    }
  }

  // Add message to Firestore
  Future<void> addMessageToFirestore(String sessionId, ChatMessage message) async {
    // ✅ Check if user is still logged in
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('❌ Cannot add message - user not logged in');
      throw Exception('User not logged in');
    }
    print('💾 Adding message to Firestore - session: $sessionId, user: $userId');
    await _firestoreService.addMessage(sessionId, message);
  }

  // Create new chat session
  Future<String> createNewSession(String personaId) async {
    // ✅ Check if user is still logged in
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('❌ Cannot create session - user not logged in');
      throw Exception('User not logged in');
    }
    print('🆕 Creating new session for persona: $personaId, user: $userId');
    clearHistory(personaId);
    final sessionId = await _firestoreService.createChatSession(personaId);
    print('✅ Session created: $sessionId');
    return sessionId;
  }

  // Delete chat session
  Future<void> deleteSession(String sessionId, String personaId) async {
    // ✅ Check if user is still logged in
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('❌ Cannot delete session - user not logged in');
      throw Exception('User not logged in');
    }
    print('🗑️ Deleting session: $sessionId, user: $userId');
    await _firestoreService.deleteChatSession(sessionId);
    clearHistory(personaId);
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return ChatNotifier(firestoreService, ref);
});