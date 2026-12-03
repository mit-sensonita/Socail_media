import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'create_post_screen.dart';
import 'explore_screen.dart';
import 'feed_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _feedKey = GlobalKey<FeedScreenState>();

  void _onTap(int i) {
    if (i == 2) {
      Navigator.of(context).push(MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CreatePostScreen(),
      )).then((posted) {
        if (posted == true) {
          setState(() => _index = 0);
          _feedKey.currentState?.scrollToTop();
        }
      });
      return;
    }
    if (i == _index && i == 0) _feedKey.currentState?.scrollToTop();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pageIndex = _index > 2 ? _index - 1 : _index;

    return Scaffold(
      body: IndexedStack(
        index: pageIndex,
        children: [
          FeedScreen(key: _feedKey),
          const ExploreScreen(),
          const NotificationsScreen(),
          ProfileScreen(user: state.me, isTab: true),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Theme.of(context).dividerTheme.color!)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onTap,
          destinations: [
            const NavigationDestination(
              icon: Icon(AppIcons.home),
              selectedIcon: Icon(AppIcons.homeFill),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(AppIcons.search),
              selectedIcon: Icon(AppIcons.searchFill),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2BA6B9), Color(0xFF7C5CFF)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(AppIcons.add, color: Colors.white, size: 24),
              ),
              label: 'Create',
            ),
            const NavigationDestination(
              icon: Icon(AppIcons.heart),
              selectedIcon: Icon(AppIcons.heartFill),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: Avatar(url: state.me.avatar, size: 28),
              selectedIcon: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
                child: Avatar(url: state.me.avatar, size: 26),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
