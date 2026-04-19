import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../core/app_logger.dart';
import '../data/post_repository.dart';
import '../models/feed_post.dart';
import 'feed_state.dart';

const _tag = 'FeedController';

final feedControllerProvider =
    NotifierProvider<FeedController, FeedState>(FeedController.new);

class FeedController extends Notifier<FeedState> {
  final Map<String, _LikeSyncSession> _likeSyncSessions =
      <String, _LikeSyncSession>{};

  bool _bootstrapped = false;
  int _messageId = 0;

  @override
  FeedState build() {
    ref.onDispose(_dispose);

    if (!_bootstrapped && AppConfig.isSupabaseConfigured) {
      _bootstrapped = true;
      Future<void>.microtask(loadInitial);
    }

    return FeedState.initial();
  }

  Future<void> loadInitial() async {
    if (state.isLoadingInitial) {
      AppLogger.d(_tag, 'loadInitial skipped — already loading');
      return;
    }

    AppLogger.i(_tag, 'loadInitial started');
    state = state.copyWith(
      isLoadingInitial: true,
      clearInitialErrorMessage: true,
    );

    try {
      final posts = await ref.read(postRepositoryProvider).fetchPosts(
            offset: 0,
            limit: AppConfig.pageSize,
          );

      state = state.copyWith(
        posts: _mergeServerPosts(posts),
        isLoadingInitial: false,
        hasMore: posts.length == AppConfig.pageSize,
        clearInitialErrorMessage: true,
      );
      AppLogger.i(_tag, 'loadInitial done — ${posts.length} post(s) hasMore=${posts.length == AppConfig.pageSize}');
    } catch (error, stack) {
      AppLogger.e(_tag, 'loadInitial failed', error, stack);
      state = state.copyWith(
        isLoadingInitial: false,
        initialErrorMessage: _friendlyError(error),
      );
    }
  }

  Future<void> refreshFeed() async {
    if (state.isRefreshing || state.isLoadingInitial || state.isLoadingMore) {
      AppLogger.d(_tag, 'refreshFeed skipped — busy');
      return;
    }

    AppLogger.i(_tag, 'refreshFeed started');
    state = state.copyWith(isRefreshing: true);

    try {
      final posts = await ref.read(postRepositoryProvider).fetchPosts(
            offset: 0,
            limit: AppConfig.pageSize,
          );

      final refreshedTopPage = _mergeServerPosts(posts);
      final refreshedIds = refreshedTopPage.map((post) => post.id).toSet();
      final existingTail = state.posts.where((post) {
        return !refreshedIds.contains(post.id);
      });

      state = state.copyWith(
        posts: <FeedPost>[
          ...refreshedTopPage,
          ...existingTail,
        ],
        isRefreshing: false,
        hasMore: state.hasMore || posts.length == AppConfig.pageSize,
        clearInitialErrorMessage: true,
      );
      AppLogger.i(_tag, 'refreshFeed done — ${posts.length} new post(s)');
    } catch (error, stack) {
      AppLogger.e(_tag, 'refreshFeed failed', error, stack);
      state = state.copyWith(
        isRefreshing: false,
        uiMessage: _buildMessage(_friendlyError(error)),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingInitial ||
        state.isRefreshing ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }

    AppLogger.i(_tag, 'loadMore started — currentCount=${state.posts.length}');
    state = state.copyWith(isLoadingMore: true);

    try {
      final currentIds = state.posts.map((post) => post.id).toSet();
      final morePosts = await ref.read(postRepositoryProvider).fetchPosts(
            offset: state.posts.length,
            limit: AppConfig.pageSize,
          );

      final mergedNewPosts = morePosts.map((post) {
        final optimistic = _currentPostById(post.id);
        return optimistic ?? post;
      }).where((post) => !currentIds.contains(post.id)).toList(growable: false);

      state = state.copyWith(
        posts: <FeedPost>[
          ...state.posts,
          ...mergedNewPosts,
        ],
        isLoadingMore: false,
        hasMore: morePosts.length == AppConfig.pageSize,
        clearPaginationErrorMessage: true,
      );
      AppLogger.i(_tag, 'loadMore done — +${mergedNewPosts.length} post(s) totalCount=${state.posts.length}');
    } catch (error, stack) {
      AppLogger.e(_tag, 'loadMore failed', error, stack);
      state = state.copyWith(
        isLoadingMore: false,
        paginationErrorMessage: _friendlyError(error),
      );
    }
  }

  void toggleLike(String postId) {
    final currentPost = _currentPostById(postId);
    if (currentPost == null) {
      AppLogger.w(_tag, 'toggleLike ignored — post not found postId=${postId.substring(0, 8)}');
      return;
    }

    final newLiked = !currentPost.isLiked;
    AppLogger.i(
      _tag,
      'toggleLike optimistic — postId=${postId.substring(0, 8)} '
      'isLiked=$newLiked count=${currentPost.likeCount + (newLiked ? 1 : -1)}',
    );

    final syncSession = _likeSyncSessions.putIfAbsent(
      postId,
      () => _LikeSyncSession(
        syncedLiked: currentPost.isLiked,
        syncedLikeCount: currentPost.likeCount,
      ),
    );

    final toggledPost = currentPost.copyWith(
      isLiked: newLiked,
      likeCount: math.max(
        0,
        currentPost.likeCount + (newLiked ? 1 : -1),
      ),
    );

    _replacePost(toggledPost);
    _scheduleLikeFlush(postId, syncSession);
  }

  Future<void> _flushLike(String postId) async {
    final syncSession = _likeSyncSessions[postId];
    final currentPost = _currentPostById(postId);

    if (syncSession == null || currentPost == null || syncSession.requestInFlight) {
      return;
    }

    if (currentPost.isLiked == syncSession.syncedLiked) {
      syncSession.dispose();
      _likeSyncSessions.remove(postId);
      return;
    }

    syncSession.requestInFlight = true;
    AppLogger.d(_tag, 'toggleLike RPC fired — postId=${postId.substring(0, 8)}');

    try {
      await ref.read(postRepositoryProvider).toggleLike(postId);

      syncSession.syncedLiked = !syncSession.syncedLiked;
      syncSession.syncedLikeCount = math.max(
        0,
        syncSession.syncedLikeCount + (syncSession.syncedLiked ? 1 : -1),
      );
      AppLogger.i(_tag, 'toggleLike RPC ok — postId=${postId.substring(0, 8)} syncedLiked=${syncSession.syncedLiked}');
    } catch (error, stack) {
      AppLogger.e(_tag, 'toggleLike RPC failed — reverting postId=${postId.substring(0, 8)}', error, stack);
      _replacePost(
        currentPost.copyWith(
          isLiked: syncSession.syncedLiked,
          likeCount: syncSession.syncedLikeCount,
        ),
      );

      syncSession.dispose();
      _likeSyncSessions.remove(postId);

      state = state.copyWith(
        uiMessage: _buildMessage(
          'Could not update the like while offline. The optimistic change was reverted.',
        ),
      );
      return;
    } finally {
      final liveSession = _likeSyncSessions[postId];
      if (liveSession != null) {
        liveSession.requestInFlight = false;
      }
    }

    final latestPost = _currentPostById(postId);
    if (latestPost == null) {
      return;
    }

    if (latestPost.isLiked != syncSession.syncedLiked) {
      _scheduleLikeFlush(
        postId,
        syncSession,
        delay: const Duration(milliseconds: AppConfig.likeRetryDebounceMs),
      );
      return;
    }

    syncSession.dispose();
    _likeSyncSessions.remove(postId);
  }

  void _scheduleLikeFlush(
    String postId,
    _LikeSyncSession syncSession, {
    Duration delay = const Duration(milliseconds: AppConfig.likeDebounceMs),
  }) {
    syncSession.debounceTimer?.cancel();

    if (syncSession.requestInFlight) {
      return;
    }

    syncSession.debounceTimer = Timer(delay, () {
      unawaited(_flushLike(postId));
    });
  }

  List<FeedPost> _mergeServerPosts(List<FeedPost> serverPosts) {
    final currentById = <String, FeedPost>{
      for (final post in state.posts) post.id: post,
    };

    return serverPosts.map((serverPost) {
      final optimisticPost = currentById[serverPost.id];
      final hasPendingOptimism = _likeSyncSessions.containsKey(serverPost.id);
      return hasPendingOptimism && optimisticPost != null ? optimisticPost : serverPost;
    }).toList(growable: false);
  }

  FeedUiMessage _buildMessage(String text) {
    _messageId += 1;
    return FeedUiMessage(id: _messageId, text: text);
  }

  FeedPost? _currentPostById(String postId) {
    for (final post in state.posts) {
      if (post.id == postId) {
        return post;
      }
    }
    return null;
  }

  void _replacePost(FeedPost updatedPost) {
    state = state.copyWith(
      posts: state.posts.map((post) {
        if (post.id == updatedPost.id) {
          return updatedPost;
        }
        return post;
      }).toList(growable: false),
    );
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.contains('SocketException')) {
      return 'No network connection. Please try again when you are back online.';
    }
    if (message.contains('StateError')) {
      return 'Supabase is not configured yet. Add your URL and anon key with --dart-define.';
    }
    return 'Something went wrong while loading the feed.';
  }

  void _dispose() {
    for (final session in _likeSyncSessions.values) {
      session.dispose();
    }
    _likeSyncSessions.clear();
  }
}

class _LikeSyncSession {
  _LikeSyncSession({
    required this.syncedLiked,
    required this.syncedLikeCount,
  });

  bool syncedLiked;
  int syncedLikeCount;
  bool requestInFlight = false;
  Timer? debounceTimer;

  void dispose() {
    debounceTimer?.cancel();
  }
}
