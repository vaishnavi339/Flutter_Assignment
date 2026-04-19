import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feed/data/post_repository.dart';
import '../../feed/models/feed_post.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({
    required this.post,
    required this.heroTag,
    super.key,
  });

  final FeedPost post;
  final String heroTag;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen>
    with SingleTickerProviderStateMixin {
  bool _isDownloading = false;

  // Drives the slide+fade entry of the content below the image.
  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _fadeAnim =
      CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
  late final Animation<Offset> _slideAnim = Tween<Offset>(
    begin: const Offset(0, 0.12),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    // Start after the Hero flight settles (~300 ms).
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        title: const Text('Detail'),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // ── Image (Hero + tiered load) ──────────────────────────────────
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final dpr = MediaQuery.devicePixelRatioOf(context);
                  final dim = (constraints.maxWidth * dpr).round();
                  final safeDim = dim < 1 ? 1 : dim;
                  final thumbDim = safeDim > 300 ? 300 : safeDim;

                  return Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      // Thumb from cache — instant via Hero.
                      Hero(
                        tag: widget.heroTag,
                        child: CachedNetworkImage(
                          imageUrl: widget.post.mediaThumbUrl,
                          fit: BoxFit.cover,
                          memCacheWidth: thumbDim,
                          memCacheHeight: thumbDim,
                          placeholderFadeInDuration: Duration.zero,
                          fadeInDuration: const Duration(milliseconds: 100),
                        ),
                      ),
                      // Mobile-res fades in on top.
                      Image(
                        image: ResizeImage.resizeIfNeeded(
                          safeDim,
                          safeDim,
                          CachedNetworkImageProvider(widget.post.mediaMobileUrl),
                        ),
                        fit: BoxFit.cover,
                        frameBuilder: (_, child, frame, wasSyncLoaded) =>
                            AnimatedOpacity(
                          opacity: frame == null && !wasSyncLoaded ? 0 : 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          child: child,
                        ),
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // ── Slide+fade content ──────────────────────────────────────────
          FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Full Resolution',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'The feed shows a compressed thumbnail to save data. '
                      'Tap below to fetch the original high-resolution file.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    // Image tier indicator row
                    _TierRow(
                      tiers: const ['Thumb · 300px', 'Mobile · 1080px', 'Raw · original'],
                      activeTier: 1, // mobile is already loaded
                    ),
                    const SizedBox(height: 32),
                    _DownloadButton(
                      isDownloading: _isDownloading,
                      onPressed: _downloadHighRes,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadHighRes() async {
    setState(() => _isDownloading = true);
    try {
      final path = await ref.read(postRepositoryProvider).downloadHighResolution(
            postId: widget.post.id,
            imageUrl: widget.post.mediaRawUrl,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved to $path')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Download failed. Please try again.')),
        );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }
}

// ── Small composable widgets ──────────────────────────────────────────────────

class _TierRow extends StatelessWidget {
  const _TierRow({required this.tiers, required this.activeTier});
  final List<String> tiers;
  final int activeTier;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: List.generate(tiers.length, (i) {
        final active = i <= activeTier;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEAF2FF) : const Color(0xFFF2F5FA),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            tiers[i],
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF2254B7) : const Color(0xFF8A97A8),
              letterSpacing: 0.1,
            ),
          ),
        );
      }),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({
    required this.isDownloading,
    required this.onPressed,
  });

  final bool isDownloading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: isDownloading ? null : onPressed,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isDownloading
                ? const SizedBox(
                    key: ValueKey('spinner'),
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white70,
                    ),
                  )
                : const Icon(
                    Icons.download_rounded,
                    key: ValueKey('icon'),
                    size: 20,
                  ),
          ),
          label: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: Text(
              isDownloading ? 'Downloading…' : 'Download High-Res',
              key: ValueKey(isDownloading),
            ),
          ),
        ),
      ),
    );
  }
}
