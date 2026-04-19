import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_config.dart';
import '../../core/app_logger.dart';
import '../models/feed_post.dart';

const _tag = 'Repository';

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);

  final supabaseClient = AppConfig.isSupabaseConfigured
      ? Supabase.instance.client
      : null;

  return PostRepository(
    userId: AppConfig.userId,
    supabase: supabaseClient,
    httpClient: client,
  );
});

class PostRepository {
  PostRepository({
    required this.userId,
    required this.supabase,
    required this.httpClient,
  });

  final String userId;
  final SupabaseClient? supabase;
  final http.Client httpClient;

  Future<List<FeedPost>> fetchPosts({
    required int offset,
    required int limit,
  }) async {
    AppLogger.i(_tag, 'fetchPosts → offset=$offset limit=$limit');
    final sw = Stopwatch()..start();

    try {
      final client = _requireClient();
      final response = await client
          .from('posts')
          .select('id, created_at, media_thumb_url, media_mobile_url, media_raw_url, like_count')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final rows = (response as List<dynamic>).cast<Map<String, dynamic>>();

      final postIds = rows.map((r) => r['id'] as String).toList(growable: false);

      final likedPostIds = <String>{};
      if (postIds.isNotEmpty) {
        AppLogger.d(_tag, 'fetchLikes → checking ${postIds.length} post(s) for user=$userId');
        final likesResponse = await client
            .from('user_likes')
            .select('post_id')
            .eq('user_id', userId)
            .inFilter('post_id', postIds);

        likedPostIds.addAll(
          (likesResponse as List<dynamic>)
              .cast<Map<String, dynamic>>()
              .map((r) => r['post_id'] as String),
        );
        AppLogger.d(_tag, 'fetchLikes ← liked=${likedPostIds.length}/${postIds.length}');
      }

      final posts = rows
          .map((r) => FeedPost.fromMap(r, isLiked: likedPostIds.contains(r['id'] as String)))
          .toList(growable: false);

      sw.stop();
      AppLogger.i(_tag, 'fetchPosts ← ${posts.length} post(s) in ${sw.elapsedMilliseconds}ms');
      return posts;
    } catch (error, stack) {
      sw.stop();
      AppLogger.e(_tag, 'fetchPosts ✗ offset=$offset after ${sw.elapsedMilliseconds}ms', error, stack);
      rethrow;
    }
  }

  Future<void> toggleLike(String postId) async {
    AppLogger.i(_tag, 'toggleLike → postId=${postId.substring(0, 8)} user=$userId');
    final sw = Stopwatch()..start();

    try {
      final client = _requireClient();
      await client.rpc(
        'toggle_like',
        params: <String, dynamic>{
          'p_post_id': postId,
          'p_user_id': userId,
        },
      );
      sw.stop();
      AppLogger.i(_tag, 'toggleLike ← ok in ${sw.elapsedMilliseconds}ms');
    } catch (error, stack) {
      sw.stop();
      AppLogger.e(_tag, 'toggleLike ✗ postId=${postId.substring(0, 8)} after ${sw.elapsedMilliseconds}ms', error, stack);
      rethrow;
    }
  }

  Future<String> downloadHighResolution({
    required String postId,
    required String imageUrl,
  }) async {
    AppLogger.i(_tag, 'downloadHighRes → postId=${postId.substring(0, 8)}');
    final sw = Stopwatch()..start();

    try {
      final response = await httpClient.get(Uri.parse(imageUrl));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'High-res download failed with status ${response.statusCode}.',
        );
      }

      final tempDirectory = await getTemporaryDirectory();
      final extension = _resolveExtension(
        imageUrl: imageUrl,
        contentType: response.headers['content-type'],
      );

      final file = File('${tempDirectory.path}/$postId$extension');
      await file.writeAsBytes(response.bodyBytes, flush: true);

      sw.stop();
      AppLogger.i(
        _tag,
        'downloadHighRes ← ${(response.bodyBytes.length / 1024).toStringAsFixed(1)}KB '
        'saved to ${file.path} in ${sw.elapsedMilliseconds}ms',
      );
      return file.path;
    } catch (error, stack) {
      sw.stop();
      AppLogger.e(_tag, 'downloadHighRes ✗ after ${sw.elapsedMilliseconds}ms', error, stack);
      rethrow;
    }
  }

  SupabaseClient _requireClient() {
    final client = supabase;
    if (client == null) {
      throw StateError(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_ANON_KEY with --dart-define.',
      );
    }
    return client;
  }

  String _resolveExtension({required String imageUrl, String? contentType}) {
    final uriPath = Uri.parse(imageUrl).path.toLowerCase();
    if (uriPath.endsWith('.png')) return '.png';
    if (uriPath.endsWith('.webp')) return '.webp';
    if (uriPath.endsWith('.jpeg') || uriPath.endsWith('.jpg')) return '.jpg';
    if (contentType?.contains('png') ?? false) return '.png';
    if (contentType?.contains('webp') ?? false) return '.webp';
    return '.jpg';
  }
}
