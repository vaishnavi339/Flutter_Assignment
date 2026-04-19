import 'package:flutter/material.dart';

class FeedErrorView extends StatelessWidget {
  const FeedErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.isEmptyFeed = false,
  });

  final String message;
  final VoidCallback onRetry;
  /// When true, uses a softer "no content" icon instead of an error icon.
  final bool isEmptyFeed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isEmptyFeed
                  ? Icons.photo_library_outlined
                  : Icons.cloud_off_rounded,
              size: 64,
              color: const Color(0xFFB0BAC9),
            ),
            const SizedBox(height: 20),
            Text(
              isEmptyFeed ? 'Nothing here yet' : 'Something went wrong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D3A4A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF66758C),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
