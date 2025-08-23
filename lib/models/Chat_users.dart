class ChatMessage {
  final String text;
  final ChatUser user;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.user,
    required this.timestamp,
  });
}

class ChatUser {
  final String firstName;

  ChatUser({
    required this.firstName,
  });
}
