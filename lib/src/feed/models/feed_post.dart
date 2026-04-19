class FeedPost {
  const FeedPost({
    required this.id,
    required this.createdAt,
    required this.mediaThumbUrl,
    required this.mediaMobileUrl,
    required this.mediaRawUrl,
    required this.likeCount,
    required this.isLiked,
  });

  factory FeedPost.fromMap(
    Map<String, dynamic> map, {
    required bool isLiked,
  }) {
    return FeedPost(
      id: map['id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      mediaThumbUrl: map['media_thumb_url'] as String,
      mediaMobileUrl: map['media_mobile_url'] as String,
      mediaRawUrl: map['media_raw_url'] as String,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
      isLiked: isLiked,
    );
  }

  final String id;
  final DateTime createdAt;
  final String mediaThumbUrl;
  final String mediaMobileUrl;
  final String mediaRawUrl;
  final int likeCount;
  final bool isLiked;

  FeedPost copyWith({
    DateTime? createdAt,
    int? likeCount,
    bool? isLiked,
    String? mediaMobileUrl,
    String? mediaRawUrl,
    String? mediaThumbUrl,
  }) {
    return FeedPost(
      id: id,
      createdAt: createdAt ?? this.createdAt,
      mediaThumbUrl: mediaThumbUrl ?? this.mediaThumbUrl,
      mediaMobileUrl: mediaMobileUrl ?? this.mediaMobileUrl,
      mediaRawUrl: mediaRawUrl ?? this.mediaRawUrl,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
