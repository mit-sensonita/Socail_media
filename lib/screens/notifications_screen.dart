import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final all = state.notifications;
    final now = DateTime.now();
    final today = all.where((n) => now.difference(n.time).inHours < 24).toList();
    final week = all
        .where((n) => now.difference(n.time).inHours >= 24 && now.difference(n.time).inDays < 7)
        .toList();
    final earlier = all.where((n) => now.difference(n.time).inDays >= 7).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activity'),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(fontWeight: FontWeight.w700),
            tabs: [Tab(text: 'All'), Tab(text: 'Follows')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              children: [
                _requests(context),
                if (today.isNotEmpty) ..._section(context, 'Today', today),
                if (week.isNotEmpty) ..._section(context, 'This week', week),
                if (earlier.isNotEmpty) ..._section(context, 'Earlier', earlier),
              ],
            ),
            ListView(
              children: _section(
                context,
                'New followers',
                all.where((n) => n.type == NotificationType.follow).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requests(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        leading: SizedBox(
          width: 48,
          height: 48,
          child: Stack(children: [
            const Positioned(left: 0, top: 0, child: Avatar(url: 'https://i.pravatar.cc/200?img=5', size: 32)),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor, shape: BoxShape.circle),
                child: const Avatar(url: 'https://i.pravatar.cc/200?img=8', size: 30),
              ),
            ),
          ]),
        ),
        title: const Text('Follow requests', style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text('mina.k + 4 others'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: const [
          CircleAvatar(radius: 4, backgroundColor: AppColors.accent),
          SizedBox(width: 6),
          Icon(AppIcons.caretRight),
        ]),
        onTap: () {},
      );

  List<Widget> _section(BuildContext context, String title, List<AppNotification> items) => [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ),
        for (final n in items) _NotificationTile(n: n),
      ];
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n});
  final AppNotification n;

  IconData get _icon => switch (n.type) {
        NotificationType.like => AppIcons.heartFill,
        NotificationType.comment => AppIcons.commentFill,
        NotificationType.follow => AppIcons.userPlus,
        NotificationType.mention => AppIcons.at,
      };

  Color get _color => switch (n.type) {
        NotificationType.like => AppColors.accent,
        NotificationType.comment => AppColors.primary,
        NotificationType.follow => AppColors.purple,
        NotificationType.mention => const Color(0xFFFFA726),
      };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    Widget trailing;
    if (n.type == NotificationType.follow) {
      final f = state.isFollowing(n.user);
      trailing = SizedBox(
        width: 108,
        height: 36,
        child: f
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                onPressed: () => state.toggleFollow(n.user),
                child: const Text('Following'),
              )
            : FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => state.toggleFollow(n.user),
                child: const Text('Follow back', style: TextStyle(fontSize: 13)),
              ),
      );
    } else if (n.postImage != null) {
      trailing = SizedBox(width: 46, height: 46, child: NetImage(n.postImage!, radius: 8));
    } else {
      trailing = const SizedBox.shrink();
    }

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(user: n.user)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            Stack(clipBehavior: Clip.none, children: [
              Avatar(url: n.user.avatar, size: 48),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                  ),
                  child: Icon(_icon, size: 10, color: Colors.white),
                ),
              ),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${n.user.username} ',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: '${n.text} '),
                  TextSpan(text: timeAgo(n.time, short: true), style: TextStyle(color: muted)),
                ]),
                style: const TextStyle(height: 1.35),
              ),
            ),
            const SizedBox(width: 10),
            trailing,
          ],
        ),
      ),
    );
  }
}
