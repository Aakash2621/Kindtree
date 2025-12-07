import 'movie_search_item.dart';

class MovieSearchResponse {
  final List<MovieSearchItem>? search;
  final String totalResults;
  final String response;
  final String? error;

  MovieSearchResponse({
    this.search,
    required this.totalResults,
    required this.response,
    this.error,
  });

  factory MovieSearchResponse.fromJson(Map<String, dynamic> json) {
    return MovieSearchResponse(
      search: json['Search'] != null
          ? (json['Search'] as List)
                .map((x) => MovieSearchItem.fromJson(x))
                .toList()
          : null,
      totalResults: json['totalResults'] ?? '0',
      response: json['Response'] ?? 'False',
      error: json['Error'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Search': search?.map((x) => x.toJson()).toList(),
      'totalResults': totalResults,
      'Response': response,
      'Error': error,
    };
  }

  bool get isSuccess => response.toLowerCase() == 'true';
}
