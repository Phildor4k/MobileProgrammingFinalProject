/// Represents a single message inside a ServiceOrder chat thread.
class ChatMessage {
  final String id;
  final String orderId;
  final String senderName;
  final bool isProvider;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.orderId,
    required this.senderName,
    required this.isProvider,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'senderName': senderName,
      'isProvider': isProvider ? 1 : 0,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      orderId: map['orderId'] as String,
      senderName: map['senderName'] as String,
      isProvider: map['isProvider'] == 1 || map['isProvider'] == true,
      text: map['text'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
