import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/models/movie_search_item.dart';

void main() {
  group('MovieSearchItem Model Tests', () {
    test('MovieSearchItem fromJson should parse correctly with all fields', () {
      final json = {
        'Title': 'The Dark Knight',
        'Year': '2008',
        'imdbID': 'tt0468569',
        'Type': 'movie',
        'Poster': 'https://example.com/poster.jpg',
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.title, 'The Dark Knight');
      expect(item.year, '2008');
      expect(item.imdbID, 'tt0468569');
      expect(item.type, 'movie');
      expect(item.poster, 'https://example.com/poster.jpg');
    });

    test('MovieSearchItem fromJson should handle empty strings', () {
      final json = {
        'Title': '',
        'Year': '',
        'imdbID': '',
        'Type': '',
        'Poster': '',
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.title, '');
      expect(item.year, '');
      expect(item.imdbID, '');
      expect(item.type, '');
      expect(item.poster, '');
    });

    test('MovieSearchItem fromJson should handle null values as empty strings', () {
      final json = {
        'Title': null,
        'Year': null,
        'imdbID': null,
        'Type': null,
        'Poster': null,
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.title, '');
      expect(item.year, '');
      expect(item.imdbID, '');
      expect(item.type, '');
      expect(item.poster, '');
    });

    test('MovieSearchItem toJson should serialize correctly', () {
      final item = MovieSearchItem(
        title: 'Inception',
        year: '2010',
        imdbID: 'tt1375666',
        type: 'movie',
        poster: 'https://example.com/inception.jpg',
      );

      final json = item.toJson();

      expect(json['Title'], 'Inception');
      expect(json['Year'], '2010');
      expect(json['imdbID'], 'tt1375666');
      expect(json['Type'], 'movie');
      expect(json['Poster'], 'https://example.com/inception.jpg');
    });

    test('MovieSearchItem should handle series type', () {
      final json = {
        'Title': 'Breaking Bad',
        'Year': '2008-2013',
        'imdbID': 'tt0903747',
        'Type': 'series',
        'Poster': 'https://example.com/breakingbad.jpg',
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.type, 'series');
      expect(item.year, '2008-2013');
    });

    test('MovieSearchItem should handle episode type', () {
      final json = {
        'Title': 'The Pilot',
        'Year': '2008',
        'imdbID': 'tt0959621',
        'Type': 'episode',
        'Poster': 'https://example.com/episode.jpg',
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.type, 'episode');
    });

    test('MovieSearchItem should handle N/A poster', () {
      final json = {
        'Title': 'Test Movie',
        'Year': '2020',
        'imdbID': 'tt1234567',
        'Type': 'movie',
        'Poster': 'N/A',
      };

      final item = MovieSearchItem.fromJson(json);

      expect(item.poster, 'N/A');
    });

    test('MovieSearchItem round-trip conversion should work', () {
      final original = MovieSearchItem(
        title: 'Interstellar',
        year: '2014',
        imdbID: 'tt0816692',
        type: 'movie',
        poster: 'https://example.com/interstellar.jpg',
      );

      final json = original.toJson();
      final recreated = MovieSearchItem.fromJson(json);

      expect(recreated.title, original.title);
      expect(recreated.year, original.year);
      expect(recreated.imdbID, original.imdbID);
      expect(recreated.type, original.type);
      expect(recreated.poster, original.poster);
    });
  });
}
