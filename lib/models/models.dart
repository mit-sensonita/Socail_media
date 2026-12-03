class AppUser {
  final String id;
  final String name;
  final String username;
  final String avatar;
  final String bio;
  final int followers;
  final int following;
  final bool verified;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.avatar,
    this.bio = '',
    this.followers = 0,
    this.following = 0,
    this.verified = false,
  });
}

class Comment {
  final AppUser author;
  final String text;
  final DateTime time;
  int likes;
  bool liked;

  Comment({
    required this.author,
    required this.text,
    required this.time,
    this.likes = 0,
    this.liked = false,
  });
}

class Post {
  final String id;
  final AppUser author;
  final List<String> images;
  final String caption;
  final String? location;
  final DateTime time;
  int likes;
  bool liked;
  bool saved;
  final List<Comment> comments;

  Post({
    required this.id,
    required this.author,
    required this.images,
    required this.caption,
    required this.time,
    this.location,
    this.likes = 0,
    this.liked = false,
    this.saved = false,
    List<Comment>? comments,
  }) : comments = comments ?? [];
}

class Story {
  final AppUser user;
  final List<String> images;
  final DateTime time;
  bool seen;

  Story({
    required this.user,
    required this.images,
    required this.time,
    this.seen = false,
  });
}

class ChatMessage {
  final String text;
  final bool fromMe;
  final DateTime time;

  const ChatMessage({required this.text, required this.fromMe, required this.time});
}

class Conversation {
  final AppUser user;
  final List<ChatMessage> messages;
  bool unread;
  bool online;

  Conversation({
    required this.user,
    required this.messages,
    this.unread = false,
    this.online = false,
  });
}

enum NotificationType { like, comment, follow, mention }

class AppNotification {
  final NotificationType type;
  final AppUser user;
  final String text;
  final DateTime time;
  final String? postImage;

  const AppNotification({
    required this.type,
    required this.user,
    required this.text,
    required this.time,
    this.postImage,
  });
}
