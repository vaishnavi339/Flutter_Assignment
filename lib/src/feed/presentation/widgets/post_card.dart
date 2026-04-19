import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../models/feed_post.dart';
import 'image_error_fallback.dart';

/// Stateful only for: debug rebuild counter + like-button spring animation.
/// All feed state lives in [FeedController].
class PostCard extends StatefulWidget {
  const PostCard({
    required this.post,
    required this.heroTag,
    required this.onLikePressed,
    required this.onTap,
    super.key,
  });

  final FeedPost post;
  final String heroTag;
  final VoidCallback onLikePressed;
  final VoidCallback onTap;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  int _rebuildCount = 0;
  // Drives the press-down scale on the card image area.
  bool _pressing = false;

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      _rebuildCount++;
      if (_rebuildCount > 1) {
        debugPrint(
          '[PostCard] post=${widget.post.id.substring(0, 8)} '
          'rebuild #$_rebuildCount '
          '(isLiked=${widget.post.isLiked}, likes=${widget.post.likeCount})',
        );
      }
    }

    final theme = Theme.of(context);
    final post = widget.post;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x260B1A34),
              blurRadius: 36,
              spreadRadius: -8,
              offset: Offset(0, 24),
            ),
            BoxShadow(
              color: Color(0x141F6FEB),
              blurRadius: 52,
              spreadRadius: -16,
              offset: Offset(0, 22),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ── Tappable image + header area ──────────────────────────────
              GestureDetector(
                onTapDown: (_) => setState(() => _pressing = true),
                onTapUp: (_) {
                  setState(() => _pressing = false);
                  widget.onTap();
                },
                onTapCancel: () => setState(() => _pressing = false),
                child: AnimatedScale(
                  scale: _pressing ? 0.977 : 1.0,
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _CardHeader(post: post, theme: theme),
                      AspectRatio(
                        aspectRatio: 1,
                        child: Hero(
                          tag: widget.heroTag,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final dpr = MediaQuery.devicePixelRatioOf(context);
                              final dim = (constraints.maxWidth * dpr).round();
                              return ImageErrorFallback(
                                imageUrl: post.mediaThumbUrl,
                                fit: BoxFit.cover,
                                memCacheWidth: dim < 1 ? 1 : dim,
                                memCacheHeight: dim < 1 ? 1 : dim,
                              );
                            },
                          ),
                        ),
                      ),
                      _CardBody(theme: theme),
                    ],
                  ),
                ),
              ),

              // ── Footer: hint + like button ────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 16, 16),
                child: Row(
                  children: <Widget>[
                    Text(
                      'Tap to view full image',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF8A97A8),
                      ),
                    ),
                    const Spacer(),
                    _LikeButton(
                      isLiked: post.isLiked,
                      count: post.likeCount,
                      onPressed: widget.onLikePressed,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets (const-constructible, no rebuilds unless props change) ────────

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.post, required this.theme});
  final FeedPost post;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Performance Capture',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  _timestamp(post.createdAt),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Chip(label: '1080p'),
        ],
      ),
    );
  }

  static String _timestamp(DateTime dt) {
    final l = dt.toLocal();
    final mm = l.minute.toString().padLeft(2, '0');
    final hh = l.hour.toString().padLeft(2, '0');
    final dd = l.day.toString().padLeft(2, '0');
    final mo = l.month.toString().padLeft(2, '0');
    return '${l.year}-$mo-$dd · $hh:$mm';
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF2254B7),
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Text(
        'Thumbnail-only feed rendering keeps RAM stable during fast scrolls.',
        style: theme.textTheme.bodyMedium,
      ),
    );
  }
}

/// Like button with a spring-scale pop on every tap.
/// Uses [TweenAnimationBuilder] so no extra [AnimationController] is needed.
class _LikeButton extends StatefulWidget {
  const _LikeButton({
    required this.isLiked,
    required this.count,
    required this.onPressed,
  });

  final bool isLiked;
  final int count;
  final VoidCallback onPressed;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> {
  // Toggled on each tap to restart the tween from 0 → 1.
  bool _animTrigger = false;

  void _handleTap() {
    setState(() => _animTrigger = !_animTrigger);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_animTrigger),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 380),
        curve: Curves.elasticOut,
        builder: (_, t, __) {
          // Scale: 1.0 → 1.28 → 1.0 (spring overshoot via elasticOut)
          final scale = 1.0 + 0.28 * (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: widget.isLiked
                    ? const Color(0xFFFFEEF2)
                    : const Color(0xFFF2F5FA),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: anim,
                      child: child,
                    ),
                    child: Icon(
                      widget.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(widget.isLiked),
                      color: widget.isLiked
                          ? const Color(0xFFE24064)
                          : const Color(0xFF5F6F86),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.4),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Text(
                      '${widget.count}',
                      key: ValueKey(widget.count),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: widget.isLiked
                            ? const Color(0xFFC52D50)
                            : const Color(0xFF455468),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
