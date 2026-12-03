import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils.dart';
import '../widgets/common.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({super.key, required this.stories, required this.initialIndex});
  final List<Story> stories;
  final int initialIndex;

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen>
    with SingleTickerProviderStateMixin {
  late int _user = widget.initialIndex;
  int _frame = 0;
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    });
  final _reply = TextEditingController();
  final _replyFocus = FocusNode();

  Story get _story => widget.stories[_user];

  @override
  void initState() {
    super.initState();
    _replyFocus.addListener(() {
      _replyFocus.hasFocus ? _progress.stop() : _progress.forward();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    AppScope.read(context).markStorySeen(_story);
    _progress.forward(from: 0);
  }

  void _next() {
    if (_frame < _story.images.length - 1) {
      setState(() => _frame++);
      _progress.forward(from: 0);
    } else if (_user < widget.stories.length - 1) {
      setState(() {
        _user++;
        _frame = 0;
      });
      _start();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _prev() {
    if (_frame > 0) {
      setState(() => _frame--);
    } else if (_user > 0) {
      setState(() {
        _user--;
        _frame = 0;
      });
    }
    _progress.forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    _reply.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _story;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTapUp: (d) => d.globalPosition.dx < width / 3 ? _prev() : _next(),
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) => _progress.forward(),
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: NetImage(s.images[_frame], key: ValueKey('${s.user.id}-$_frame')),
            ),
            // Top/bottom gradients for legibility
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black54],
                  stops: [0, 0.2, 0.75, 1],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Progress bars
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(
                      children: List.generate(s.images.length, (i) {
                        return Expanded(
                          child: Container(
                            height: 2.5,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: Colors.white30,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: AnimatedBuilder(
                              animation: _progress,
                              builder: (_, __) => FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: i < _frame ? 1 : (i == _frame ? _progress.value : 0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 4, 0),
                    child: Row(
                      children: [
                        Avatar(url: s.user.avatar, size: 34),
                        const SizedBox(width: 10),
                        Text(s.user.username,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w700)),
                        if (s.user.verified) ...[
                          const SizedBox(width: 4),
                          const VerifiedBadge(size: 14),
                        ],
                        const SizedBox(width: 8),
                        Text(timeAgo(s.time, short: true),
                            style: const TextStyle(color: Colors.white70)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(AppIcons.close, color: Colors.white),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _reply,
                            focusNode: _replyFocus,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Send message',
                              hintStyle: const TextStyle(color: Colors.white70),
                              filled: false,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: const BorderSide(color: Colors.white54),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: const BorderSide(color: Colors.white),
                              ),
                            ),
                            onSubmitted: (_) => _sendReply(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(AppIcons.heart, color: Colors.white),
                          onPressed: () => showSnack(context, 'Reacted ❤️', icon: AppIcons.heartFill),
                        ),
                        IconButton(
                          icon: const Icon(AppIcons.send, color: Colors.white),
                          onPressed: _sendReply,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendReply() {
    if (_reply.text.trim().isEmpty) return;
    _reply.clear();
    _replyFocus.unfocus();
    showSnack(context, 'Reply sent to ${_story.user.username}', icon: AppIcons.sendFill);
  }
}
