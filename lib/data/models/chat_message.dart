import '../../core/utils/url_util.dart';

class ChatMessage {
  final int id;
  final String sender; // 'user' or 'ai'
  final String content;
  final List<String> images;
  final DateTime timestamp;
  final String? voicePath;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.images,
    required this.timestamp,
    this.voicePath,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    List<String> rawImages = json['images'] != null
        ? List<String>.from(json['images'])
        : [];
    return ChatMessage(
      id: json['id'] ?? 0,
      sender: json['sender'] ?? 'ai',
      content: (json['content'] ?? json['message'] ?? json['text'] ?? '')
          .toString(),
      images: rawImages.map((url) => UrlUtil.sanitizeUrl(url)).toList(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      voicePath: json['voice_path'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'content': content,
      'images': images,
      'timestamp': timestamp.toIso8601String(),
      'voice_path': voicePath,
    };
  }

  bool get hasImages => images.isNotEmpty;
  bool get isVideo =>
      hasImages &&
      (images.first.contains('.mp4') ||
          images.first.contains('video') ||
          images.first.contains('.mov'));
}
