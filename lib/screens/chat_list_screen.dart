import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final convos = state.conversations
        .where((c) =>
            _q.isEmpty ||
            c.user.name.toLowerCase().contains(_q) ||
            c.user.username.contains(_q))
        .toList()
      ..sort((a, b) {
        final at = a.messages.isEmpty ? DateTime(0) : a.messages.last.time;
        final bt = b.messages.isEmpty ? DateTime(0) : b.messages.last.time;
        return bt.compareTo(at);
      });
    final online = state.conversations.where((c) => c.online).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(state.me.username),
        actions: [
          IconButton(icon: const Icon(AppIcons.video), onPressed: () {}),
          IconButton(icon: const Icon(AppIcons.compose), onPressed: () {}),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(AppIcons.search),
              ),
            ),
          ),
          if (_q.isEmpty) ...[
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: online.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _open(online[i]),
                  child: Column(children: [
                    Avatar(url: online[i].user.avatar, size: 62, online: true),
                    const SizedBox(height: 6),
                    Text(online[i].user.name.split(' ').first,
                        style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(children: [
                Text('Messages', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Spacer(),
                Text('Requests',
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
              ]),
            ),
          ],
          for (final c in convos)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Avatar(url: c.user.avatar, size: 54, online: c.online),
              title: Text(c.user.name,
                  style: TextStyle(fontWeight: c.unread ? FontWeight.w800 : FontWeight.w600)),
              subtitle: Row(children: [
                Flexible(
                  child: Text(
                    c.messages.isEmpty
                        ? 'Say hi 👋'
                        : '${c.messages.last.fromMe ? 'You: ' : ''}${c.messages.last.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.unread ? Theme.of(context).colorScheme.onSurface : muted,
                      fontWeight: c.unread ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (c.messages.isNotEmpty)
                  Text(' · ${timeAgo(c.messages.last.time, short: true)}',
                      style: TextStyle(color: muted)),
              ]),
              trailing: c.unread
                  ? const CircleAvatar(radius: 5, backgroundColor: AppColors.primary)
                  : Icon(AppIcons.camera, color: muted),
              onTap: () => _open(c),
            ),
        ],
      ),
    );
  }

  void _open(Conversation c) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ChatScreen(conversation: c)),
      );
}
