import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../screens/story_viewer_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

class StoryBar extends StatelessWidget {
  const StoryBar({super.key, required this.onAddStory});
  final VoidCallback onAddStory;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // Unseen stories first.
    final stories = [...state.stories]..sort((a, b) => (a.seen ? 1 : 0) - (b.seen ? 1 : 0));

    return SizedBox(
      height: 124,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: stories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          if (i == 0) {
            final hasMine = state.myStories.isNotEmpty;
            return _StoryItem(
              label: 'Your story',
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Avatar(url: state.me.avatar, size: 62, ring: hasMine, seen: false),
                  if (!hasMine)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor, width: 3),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: const Icon(AppIcons.add, color: Colors.white, size: 18),
                      ),
                    ),
                ],
              ),
              onTap: onAddStory,
            );
          }
          final s = stories[i - 1];
          return _StoryItem(
            label: s.user.username,
            child: Hero(
              tag: 'story-${s.user.id}',
              child: Avatar(url: s.user.avatar, size: 62, ring: true, seen: s.seen),
            ),
            onTap: () {
              final start = state.stories.indexOf(s);
              Navigator.of(context).push(PageRouteBuilder(
                opaque: false,
                transitionDuration: const Duration(milliseconds: 280),
                pageBuilder: (_, __, ___) =>
                    StoryViewerScreen(stories: state.stories, initialIndex: start),
                transitionsBuilder: (_, a, __, child) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.92, end: 1.0)
                        .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
                    child: child,
                  ),
                ),
              ));
            },
          );
        },
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  const _StoryItem({required this.label, required this.child, required this.onTap});
  final String label;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            SizedBox(height: 76, child: Center(child: child)),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
