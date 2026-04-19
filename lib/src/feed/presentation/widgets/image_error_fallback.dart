import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Drop-in replacement for [CachedNetworkImage]'s errorWidget.
/// Shows a broken-image placeholder with a tap-to-retry affordance.
/// Tapping increments an internal key, which rebuilds [CachedNetworkImage]
/// and triggers a fresh network attempt.
class ImageErrorFallback extends StatefulWidget {
  const ImageErrorFallback({
    super.key,
    required this.imageUrl,
    required this.fit,
    this.memCacheWidth,
    this.memCacheHeight,
    this.fadeInDuration = const Duration(milliseconds: 150),
  });

  final String imageUrl;
  final BoxFit fit;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final Duration fadeInDuration;

  @override
  State<ImageErrorFallback> createState() => _ImageErrorFallbackState();
}

class _ImageErrorFallbackState extends State<ImageErrorFallback> {
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      key: ValueKey(_retryKey),
      imageUrl: widget.imageUrl,
      fit: widget.fit,
      memCacheWidth: widget.memCacheWidth,
      memCacheHeight: widget.memCacheHeight,
      fadeInDuration: widget.fadeInDuration,
      placeholderFadeInDuration: Duration.zero,
      placeholder: (_, __) => const _ImageLoadingPlaceholder(),
      errorWidget: (_, __, ___) => _ImageFailedPlaceholder(
        onRetry: () => setState(() => _retryKey++),
      ),
    );
  }
}

class _ImageLoadingPlaceholder extends StatelessWidget {
  const _ImageLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFDDE8FF), Color(0xFFF3F7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}

class _ImageFailedPlaceholder extends StatelessWidget {
  const _ImageFailedPlaceholder({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onRetry,
      child: const ColoredBox(
        color: Color(0xFFEDF0F5),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.broken_image_outlined,
                color: Color(0xFF8A97A8),
                size: 36,
              ),
              SizedBox(height: 8),
              Text(
                'Tap to retry',
                style: TextStyle(
                  color: Color(0xFF8A97A8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
