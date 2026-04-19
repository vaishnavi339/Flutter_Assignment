import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/feed_post.dart';
import '../state/feed_controller.dart';
import '../state/feed_state.dart';
import '../../post/presentation/post_detail_screen.dart';
import 'image_preloader.dart';
import 'widgets/feed_error_view.dart';
import 'widgets/post_card.dart';
import 'widgets/post_card_skeleton.dart';
import 'widgets/shimmer_box.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  int? _lastMessageId;
  int _screenRebuildCount = 0;

  final _preloader = ImagePreloader(lookahead: 3, maxCacheSize: 60);

  // How many skeleton cards to show during initial load.
  static const _skeletonCount = 5;

  @override
  void dispose() {
    _preloader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      _screenRebuildCount++;
      debugPrint('[FeedScreen] build #$_screenRebuildCount');
    }
    final state = ref.watch(feedControllerProvider);

    ref.listen<FeedState>(feedControllerProvider, (_, next) {
      final msg = next.uiMessage;
      if (msg != null && msg.id != _lastMessageId) {
        _lastMessageId = msg.id;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg.text)));
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Feed'),
        centerTitle: true,
        elevation: 0,
      ),
      // ShimmerScope sits here so one AnimationController drives every
      // skeleton visible on screen — skeletons during initial load AND
      // the single skeleton shown at the bottom during pagination.
      body: ShimmerScope(child: _buildBody(state)),
    );
  }

  Widget _buildBody(FeedState state) {
    // ── Initial load: show a full screen of skeleton cards ─────────────────
    if (state.isLoadingInitial && state.posts.isEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: _skeletonCount,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: PostCardSkeleton(),
        ),
      );
    }

    if (state.initialErrorMessage != null && state.posts.isEmpty) {
      return FeedErrorView(
        message: state.initialErrorMessage!,
        onRetry: ref.read(feedControllerProvider.notifier).loadInitial,
      );
    }

    final thumbUrls = state.posts.map((p) => p.mediaThumbUrl).toList();

    return RefreshIndicator(
      onRefresh: ref.read(feedControllerProvider.notifier).refreshFeed,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        // +1 for the pagination sentinel (skeleton or nothing)
        itemCount: state.posts.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          // ── Pagination sentinel: one skeleton card ──────────────────────
          if (index == state.posts.length) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => ref.read(feedControllerProvider.notifier).loadMore(),
            );
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: PostCardSkeleton(),
            );
          }

          _preloader.preloadAround(
            thumbUrls: thumbUrls,
            currentIndex: index,
            context: context,
          );

          final post = state.posts[index];

          // AnimatedSwitcher fades the real card in over 280 ms, replacing
          // whatever was at this slot (skeleton or previous card).
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: Padding(
              // Key on post.id so AnimatedSwitcher detects the slot change.
              key: ValueKey(post.id),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: PostCard(
                post: post,
                heroTag: 'post_${post.id}',
                onLikePressed: () =>
                    ref.read(feedControllerProvider.notifier).toggleLike(post.id),
                onTap: () => _openDetail(post),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openDetail(FeedPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostDetailScreen(
          post: post,
          heroTag: 'post_${post.id}',
        ),
      ),
    );
  }
}
