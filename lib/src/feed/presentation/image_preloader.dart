import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

/// Preloads thumbnail images ahead of the visible scroll position.
///
/// Call [preloadAround] from [ListView.builder]'s itemBuilder each time an
/// item is built. It fires [precacheImage] for the next [lookahead] items
/// beyond [currentIndex] that have not been preloaded yet.
///
/// A [_maxCacheSize] cap on the seen-URL set prevents unbounded memory growth
/// on very long feeds — once the cap is reached the oldest entries are evicted.
class ImagePreloader {
  ImagePreloader({this.lookahead = 3, int maxCacheSize = 60})
      : _maxCacheSize = maxCacheSize;

  final int lookahead;
  final int _maxCacheSize;

  // Ordered set: insertion order lets us evict the oldest entry cheaply.
  final _preloaded = <String>{};

  /// Call this inside [ListView.builder.itemBuilder] for every rendered item.
  ///
  /// [posts] is the full list, [currentIndex] is the index being built,
  /// [context] is the build context needed by [precacheImage].
  void preloadAround({
    required List<String> thumbUrls,
    required int currentIndex,
    required BuildContext context,
  }) {
    final end = (currentIndex + lookahead + 1).clamp(0, thumbUrls.length);
    for (var i = currentIndex + 1; i < end; i++) {
      final url = thumbUrls[i];
      if (_preloaded.contains(url)) continue;

      // Evict oldest entry when cap is reached.
      if (_preloaded.length >= _maxCacheSize) {
        _preloaded.remove(_preloaded.first);
      }
      _preloaded.add(url);

      // precacheImage resolves through CachedNetworkImageProvider so the
      // decoded bitmap lands in the same ImageCache that CachedNetworkImage
      // reads from — no duplicate network requests.
      precacheImage(CachedNetworkImageProvider(url), context);
    }
  }

  void dispose() => _preloaded.clear();
}
