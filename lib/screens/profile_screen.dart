import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/post_card.dart';
import 'chat_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user, this.isTab = false});
  final AppUser user;
  final bool isTab;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isMe = user.id == state.me.id;
    final shown = isMe ? state.me : user;
    final images = isMe
        ? state.myPostImages
        : [for (var i = 0; i < 12; i++) img('${user.id}-p$i', 600, 600)];
    final following = state.isFollowing(user);
    final followers = shown.followers + (!isMe && following ? 1 : 0);

    return DefaultTabController(
      length: isMe ? 3 : 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !isTab,
          title: Row(mainAxisSize: MainAxisSize.min, children: [
            if (isMe) const Icon(AppIcons.lock, size: 18),
            if (isMe) const SizedBox(width: 6),
            Text(shown.username),
            if (shown.verified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 16)],
          ]),
          actions: [
            if (isMe)
              IconButton(
                icon: const Icon(AppIcons.menu),
                onPressed: () => _settings(context),
              )
            else
              IconButton(icon: const Icon(AppIcons.moreVert), onPressed: () {}),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Avatar(url: shown.avatar, size: 86, ring: true, seen: isMe),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _Stat(value: compact(state.postCount(shown)), label: 'Posts'),
                              _Stat(value: compact(followers), label: 'Followers'),
                              _Stat(value: compact(shown.following), label: 'Following'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(shown.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    if (shown.bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(shown.bio, style: const TextStyle(height: 1.4)),
                    ],
                    const SizedBox(height: 4),
                    const Text('linktr.ee/portfolio',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    Row(children: isMe ? _myButtons(context) : _otherButtons(context, following)),
                    const SizedBox(height: 16),
                    _Highlights(seed: shown.id, isMe: isMe),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabHeader(
                TabBar(
                  indicatorColor: Theme.of(context).colorScheme.onSurface,
                  labelColor: Theme.of(context).colorScheme.onSurface,
                  unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: [
                    const Tab(icon: Icon(AppIcons.grid)),
                    const Tab(icon: Icon(AppIcons.tagged)),
                    if (isMe) const Tab(icon: Icon(AppIcons.bookmark)),
                  ],
                ),
                Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _Grid(images: images),
              _Grid(images: [for (var i = 0; i < 6; i++) img('${shown.id}-tag$i', 600, 600)]),
              if (isMe)
                state.savedPosts.isEmpty
                    ? const _Empty(
                        icon: AppIcons.bookmark,
                        title: 'Save posts you love',
                        subtitle: 'Tap the bookmark on any post to save it here.',
                      )
                    : ListView(children: [for (final p in state.savedPosts) PostCard(post: p)]),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _myButtons(BuildContext context) => [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            child: const Text('Edit profile', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: () => showSnack(context, 'Profile link copied', icon: AppIcons.link),
            child: const Text('Share profile', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(42, 40), padding: EdgeInsets.zero),
          onPressed: () {},
          child: const Icon(AppIcons.userPlus, size: 20),
        ),
      ];

  List<Widget> _otherButtons(BuildContext context, bool following) {
    final state = AppScope.read(context);
    return [
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: following
              ? OutlinedButton(
                  key: const ValueKey('f'),
                  onPressed: () => state.toggleFollow(user),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Following', style: TextStyle(fontWeight: FontWeight.w600)),
                    Icon(AppIcons.caretDown, size: 20),
                  ]),
                )
              : FilledButton(
                  key: const ValueKey('nf'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => state.toggleFollow(user),
                  child: const Text('Follow'),
                ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: OutlinedButton(
          onPressed: () {
            final convo = state.conversations.firstWhere(
              (c) => c.user.id == user.id,
              orElse: () {
                final c = Conversation(user: user, messages: []);
                state.conversations.insert(0, c);
                return c;
              },
            );
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ChatScreen(conversation: convo)),
            );
          },
          child: const Text('Message', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    ];
  }

  void _settings(BuildContext context) {
    final state = AppScope.read(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: state,
        builder: (ctx, _) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SwitchListTile(
              secondary: Icon(state.darkMode ? AppIcons.moon : AppIcons.sun),
              title: const Text('Dark mode'),
              value: state.darkMode,
              onChanged: (_) => state.toggleDarkMode(),
            ),
            const ListTile(leading: Icon(AppIcons.settings), title: Text('Settings and privacy')),
            const ListTile(leading: Icon(AppIcons.history), title: Text('Your activity')),
            const ListTile(leading: Icon(AppIcons.qrCode), title: Text('QR code')),
            ListTile(
              leading: const Icon(AppIcons.bookmark),
              title: const Text('Saved'),
              trailing: Text('${state.savedPosts.length}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(AppIcons.logout, color: Colors.redAccent),
              title: const Text('Log out', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
            ),
          ]),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]);
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.seed, required this.isMe});
  final String seed;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    const names = ['Travel', 'Food', 'Friends', 'Work', 'Pets', '2026'];
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: names.length + (isMe ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          if (isMe && i == names.length) {
            return Column(children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: const Icon(AppIcons.add, size: 30),
              ),
              const SizedBox(height: 6),
              const Text('New', style: TextStyle(fontSize: 12)),
            ]);
          }
          return Column(children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: ClipOval(
                child: SizedBox(width: 56, height: 56, child: NetImage(img('$seed-hl$i', 200, 200))),
              ),
            ),
            const SizedBox(height: 6),
            Text(names[i], style: const TextStyle(fontSize: 12)),
          ]);
        },
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.images});
  final List<String> images;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const _Empty(
          icon: AppIcons.camera, title: 'No posts yet', subtitle: 'Share your first photo.');
    }
    return GridView.builder(
      padding: const EdgeInsets.only(top: 2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: images.length,
      itemBuilder: (context, i) => GestureDetector(
        onTap: () => showDialog(
          context: context,
          builder: (_) => Dialog(
            insetPadding: const EdgeInsets.all(20),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: AspectRatio(aspectRatio: 1, child: NetImage(images[i])),
          ),
        ),
        child: NetImage(images[i]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2),
            ),
            child: Icon(icon, size: 36),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: muted)),
        ]),
      ),
    );
  }
}

class _TabHeader extends SliverPersistentHeaderDelegate {
  _TabHeader(this.tabBar, this.bg);
  final TabBar tabBar;
  final Color bg;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: bg, child: tabBar);

  @override
  bool shouldRebuild(covariant _TabHeader old) => old.tabBar != tabBar || old.bg != bg;
}
