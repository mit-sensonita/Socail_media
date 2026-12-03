import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../theme.dart';

/// Network image with a soft placeholder and graceful error state.
class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover, this.radius = 0});
  final String url;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ph = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget child;
    if (url.startsWith('http')) {
      child = Image.network(
        url,
        fit: fit,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
          opacity: sync || frame != null ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: child,
        ),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(color: ph),
        errorBuilder: (_, __, ___) => Container(
          color: ph,
          alignment: Alignment.center,
          child: Icon(AppIcons.imageBroken,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    } else {
      child = Container(color: ph);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(color: ph, child: child),
    );
  }
}

/// Circular avatar with optional story ring.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.url,
    this.size = 40,
    this.ring = false,
    this.seen = false,
    this.online = false,
  });

  final String url;
  final double size;
  final bool ring;
  final bool seen;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    Widget img = ClipOval(
      child: SizedBox(width: size, height: size, child: NetImage(url)),
    );

    if (ring) {
      final pad = size * 0.06;
      img = Container(
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: seen ? null : AppColors.storyGradient,
          color: seen ? Theme.of(context).colorScheme.outlineVariant : null,
        ),
        child: Container(
          padding: EdgeInsets.all(pad * 0.8),
          decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
          child: img,
        ),
      );
    }

    if (!online) return img;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        img,
        Positioned(
          right: 1,
          bottom: 1,
          child: Container(
            width: size * 0.28,
            height: size * 0.28,
            decoration: BoxDecoration(
              color: const Color(0xFF2ECC71),
              shape: BoxShape.circle,
              border: Border.all(color: bg, width: 2.5),
            ),
          ),
        ),
      ],
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 15});
  final double size;
  @override
  Widget build(BuildContext context) =>
      Icon(AppIcons.verified, size: size, color: AppColors.primary);
}

/// Gradient wordmark used in app bars and the login screen.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 26});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        colors: [AppColors.primary, AppColors.purple],
      ).createShader(r),
      child: Text(
        'Socially',
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          color: Colors.white,
        ),
      ),
    );
  }
}

class Badge2 extends StatelessWidget {
  const Badge2({super.key, required this.child, required this.count});
  final Widget child;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return child;
    return Badge(
      backgroundColor: AppColors.accent,
      label: Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
      child: child,
    );
  }
}

void showSnack(BuildContext context, String msg, {IconData icon = AppIcons.checkFill}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      content: Row(children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(msg)),
      ]),
    ));
}
