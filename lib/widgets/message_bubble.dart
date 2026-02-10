import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Color personaColor;
  final bool isStreaming;
  final String? personaImagePath; // Celebrity image path

  const MessageBubble({
    Key? key,
    required this.message,
    required this.personaColor,
    this.isStreaming = false,
    this.personaImagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: message.isUserMessage
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          // CELEBRITY IMAGE (left side for AI messages)
          if (!message.isUserMessage) ...[
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: personaColor.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  personaImagePath ?? '',
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 24,
                      child: CircleAvatar(
                        backgroundColor: personaColor,
                        radius: 22,
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Message bubble
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.65,
              ),
              decoration: BoxDecoration(
                color: message.isUserMessage
                    ? Colors.blue
                    : personaColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: message.isUserMessage
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  // Image display if message has image
                  if (message.isImage && message.imageUrl != null)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: message.imageUrl!,
                          placeholder: (context, url) => Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 200,
                            color: Colors.grey[300],
                            child: const Icon(Icons.error),
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                  // Text content
                  if (message.text.isNotEmpty)
                    if (message.isUserMessage)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          message.text,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Check if message contains disclaimer
                            if (message.text.contains('⚠️ Disclaimer:') ||
                                message.text.contains('Disclaimer:')) ...[
                              // Split message into main content and disclaimer
                              MarkdownBody(
                                data: message.text.split(RegExp(r'⚠️?\s*Disclaimer:')).first,
                                styleSheet: MarkdownStyleSheet(
                                  p: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                  code: TextStyle(
                                    backgroundColor: personaColor.withValues(alpha: 0.2),
                                    color: Colors.white,
                                  ),
                                  codeblockDecoration: BoxDecoration(
                                    color: personaColor.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Separator line
                              Container(
                                height: 1,
                                width: double.infinity,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 12),
                              // Disclaimer section
                              MarkdownBody(
                                data: message.text.contains('⚠️ Disclaimer:')
                                    ? '⚠️ Disclaimer:${message.text.split('⚠️ Disclaimer:').last}'
                                    : 'Disclaimer:${message.text.split('Disclaimer:').last}',
                                styleSheet: MarkdownStyleSheet(
                                  p: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ),
                            ] else
                            // No disclaimer, just show the message normally
                              MarkdownBody(
                                data: message.text,
                                styleSheet: MarkdownStyleSheet(
                                  p: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                  code: TextStyle(
                                    backgroundColor: personaColor.withValues(alpha: 0.2),
                                    color: Colors.white,
                                  ),
                                  codeblockDecoration: BoxDecoration(
                                    color: personaColor.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  if (isStreaming)
                    Padding(
                      padding: const EdgeInsets.only(right: 12, bottom: 8, left: 12),
                      child: SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(personaColor),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // USER ICON (right side for user messages)
          if (message.isUserMessage) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.blue,
              radius: 18,
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }
}