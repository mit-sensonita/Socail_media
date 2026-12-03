import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/post_card.dart';
import '../widgets/story_bar.dart';
import 'chat_list_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => FeedScreenState();
}

class FeedScreenState extends State<FeedScreen> {
  final _scroll = ScrollController();

  void scrollToTop() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _addStory() {
    final state = AppScope.read(context);
    final options = [for (var i = 0; i < 9; i++) img('mystory$i', 720, 1280)];
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: [
            const Text('Add to your story',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 9 / 16,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: options.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () {
                    state.addStory(options[i]);
                    Navigator.pop(ctx);
                    showSnack(context, 'Your story was shared');
                  },
                  child: NetImage(options[i], radius: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return RefreshIndicator(
      color: AppColors.primary,
      edgeOffset: 100,
      onRefresh: state.refreshFeed,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: const BrandLogo(),
            actions: [
              IconButton(
                tooltip: 'Messages',
                icon: Badge2(
                  count: state.unreadMessages,
                  child: const Icon(AppIcons.comment),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ChatListScreen()),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          SliverToBoxAdapter(
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              margin: const EdgeInsets.only(bottom: 10),
              child: StoryBar(onAddStory: _addStory),
            ),
          ),
          SliverList.builder(
            itemCount: state.posts.length,
            itemBuilder: (_, i) => PostCard(key: ValueKey(state.posts[i].id), post: state.posts[i]),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Column(children: [
                Icon(AppIcons.check, size: 40, color: AppColors.primary),
                SizedBox(height: 8),
                Text("You're all caught up", style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 2),
                Text('You have seen all new posts.', style: TextStyle(color: Colors.grey)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
