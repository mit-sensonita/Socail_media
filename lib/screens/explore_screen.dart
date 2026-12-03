import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/post_card.dart';
import 'profile_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  final _images = MockData.exploreImages();
  final _categories = const ['For you', 'Travel', 'Food', 'Art', 'Design', 'Fitness', 'Music', 'Style'];
  int _cat = 0;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search people, tags, places',
                prefixIcon: const Icon(AppIcons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(AppIcons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                          FocusScope.of(context).unfocus();
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _query.isEmpty ? _grid() : _results(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _results() {
    final state = AppScope.of(context);
    final users = MockData.users
        .where((u) => u.username.contains(_query) || u.name.toLowerCase().contains(_query))
        .toList();
    if (users.isEmpty) {
      return Center(
        key: const ValueKey('empty'),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(AppIcons.searchOff, size: 54, color: Colors.grey),
          const SizedBox(height: 10),
          Text('No results for "$_query"', style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );
    }
    return ListView.builder(
      key: const ValueKey('results'),
      itemCount: users.length,
      itemBuilder: (_, i) {
        final u = users[i];
        final f = state.isFollowing(u);
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          leading: Avatar(url: u.avatar, size: 48),
          title: Row(children: [
            Text(u.username, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (u.verified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 14)],
          ]),
          subtitle: Text('${u.name} · ${compact(u.followers)} followers'),
          trailing: SizedBox(
            width: 100,
            child: f
                ? OutlinedButton(onPressed: () => state.toggleFollow(u), child: const Text('Following'))
                : FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                    onPressed: () => state.toggleFollow(u),
                    child: const Text('Follow'),
                  ),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ProfileScreen(user: u)),
          ),
        );
      },
    );
  }

  Widget _grid() {
    return CustomScrollView(
      key: const ValueKey('grid'),
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final sel = i == _cat;
                return ChoiceChip(
                  label: Text(_categories[i]),
                  selected: sel,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  side: BorderSide.none,
                  onSelected: (_) => setState(() {
                    _cat = i;
                    _images.shuffle();
                  }),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(child: _suggested()),
        SliverPadding(
          padding: const EdgeInsets.all(2),
          sliver: SliverList.builder(
            itemCount: _images.length ~/ 5,
            itemBuilder: (_, block) => _quilt(block),
          ),
        ),
      ],
    );
  }

  /// Quilted block: one big tile + four small ones, alternating sides.
  Widget _quilt(int block) {
    final base = block * 5;
    final big = _tile(_images[base], big: true);
    final small = [for (var i = 1; i < 5; i++) _tile(_images[base + i])];
    final smallCol = Expanded(
      child: Column(children: [
        Expanded(child: Row(children: [small[0], small[1]])),
        Expanded(child: Row(children: [small[2], small[3]])),
      ]),
    );
    return AspectRatio(
      aspectRatio: 2,
      child: Row(
        children: block.isEven ? [Expanded(child: big), smallCol] : [smallCol, Expanded(child: big)],
      ),
    );
  }

  Widget _tile(String url, {bool big = false}) {
    final child = Padding(
      padding: const EdgeInsets.all(1.5),
      child: GestureDetector(
        onTap: () => _openPost(url),
        child: Stack(fit: StackFit.expand, children: [
          NetImage(url, radius: 4),
          if (big)
            const Positioned(
              top: 8,
              right: 8,
              child: Icon(AppIcons.multiple, color: Colors.white, size: 20,
                  shadows: [Shadow(blurRadius: 6, color: Colors.black45)]),
            ),
        ]),
      ),
    );
    return big ? child : Expanded(child: child);
  }

  void _openPost(String url) {
    final users = MockData.users;
    final author = users[url.hashCode.abs() % users.length];
    final post = Post(
      id: url,
      author: author,
      images: [url],
      caption: 'Exploring new perspectives ✨ #${_categories[_cat].toLowerCase().replaceAll(' ', '')}',
      time: DateTime.now().subtract(Duration(hours: url.length % 20 + 1)),
      likes: 500 + url.hashCode.abs() % 9000,
    );
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Explore')),
        body: SingleChildScrollView(child: PostCard(post: post)),
      ),
    ));
  }

  Widget _suggested() {
    final state = AppScope.of(context);
    final list = MockData.users.where((u) => !state.isFollowing(u)).toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text('Suggested for you',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final u = list[i];
              return Container(
                width: 145,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Theme.of(context).dividerTheme.color!),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProfileScreen(user: u)),
                      ),
                      child: Avatar(url: u.avatar, size: 64),
                    ),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Flexible(
                        child: Text(u.username,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                      if (u.verified) ...[const SizedBox(width: 3), const VerifiedBadge(size: 13)],
                    ]),
                    Text('${compact(u.followers)} followers',
                        style: TextStyle(
                            fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    const Spacer(),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(34),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => state.toggleFollow(u),
                      child: const Text('Follow'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
