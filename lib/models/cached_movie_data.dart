import 'movie_search_item.dart';

class CachedMovieData {
  final List<MovieSearchItem> movies;
  final DateTime cachedAt;
  final int currentPage;
  final int totalPages;

  CachedMovieData({
    required this.movies,
    required this.cachedAt,
    required this.currentPage,
    required this.totalPages,
  });

  factory CachedMovieData.fromJson(Map<String, dynamic> json) {
    return CachedMovieData(
      movies: (json['movies'] as List)
          .map((x) => MovieSearchItem.fromJson(x))
          .toList(),
      cachedAt: DateTime.parse(json['cachedAt']),
      currentPage: json['currentPage'],
      totalPages: json['totalPages'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movies': movies.map((x) => x.toJson()).toList(),
      'cachedAt': cachedAt.toIso8601String(),
      'currentPage': currentPage,
      'totalPages': totalPages,
    };
  }

  bool get isExpired {
    final now = DateTime.now();
    final difference = now.difference(cachedAt);
    return difference.inDays >= 1;
  }
}
