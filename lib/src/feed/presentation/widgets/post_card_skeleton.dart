import 'package:flutter/material.dart';
import 'shimmer_box.dart';

/// Pixel-accurate skeleton of [PostCard].
/// Matches: card shape + shadow, header row, 1:1 image area, body line, footer row.
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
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
              // ── Header row ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const <Widget>[
                          ShimmerBox(width: 140, height: 14),
                          SizedBox(height: 8),
                          ShimmerBox(width: 90, height: 11),
                        ],
                      ),
                    ),
                    const ShimmerBox(width: 80, height: 32, borderRadius: 999),
                  ],
                ),
              ),

              // ── Image area (1:1) ──────────────────────────────────────────
              AspectRatio(
                aspectRatio: 1,
                child: ShimmerBox(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 0,
                ),
              ),

              // ── Body text line ────────────────────────────────────────────
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: ShimmerBox(width: double.infinity, height: 13),
              ),

              // ── Footer row ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: const <Widget>[
                    ShimmerBox(width: 100, height: 13),
                    Spacer(),
                    ShimmerBox(width: 72, height: 36, borderRadius: 999),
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
