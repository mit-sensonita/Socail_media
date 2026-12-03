import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversation});
  final Conversation conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => AppScope.read(context).openConversation(widget.conversation));
    _ctrl.addListener(() {
      final v = _ctrl.text.trim().isNotEmpty;
      if (v != _hasText) setState(() => _hasText = v);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final t = (text ?? _ctrl.text).trim();
    if (t.isEmpty) return;
    AppScope.read(context).sendMessage(widget.conversation, t);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context); // rebuild on new messages
    final c = widget.conversation;
    final msgs = c.messages.reversed.toList();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ProfileScreen(user: c.user)),
          ),
          child: Row(children: [
            Avatar(url: c.user.avatar, size: 38, online: c.online),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(c.online ? 'Active now' : c.user.username,
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ]),
          ]),
        ),
        actions: [
          IconButton(icon: const Icon(AppIcons.phone), onPressed: () {}),
          IconButton(icon: const Icon(AppIcons.video), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              itemCount: msgs.length + 1,
              itemBuilder: (_, i) {
                if (i == msgs.length) return _header(c);
                final m = msgs[i];
                // Group bubbles from the same sender
                final nextSame = i > 0 && msgs[i - 1].fromMe == m.fromMe;
                final prevSame = i < msgs.length - 1 && msgs[i + 1].fromMe == m.fromMe;
                return _Bubble(
                  message: m,
                  avatar: c.user.avatar,
                  showAvatar: !m.fromMe && !nextSame,
                  tightTop: prevSame,
                  tightBottom: nextSame,
                );
              },
            ),
          ),
          if (!_hasText)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final q in ['👋 Hi!', 'Sounds good', 'On my way 🚗', 'Haha 😂', 'Thanks! 🙏'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(q),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () => _send(q),
                      ),
                    ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(children: [
                  Container(
                    margin: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [AppColors.primary, AppColors.purple]),
                    ),
                    child: IconButton(
                      icon: const Icon(AppIcons.cameraFill, color: Colors.white, size: 20),
                      onPressed: () {},
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Message...',
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: _hasText
                        ? TextButton(
                            key: const ValueKey('send'),
                            onPressed: _send,
                            child: const Text('Send',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          )
                        : Row(key: const ValueKey('icons'), mainAxisSize: MainAxisSize.min, children: [
                            IconButton(icon: const Icon(AppIcons.mic), onPressed: () {}),
                            IconButton(icon: const Icon(AppIcons.image), onPressed: () {}),
                            IconButton(
                              icon: const Icon(AppIcons.heart),
                              onPressed: () => _send('❤️'),
                            ),
                          ]),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(Conversation c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(children: [
          Avatar(url: c.user.avatar, size: 92),
          const SizedBox(height: 10),
          Text(c.user.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
          Text('${c.user.username} · ${compact(c.user.followers)} followers',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProfileScreen(user: c.user)),
            ),
            child: const Text('View profile'),
          ),
        ]),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.avatar,
    required this.showAvatar,
    required this.tightTop,
    required this.tightBottom,
  });

  final ChatMessage message;
  final String avatar;
  final bool showAvatar;
  final bool tightTop;
  final bool tightBottom;

  @override
  Widget build(BuildContext context) {
    final me = message.fromMe;
    final scheme = Theme.of(context).colorScheme;
    const r = Radius.circular(20);
    const s = Radius.circular(6);
    final isEmojiOnly = message.text.runes.length <= 2 && !RegExp(r'[a-zA-Z0-9]').hasMatch(message.text);

    final radius = me
        ? BorderRadius.only(
            topLeft: r, bottomLeft: r, topRight: tightTop ? s : r, bottomRight: tightBottom ? s : r)
        : BorderRadius.only(
            topRight: r, bottomRight: r, topLeft: tightTop ? s : r, bottomLeft: tightBottom ? s : r);

    return Padding(
      padding: EdgeInsets.only(top: tightTop ? 2 : 10),
      child: Row(
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!me) ...[
            showAvatar ? Avatar(url: avatar, size: 28) : const SizedBox(width: 28),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Tooltip(
              message: hhmm(message.time),
              child: isEmojiOnly
                  ? Text(message.text, style: const TextStyle(fontSize: 40))
                  : Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.72),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: me
                            ? const LinearGradient(
                                colors: [AppColors.primary, Color(0xFF5B8DEF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: me ? null : scheme.surfaceContainerHighest,
                        borderRadius: radius,
                      ),
                      child: Text(
                        message.text,
                        style: TextStyle(
                          color: me ? Colors.white : scheme.onSurface,
                          fontSize: 15,
                          height: 1.3,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
