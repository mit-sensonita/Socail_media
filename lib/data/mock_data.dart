import '../models/models.dart';

String img(String seed, [int w = 900, int h = 900]) =>
    'https://picsum.photos/seed/$seed/$w/$h';
String avatar(int n) => 'https://i.pravatar.cc/200?img=$n';

DateTime ago({int d = 0, int h = 0, int m = 0}) =>
    DateTime.now().subtract(Duration(days: d, hours: h, minutes: m));

class MockData {
  static const me = AppUser(
    id: 'me',
    name: 'Sokha Chan',
    username: 'sokha.chan',
    avatar: 'https://i.pravatar.cc/200?img=12',
    bio: 'Designer & photographer 📸\nPhnom Penh 🇰🇭 · Coffee lover ☕\nCapturing everyday moments.',
    followers: 2481,
    following: 318,
  );

  static const users = <AppUser>[
    AppUser(id: 'u1', name: 'Lina Park', username: 'lina.travels', avatar: 'https://i.pravatar.cc/200?img=47', bio: 'Wanderer ✈️ 32 countries and counting', followers: 128400, following: 410, verified: true),
    AppUser(id: 'u2', name: 'Marco Rossi', username: 'marco.eats', avatar: 'https://i.pravatar.cc/200?img=33', bio: 'Food stories from around the world 🍝', followers: 56200, following: 820),
    AppUser(id: 'u3', name: 'Aisha Khan', username: 'aisha.design', avatar: 'https://i.pravatar.cc/200?img=45', bio: 'UI/UX designer · Minimalism lover', followers: 23900, following: 512, verified: true),
    AppUser(id: 'u4', name: 'Dara Sok', username: 'dara.fit', avatar: 'https://i.pravatar.cc/200?img=59', bio: 'Coach · Healthy body, healthy mind 💪', followers: 9100, following: 230),
    AppUser(id: 'u5', name: 'Emma Wilson', username: 'emma.art', avatar: 'https://i.pravatar.cc/200?img=44', bio: 'Painter 🎨 Commissions open', followers: 41200, following: 302),
    AppUser(id: 'u6', name: 'Kenji Sato', username: 'kenji.shots', avatar: 'https://i.pravatar.cc/200?img=68', bio: 'Street photography · Tokyo', followers: 77800, following: 150, verified: true),
    AppUser(id: 'u7', name: 'Sophie Laurent', username: 'sophie.style', avatar: 'https://i.pravatar.cc/200?img=49', bio: 'Fashion & lifestyle ✨', followers: 15300, following: 640),
    AppUser(id: 'u8', name: 'Vibol Meas', username: 'vibol.music', avatar: 'https://i.pravatar.cc/200?img=53', bio: 'Musician 🎸 New single out now', followers: 6700, following: 380),
  ];

  static AppUser u(int i) => users[i];

  static List<Story> stories() => [
        for (var i = 0; i < users.length; i++)
          Story(
            user: users[i],
            images: [img('story$i-a', 720, 1280), img('story$i-b', 720, 1280)],
            time: ago(h: i + 1),
          ),
      ];

  static List<Post> posts() => [
        Post(
          id: 'p1',
          author: u(0),
          images: [img('bali1'), img('bali2'), img('bali3')],
          caption: 'Sunrise in Bali hits different 🌅 Woke up at 4am and it was totally worth it. #travel #bali',
          location: 'Ubud, Bali',
          time: ago(h: 2),
          likes: 12483,
          comments: [
            Comment(author: u(2), text: 'This is unreal 😍', time: ago(h: 1), likes: 24),
            Comment(author: u(5), text: 'Colors are insane! What camera?', time: ago(m: 40), likes: 8),
            Comment(author: me, text: 'Adding this to my bucket list!', time: ago(m: 12)),
          ],
        ),
        Post(
          id: 'p2',
          author: u(1),
          images: [img('pasta9')],
          caption: 'Homemade carbonara — the real Roman way. No cream, ever. 🍝',
          location: 'Rome, Italy',
          time: ago(h: 5),
          likes: 3402,
          comments: [
            Comment(author: u(3), text: 'Recipe please!! 🙏', time: ago(h: 4), likes: 12),
          ],
        ),
        Post(
          id: 'p3',
          author: u(5),
          images: [img('tokyo5'), img('tokyo6')],
          caption: 'Neon nights in Shinjuku. Rainy days make the best reflections.',
          location: 'Shinjuku, Tokyo',
          time: ago(h: 9),
          likes: 20311,
          liked: true,
        ),
        Post(
          id: 'p4',
          author: u(2),
          images: [img('desk22')],
          caption: 'New workspace setup ✨ Less is more. What does your desk look like?',
          time: ago(d: 1),
          likes: 1890,
          comments: [
            Comment(author: u(6), text: 'So clean! Where is the lamp from?', time: ago(h: 20), likes: 3),
            Comment(author: u(0), text: 'Goals 🙌', time: ago(h: 18), likes: 1),
          ],
        ),
        Post(
          id: 'p5',
          author: u(4),
          images: [img('paint3'), img('paint4')],
          caption: 'Finished this piece after 3 weeks. Oil on canvas, 60x80cm.',
          location: 'Paris, France',
          time: ago(d: 1, h: 6),
          likes: 5620,
        ),
        Post(
          id: 'p6',
          author: u(3),
          images: [img('gym8')],
          caption: 'Consistency beats intensity. Day 120 💪',
          location: 'Phnom Penh, Cambodia',
          time: ago(d: 2),
          likes: 742,
        ),
      ];

  static List<String> myPostImages() =>
      [for (var i = 0; i < 15; i++) img('mine$i', 600, 600)];

  static List<String> exploreImages() =>
      [for (var i = 0; i < 30; i++) img('explore$i', 600, 600)];

  static List<String> galleryImages() =>
      [for (var i = 0; i < 24; i++) img('gallery$i', 900, 900)];

  static List<Conversation> conversations() => [
        Conversation(
          user: u(0),
          online: true,
          unread: true,
          messages: [
            ChatMessage(text: 'Hey! Loved your last photo 📸', fromMe: false, time: ago(h: 2)),
            ChatMessage(text: 'Thank you so much! 😊', fromMe: true, time: ago(h: 2)),
            ChatMessage(text: 'Are you coming to the meetup on Saturday?', fromMe: false, time: ago(m: 15)),
          ],
        ),
        Conversation(
          user: u(2),
          online: true,
          messages: [
            ChatMessage(text: 'Can you send me the design files?', fromMe: false, time: ago(h: 6)),
            ChatMessage(text: 'Sure, sending them tonight 👍', fromMe: true, time: ago(h: 5)),
          ],
        ),
        Conversation(
          user: u(1),
          unread: true,
          messages: [
            ChatMessage(text: 'That restaurant was amazing 🤤', fromMe: false, time: ago(h: 9)),
          ],
        ),
        Conversation(
          user: u(5),
          messages: [
            ChatMessage(text: 'Which lens do you use for street?', fromMe: true, time: ago(d: 1)),
            ChatMessage(text: '35mm f/1.4 all day', fromMe: false, time: ago(d: 1)),
          ],
        ),
        Conversation(
          user: u(7),
          online: true,
          messages: [
            ChatMessage(text: 'Check out my new song 🎶', fromMe: false, time: ago(d: 2)),
          ],
        ),
      ];

  static List<AppNotification> notifications() => [
        AppNotification(type: NotificationType.like, user: u(0), text: 'liked your photo.', time: ago(m: 5), postImage: img('mine1', 200, 200)),
        AppNotification(type: NotificationType.follow, user: u(6), text: 'started following you.', time: ago(m: 30)),
        AppNotification(type: NotificationType.comment, user: u(2), text: 'commented: "Beautiful shot! 🔥"', time: ago(h: 2), postImage: img('mine3', 200, 200)),
        AppNotification(type: NotificationType.mention, user: u(4), text: 'mentioned you in a comment: @sokha.chan look at this!', time: ago(h: 5), postImage: img('paint3', 200, 200)),
        AppNotification(type: NotificationType.follow, user: u(3), text: 'started following you.', time: ago(d: 1)),
        AppNotification(type: NotificationType.like, user: u(5), text: 'and 24 others liked your photo.', time: ago(d: 2), postImage: img('mine5', 200, 200)),
        AppNotification(type: NotificationType.follow, user: u(7), text: 'started following you.', time: ago(d: 3)),
        AppNotification(type: NotificationType.comment, user: u(1), text: 'commented: "Need this recipe 😋"', time: ago(d: 5), postImage: img('mine7', 200, 200)),
      ];
}
