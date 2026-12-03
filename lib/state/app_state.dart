import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/mock_data.dart';
import '../models/models.dart';

/// Central app state. Swap the mock data for an API/Firebase layer later.
class AppState extends ChangeNotifier {
  final AppUser me = MockData.me;
  final List<Post> posts = MockData.posts();
  final List<Story> stories = MockData.stories();
  final List<Conversation> conversations = MockData.conversations();
  final List<AppNotification> notifications = MockData.notifications();
  final List<String> myPostImages = MockData.myPostImages();
  final Set<String> following = {'u1', 'u2', 'u3', 'u6'};
  final List<String> myStories = [];

  bool darkMode = false;

  int get unreadMessages => conversations.where((c) => c.unread).length;
  List<Post> get savedPosts => posts.where((p) => p.saved).toList();

  void toggleDarkMode() {
    darkMode = !darkMode;
    notifyListeners();
  }

  void toggleLike(Post p) {
    p.liked = !p.liked;
    p.likes += p.liked ? 1 : -1;
    notifyListeners();
  }

  void like(Post p) {
    if (!p.liked) toggleLike(p);
  }

  void toggleSave(Post p) {
    p.saved = !p.saved;
    notifyListeners();
  }

  void toggleCommentLike(Comment c) {
    c.liked = !c.liked;
    c.likes += c.liked ? 1 : -1;
    notifyListeners();
  }

  void addComment(Post p, String text) {
    p.comments.add(Comment(author: me, text: text, time: DateTime.now()));
    notifyListeners();
  }

  bool isFollowing(AppUser u) => following.contains(u.id);

  void toggleFollow(AppUser u) {
    following.contains(u.id) ? following.remove(u.id) : following.add(u.id);
    notifyListeners();
  }

  void markStorySeen(Story s) {
    s.seen = true;
    notifyListeners();
  }

  void addStory(String image) {
    myStories.add(image);
    notifyListeners();
  }

  void createPost({required List<String> images, required String caption, String? location}) {
    posts.insert(
      0,
      Post(
        id: 'new${DateTime.now().millisecondsSinceEpoch}',
        author: me,
        images: images,
        caption: caption,
        location: location,
        time: DateTime.now(),
      ),
    );
    myPostImages.insert(0, images.first);
    notifyListeners();
  }

  void openConversation(Conversation c) {
    c.unread = false;
    notifyListeners();
  }

  static const _replies = [
    'Haha, that’s awesome 😄',
    'Sounds good to me!',
    'Totally agree 🙌',
    'Let me check and get back to you.',
    'See you there! 👋',
  ];

  void sendMessage(Conversation c, String text) {
    c.messages.add(ChatMessage(text: text, fromMe: true, time: DateTime.now()));
    notifyListeners();
    // Simulated reply
    Timer(const Duration(milliseconds: 1600), () {
      c.messages.add(ChatMessage(
        text: _replies[c.messages.length % _replies.length],
        fromMe: false,
        time: DateTime.now(),
      ));
      notifyListeners();
    });
  }

  Future<void> refreshFeed() async {
    await Future.delayed(const Duration(milliseconds: 900));
    posts.shuffle();
    notifyListeners();
  }

  int postCount(AppUser u) =>
      u.id == me.id ? myPostImages.length : posts.where((p) => p.author.id == u.id).length + 12;
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
