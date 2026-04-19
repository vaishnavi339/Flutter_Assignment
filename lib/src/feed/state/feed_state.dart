import '../models/feed_post.dart';

class FeedState {
  const FeedState({
    required this.posts,
    required this.isLoadingInitial,
    required this.isRefreshing,
    required this.isLoadingMore,
    required this.hasMore,
    required this.initialErrorMessage,
    required this.paginationErrorMessage,
    required this.uiMessage,
  });

  factory FeedState.initial() {
    return const FeedState(
      posts: <FeedPost>[],
      isLoadingInitial: false,
      isRefreshing: false,
      isLoadingMore: false,
      hasMore: true,
      initialErrorMessage: null,
      paginationErrorMessage: null,
      uiMessage: null,
    );
  }

  final List<FeedPost> posts;
  final bool isLoadingInitial;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final String? initialErrorMessage;
  final String? paginationErrorMessage;
  final FeedUiMessage? uiMessage;

  FeedState copyWith({
    List<FeedPost>? posts,
    bool? isLoadingInitial,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    String? initialErrorMessage,
    bool clearInitialErrorMessage = false,
    String? paginationErrorMessage,
    bool clearPaginationErrorMessage = false,
    FeedUiMessage? uiMessage,
    bool clearUiMessage = false,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      initialErrorMessage: clearInitialErrorMessage
          ? null
          : initialErrorMessage ?? this.initialErrorMessage,
      paginationErrorMessage: clearPaginationErrorMessage
          ? null
          : paginationErrorMessage ?? this.paginationErrorMessage,
      uiMessage: clearUiMessage ? null : uiMessage ?? this.uiMessage,
    );
  }
}

class FeedUiMessage {
  const FeedUiMessage({
    required this.id,
    required this.text,
  });

  final int id;
  final String text;
}
