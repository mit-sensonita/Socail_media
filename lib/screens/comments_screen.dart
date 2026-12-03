import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key, required this.post});
  final Post post;

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final v = _ctrl.text.trim().isNotEmpty;
      if (v != _canSend) setState(() => _canSend = v);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    AppScope.read(context).addComment(widget.post, t);
    _ctrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = widget.post;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Comments')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              children: [
                // Caption as first item
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Avatar(url: p.author.avatar, size: 38),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(TextSpan(children: [
                              TextSpan(
                                  text: '${p.author.username} ',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              TextSpan(text: p.caption),
                            ])),
                            const SizedBox(height: 4),
                            Text(timeAgo(p.time, short: true),
                                style: TextStyle(color: muted, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                if (p.comments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Column(children: [
                      Icon(AppIcons.chats, size: 54, color: muted),
                      const SizedBox(height: 10),
                      const Text('No comments yet',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                      const SizedBox(height: 4),
                      Text('Start the conversation.', style: TextStyle(color: muted)),
                    ]),
                  ),
                for (final c in p.comments) _CommentTile(comment: c),
                const SizedBox(height: 12),
              ],
            ),
          ),
          // Quick emoji reactions
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(top: BorderSide(color: Theme.of(context).dividerTheme.color!)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final e in ['❤️', '🙌', '🔥', '👏', '😢', '😍', '😮', '😂'])
                          GestureDetector(
                            onTap: () => _ctrl.text += e,
                            child: Text(e, style: const TextStyle(fontSize: 24)),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 8, 10),
                    child: Row(
                      children: [
                        Avatar(url: state.me.avatar, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _ctrl,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'Add a comment for ${p.author.username}...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        AnimatedOpacity(
                          opacity: _canSend ? 1 : 0.4,
                          duration: const Duration(milliseconds: 150),
                          child: IconButton(
                            icon: const Icon(AppIcons.arrowUp),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _canSend ? _send : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});
  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = comment;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProfileScreen(user: c.author)),
            ),
            child: Avatar(url: c.author.avatar, size: 36),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(c.author.username,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(width: 6),
                  Text(timeAgo(c.time, short: true),
                      style: TextStyle(color: muted, fontSize: 12)),
                ]),
                const SizedBox(height: 3),
                Text(c.text, style: const TextStyle(height: 1.35)),
                const SizedBox(height: 6),
                Row(children: [
                  Text('Reply',
                      style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600)),
                  if (c.likes > 0) ...[
                    const SizedBox(width: 16),
                    Text('${c.likes} ${c.likes == 1 ? 'like' : 'likes'}',
                        style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ]),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              c.liked ? AppIcons.heartFill : AppIcons.heart,
              size: 16,
              color: c.liked ? AppColors.accent : muted,
            ),
            onPressed: () => state.toggleCommentLike(c),
          ),
        ],
      ),
    );
  }
}
