import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/models/movie_search_response.dart';
import 'package:kintree/models/movie_search_item.dart';

void main() {
  group('MovieSearchResponse Model Tests', () {
    test('MovieSearchResponse fromJson should parse successful response', () {
      final json = {
        'Search': [
          {
            'Title': 'The Dark Knight',
            'Year': '2008',
            'imdbID': 'tt0468569',
            'Type': 'movie',
            'Poster': 'https://example.com/poster.jpg',
          },
          {
            'Title': 'Inception',
            'Year': '2010',
            'imdbID': 'tt1375666',
            'Type': 'movie',
            'Poster': 'https://example.com/inception.jpg',
          }
        ],
        'totalResults': '20',
        'Response': 'True',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.search?.length, 2);
      expect(response.totalResults, '20');
      expect(response.response, 'True');
      expect(response.isSuccess, true);
      expect(response.error, isNull);
      expect(response.search?.first.title, 'The Dark Knight');
    });

    test('MovieSearchResponse should handle error response', () {
      final json = {
        'Response': 'False',
        'Error': 'Movie not found!',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.isSuccess, false);
      expect(response.error, 'Movie not found!');
      expect(response.search, isNull);
      expect(response.totalResults, '0');
    });

    test('MovieSearchResponse should handle empty search results', () {
      final json = {
        'Search': [],
        'totalResults': '0',
        'Response': 'True',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.isSuccess, true);
      expect(response.search?.length, 0);
      expect(response.totalResults, '0');
    });

    test('MovieSearchResponse should handle null Search field', () {
      final json = {
        'totalResults': '0',
        'Response': 'False',
        'Error': 'Too many results.',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.search, isNull);
      expect(response.isSuccess, false);
      expect(response.error, 'Too many results.');
    });

    test('MovieSearchResponse toJson should serialize correctly', () {
      final response = MovieSearchResponse(
        search: [
          MovieSearchItem(
            title: 'The Matrix',
            year: '1999',
            imdbID: 'tt0133093',
            type: 'movie',
            poster: 'https://example.com/matrix.jpg',
          )
        ],
        totalResults: '15',
        response: 'True',
      );

      final json = response.toJson();

      expect(json['Response'], 'True');
      expect(json['totalResults'], '15');
      expect(json['Search'], isA<List>());
      expect(json['Search'].length, 1);
    });

    test('MovieSearchResponse isSuccess should return false for "False" response', () {
      final json = {
        'Response': 'False',
        'Error': 'Invalid API key',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.isSuccess, false);
    });

    test('MovieSearchResponse isSuccess should return true for "True" response', () {
      final json = {
        'Search': [],
        'totalResults': '0',
        'Response': 'True',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.isSuccess, true);
    });

    test('MovieSearchResponse should handle large result sets', () {
      final searchItems = List.generate(10, (index) => {
        'Title': 'Movie $index',
        'Year': '${2000 + index}',
        'imdbID': 'tt${1000000 + index}',
        'Type': 'movie',
        'Poster': 'https://example.com/poster$index.jpg',
      });

      final json = {
        'Search': searchItems,
        'totalResults': '100',
        'Response': 'True',
      };

      final response = MovieSearchResponse.fromJson(json);

      expect(response.search?.length, 10);
      expect(response.totalResults, '100');
      expect(response.isSuccess, true);
    });

    test('MovieSearchResponse round-trip conversion should work', () {
      final original = MovieSearchResponse(
        search: [
          MovieSearchItem(
            title: 'Pulp Fiction',
            year: '1994',
            imdbID: 'tt0110912',
            type: 'movie',
            poster: 'https://example.com/pulpfiction.jpg',
          )
        ],
        totalResults: '5',
        response: 'True',
      );

      final json = original.toJson();
      final recreated = MovieSearchResponse.fromJson(json);

      expect(recreated.isSuccess, original.isSuccess);
      expect(recreated.totalResults, original.totalResults);
      expect(recreated.response, original.response);
      expect(recreated.search?.length, original.search?.length);
    });
  });
}
