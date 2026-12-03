import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../data/mock_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Two-step composer: pick photos (up to 5) → write caption & share.
/// Uses a sample gallery so it works with zero plugins; swap in
/// `image_picker` for real device photos.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _gallery = MockData.galleryImages();
  final List<String> _selected = [];
  final _caption = TextEditingController();
  final _location = TextEditingController();
  int _step = 0;
  bool _posting = false;
  int _filter = 0;

  static const _filters = <String, List<double>?>{
    'Normal': null,
    'Warm': [1.1, 0, 0, 0, 10, 0, 1.0, 0, 0, 5, 0, 0, 0.9, 0, 0, 0, 0, 0, 1, 0],
    'Cool': [0.9, 0, 0, 0, 0, 0, 1.0, 0, 0, 5, 0, 0, 1.15, 0, 10, 0, 0, 0, 1, 0],
    'Mono': [0.33, 0.59, 0.11, 0, 0, 0.33, 0.59, 0.11, 0, 0, 0.33, 0.59, 0.11, 0, 0, 0, 0, 0, 1, 0],
    'Vivid': [1.3, -0.1, -0.1, 0, 0, -0.1, 1.3, -0.1, 0, 0, -0.1, -0.1, 1.3, 0, 0, 0, 0, 0, 1, 0],
    'Fade': [0.85, 0, 0, 0, 30, 0, 0.85, 0, 0, 30, 0, 0, 0.85, 0, 30, 0, 0, 0, 1, 0],
  };

  @override
  void dispose() {
    _caption.dispose();
    _location.dispose();
    super.dispose();
  }

  void _toggle(String url) {
    setState(() {
      if (_selected.contains(url)) {
        _selected.remove(url);
      } else if (_selected.length < 5) {
        _selected.add(url);
      } else {
        showSnack(context, 'You can select up to 5 photos', icon: AppIcons.info);
      }
    });
  }

  Future<void> _share() async {
    setState(() => _posting = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    AppScope.read(context).createPost(
      images: List.of(_selected),
      caption: _caption.text.trim().isEmpty ? '✨' : _caption.text.trim(),
      location: _location.text.trim().isEmpty ? null : _location.text.trim(),
    );
    showSnack(context, 'Your post has been shared!');
    Navigator.of(context).pop(true);
  }

  Widget _filtered(String url, int f) {
    final m = _filters.values.elementAt(f);
    final img = NetImage(url);
    return m == null ? img : ColorFiltered(colorFilter: ColorFilter.matrix(m), child: img);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(_step == 0 ? AppIcons.close : AppIcons.back),
            onPressed: () => _step == 0 ? Navigator.pop(context) : setState(() => _step = 0),
          ),
          title: Text(_step == 0 ? 'New post' : 'Details'),
          actions: [
            if (_step == 0)
              TextButton(
                onPressed: _selected.isEmpty ? null : () => setState(() => _step = 1),
                child: const Text('Next', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _posting
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                            width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : TextButton(
                        onPressed: _share,
                        child: const Text('Share',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
              ),
          ],
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _step == 0 ? _pickStep() : _detailsStep(),
        ),
      ),
    );
  }

  Widget _pickStep() {
    final preview = _selected.isEmpty ? _gallery.first : _selected.last;
    return Column(
      key: const ValueKey('pick'),
      children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: Stack(fit: StackFit.expand, children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _filtered(preview, _filter),
            ),
            if (_selected.isEmpty)
              Container(
                color: Colors.black38,
                alignment: Alignment.center,
                child: const Text('Tap photos below to select',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
        // Filters
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final sel = i == _filter;
              return GestureDetector(
                onTap: () => setState(() => _filter = i),
                child: Column(children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: sel ? AppColors.primary : Colors.transparent, width: 2.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: _filtered(preview, i),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(_filters.keys.elementAt(i),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                          color: sel ? AppColors.primary : null)),
                ]),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(children: [
            const Text('Recents', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const Icon(AppIcons.caretDown),
            const Spacer(),
            Text('${_selected.length}/5 selected',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: _gallery.length,
            itemBuilder: (_, i) {
              final url = _gallery[i];
              final idx = _selected.indexOf(url);
              return GestureDetector(
                onTap: () => _toggle(url),
                child: Stack(fit: StackFit.expand, children: [
                  NetImage(url),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    color: idx >= 0 ? Colors.white38 : Colors.transparent,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: idx >= 0 ? AppColors.primary : Colors.black26,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: idx >= 0
                          ? Text('${idx + 1}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))
                          : null,
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _detailsStep() {
    final state = AppScope.of(context);
    return ListView(
      key: const ValueKey('details'),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(url: state.me.avatar, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _caption,
                maxLines: 5,
                minLines: 3,
                maxLength: 2200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Write a caption... #hashtags @mentions'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _selected.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => SizedBox(
              width: 110,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _filtered(_selected[i], _filter),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _location,
          decoration: const InputDecoration(
            hintText: 'Add location',
            prefixIcon: Icon(AppIcons.location),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final l in ['Phnom Penh', 'Siem Reap', 'Kampot', 'Bangkok'])
              ActionChip(
                label: Text(l),
                avatar: const Icon(AppIcons.location, size: 16),
                onPressed: () => _location.text = l,
              ),
          ],
        ),
        const SizedBox(height: 16),
        _option(AppIcons.userPlus, 'Tag people'),
        _option(AppIcons.music, 'Add music'),
        _option(AppIcons.globe, 'Audience', trailing: 'Everyone'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(AppIcons.comment),
          title: const Text('Allow comments'),
          value: true,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _posting ? null : _share,
          icon: const Icon(AppIcons.sendFill),
          label: const Text('Share post'),
        ),
      ],
    );
  }

  Widget _option(IconData icon, String title, {String? trailing}) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(title),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (trailing != null)
            Text(trailing,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const Icon(AppIcons.caretRight),
        ]),
        onTap: () {},
      );
}
