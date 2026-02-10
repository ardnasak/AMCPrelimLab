import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String text;
  final String role;
  final DateTime timestamp;
  final String? imageUrl; // New field for image support
  final bool isImage; // New field to indicate if message contains image

  ChatMessage({
    required this.text,
    required this.role,
    required this.timestamp,
    this.imageUrl,
    this.isImage = false,
  });

  bool get isUserMessage => role == "user";

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'role': role,
      'timestamp': Timestamp.fromDate(timestamp),
      'imageUrl': imageUrl,
      'isImage': isImage,
    };
  }

  // Create from Firestore document
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'] ?? '',
      role: map['role'] ?? 'user',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrl: map['imageUrl'],
      isImage: map['isImage'] ?? false,
    );
  }
}