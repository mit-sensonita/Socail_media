import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../screens/comments_screen.dart';
import '../screens/profile_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import 'common.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});
  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  int _page = 0;
  bool _expanded = false;

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _doubleTapLike() {
    AppScope.read(context).like(widget.post);
    _heart.forward(from: 0);
  }

  void _openProfile(AppUser u) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(user: u)),
      );

  void _openComments() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CommentsScreen(post: widget.post)),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = widget.post;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _openProfile(p.author),
                  child: Avatar(url: p.author.avatar, size: 36, ring: true, seen: true),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _openProfile(p.author),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(p.author.username,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          ),
                          if (p.author.verified) ...[
                            const SizedBox(width: 4),
                            const VerifiedBadge(size: 14),
                          ],
                        ]),
                        if (p.location != null)
                          Text(p.location!, style: TextStyle(fontSize: 12, color: muted)),
                      ],
                    ),
                  ),
                ),
                if (p.author.id != state.me.id && !state.isFollowing(p.author))
                  TextButton(
                    onPressed: () => state.toggleFollow(p.author),
                    child: const Text('Follow', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                IconButton(
                  icon: const Icon(AppIcons.more),
                  onPressed: () => _showOptions(context),
                ),
              ],
            ),
          ),

          // Media
          GestureDetector(
            onDoubleTap: _doubleTapLike,
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: p.images.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => NetImage(p.images[i]),
                  ),
                  if (p.images.length > 1)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${_page + 1}/${p.images.length}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  Center(child: _BigHeart(controller: _heart)),
                ],
              ),
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                _LikeButton(liked: p.liked, onTap: () => state.toggleLike(p)),
                IconButton(
                  icon: const Icon(AppIcons.comment, size: 25),
                  onPressed: _openComments,
                ),
                IconButton(
                  icon: const Icon(AppIcons.send, size: 25),
                  onPressed: () => _share(context),
                ),
                const Spacer(),
                if (p.images.length > 1)
                  Row(
                    children: List.generate(p.images.length, (i) {
                      final active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                const Spacer(),
                IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Icon(
                      p.saved ? AppIcons.bookmarkFill : AppIcons.bookmark,
                      key: ValueKey(p.saved),
                      size: 27,
                    ),
                  ),
                  onPressed: () {
                    state.toggleSave(p);
                    showSnack(context, p.saved ? 'Saved to your collection' : 'Removed from saved',
                        icon: AppIcons.bookmarkFill);
                  },
                ),
              ],
            ),
          ),

          // Likes, caption, comments
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${withCommas(p.likes)} likes',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: RichText(
                    maxLines: _expanded ? null : 2,
                    overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
                    text: TextSpan(
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                      children: [
                        TextSpan(
                            text: '${p.author.username} ',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        ..._captionSpans(p.caption),
                      ],
                    ),
                  ),
                ),
                if (p.comments.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _openComments,
                    child: Text(
                      p.comments.length == 1
                          ? 'View 1 comment'
                          : 'View all ${p.comments.length} comments',
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(timeAgo(p.time), style: TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _captionSpans(String text) => text.split(' ').map((w) {
        final tag = w.startsWith('#') || w.startsWith('@');
        return TextSpan(
          text: '$w ',
          style: tag ? const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500) : null,
        );
      }).toList();

  void _share(BuildContext context) {
    final state = AppScope.read(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Share', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final c in state.conversations)
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        showSnack(context, 'Sent to ${c.user.name}', icon: AppIcons.sendFill);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(children: [
                          Avatar(url: c.user.avatar, size: 56),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 64,
                            child: Text(c.user.name.split(' ').first,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12)),
                          ),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(AppIcons.link),
              title: const Text('Copy link'),
              onTap: () {
                Navigator.pop(ctx);
                showSnack(context, 'Link copied', icon: AppIcons.link);
              },
            ),
            ListTile(
              leading: const Icon(AppIcons.addCircle),
              title: const Text('Add to your story'),
              onTap: () {
                Navigator.pop(ctx);
                state.addStory(widget.post.images.first);
                showSnack(context, 'Added to your story');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    final state = AppScope.read(context);
    final p = widget.post;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(p.saved ? AppIcons.bookmarkFill : AppIcons.bookmark),
              title: Text(p.saved ? 'Remove from saved' : 'Save'),
              onTap: () {
                state.toggleSave(p);
                Navigator.pop(ctx);
              },
            ),
            if (p.author.id != state.me.id)
              ListTile(
                leading: Icon(state.isFollowing(p.author)
                    ? AppIcons.userMinus
                    : AppIcons.userPlus),
                title: Text(state.isFollowing(p.author) ? 'Unfollow' : 'Follow'),
                onTap: () {
                  state.toggleFollow(p.author);
                  Navigator.pop(ctx);
                },
              ),
            ListTile(
              leading: const Icon(AppIcons.eyeSlash),
              title: const Text('Hide'),
              onTap: () {
                Navigator.pop(ctx);
                showSnack(context, "We'll show fewer posts like this");
              },
            ),
            ListTile(
              leading: const Icon(AppIcons.flag, color: Colors.redAccent),
              title: const Text('Report', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(ctx);
                showSnack(context, 'Thanks for letting us know', icon: AppIcons.flagFill);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LikeButton extends StatefulWidget {
  const _LikeButton({required this.liked, required this.onTap});
  final bool liked;
  final VoidCallback onTap;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  @override
  void didUpdateWidget(covariant _LikeButton old) {
    super.didUpdateWidget(old);
    if (!old.liked && widget.liked) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

    return IconButton(
      onPressed: widget.onTap,
      icon: ScaleTransition(
        scale: scale,
        child: Icon(
          widget.liked ? AppIcons.heartFill : AppIcons.heart,
          color: widget.liked ? AppColors.accent : null,
          size: 27,
        ),
      ),
    );
  }
}

class _BigHeart extends StatelessWidget {
  const _BigHeart({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = controller.value;
        if (t == 0 || t == 1) return const SizedBox.shrink();
        final scale = t < 0.3
            ? Curves.elasticOut.transform(t / 0.3) * 1.0
            : 1.0;
        final opacity = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
        return Opacity(
          opacity: opacity.clamp(0, 1),
          child: Transform.scale(
            scale: scale,
            child: const Icon(
              AppIcons.heartFill,
              color: Colors.white,
              size: 110,
              shadows: [Shadow(blurRadius: 24, color: Colors.black38)],
            ),
          ),
        );
      },
    );
  }
}
