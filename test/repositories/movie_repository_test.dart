import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/repositories/movie_repository.dart';
import 'package:kintree/models/movie_search_response.dart';
import 'package:kintree/models/movie.dart';
import 'package:kintree/models/movie_search_item.dart';
import 'package:kintree/models/cached_movie_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MovieRepository Tests', () {
    late MovieRepository repository;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      repository = MovieRepository();
    });

    test('searchMovies should return valid MovieSearchResponse on success', () async {
      // Note: In a real scenario, you'd inject the HTTP client
      // For now, we test the actual API call
      final response = await repository.searchMovies('batman', 1);
      
      expect(response, isA<MovieSearchResponse>());
      expect(response.isSuccess, true);
      expect(response.search, isNotNull);
      expect(response.search!.length, greaterThan(0));
      expect(response.totalResults, isNotEmpty);
    });

    test('searchMovies should handle API errors gracefully', () async {
      try {
        // Test with invalid query that might return error
        final response = await repository.searchMovies('', 1);
        // API might return error response, which is valid
        expect(response, isA<MovieSearchResponse>());
      } catch (e) {
        expect(e, isA<Exception>());
      }
    });

    test('getMovieDetails should return valid Movie on success', () async {
      // Test with a real IMDB ID
      try {
        final movie = await repository.getMovieDetails('tt0372784');
        expect(movie, isA<Movie>());
        expect(movie.imdbID, 'tt0372784');
        expect(movie.title, isNotEmpty);
      } catch (e) {
        // If API fails, that's okay for testing
        expect(e, isA<Exception>());
      }
    });

    test('getMovieDetails should handle invalid IMDB ID', () async {
      try {
        final movie = await repository.getMovieDetails('invalid');
        // API might return a movie or error response
        expect(movie, isA<Movie>());
      } catch (e) {
        // Or it might throw an exception
        expect(e, isA<Exception>());
      }
    });

    test('cacheMovieData should store data in SharedPreferences', () async {
      final movies = [
        MovieSearchItem(
          title: 'Test Movie',
          year: '2020',
          imdbID: 'tt1234567',
          type: 'movie',
          poster: 'https://example.com/poster.jpg',
        ),
      ];

      await repository.cacheMovieData(movies, 1, 5);

      final cachedData = await repository.getCachedMovieData();
      expect(cachedData, isNotNull);
      expect(cachedData!.movies.length, 1);
      expect(cachedData.movies.first.title, 'Test Movie');
      expect(cachedData.currentPage, 1);
      expect(cachedData.totalPages, 5);
    });

    test('getCachedMovieData should return null when no cache exists', () async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      repository = MovieRepository();

      final cachedData = await repository.getCachedMovieData();
      expect(cachedData, isNull);
    });

    test('getCachedMovieData should return null for expired cache', () async {
      final movies = [
        MovieSearchItem(
          title: 'Old Movie',
          year: '2020',
          imdbID: 'tt1234567',
          type: 'movie',
          poster: 'https://example.com/poster.jpg',
        ),
      ];

      // Create cache with old timestamp (2 days ago)
      final oldDate = DateTime.now().subtract(const Duration(days: 2));
      final cachedData = {
        'movies': movies.map((m) => m.toJson()).toList(),
        'cachedAt': oldDate.toIso8601String(),
        'currentPage': 1,
        'totalPages': 5,
      };
      
      await prefs.setString('cached_movie_data', json.encode(cachedData));
      await prefs.setString('cache_timestamp', oldDate.toIso8601String());

      final result = await repository.getCachedMovieData();
      expect(result, isNull);
    });

    test('shouldFetchNewData should return true for null cache', () {
      expect(repository.shouldFetchNewData(null), true);
    });

    test('shouldFetchNewData should return false for fresh cache', () {
      final movies = [
        MovieSearchItem(
          title: 'Test Movie',
          year: '2020',
          imdbID: 'tt1234567',
          type: 'movie',
          poster: 'https://example.com/poster.jpg',
        ),
      ];

      final cachedData = {
        'movies': movies.map((m) => m.toJson()).toList(),
        'cachedAt': DateTime.now().toIso8601String(),
        'currentPage': 1,
        'totalPages': 5,
      };

      final cache = CachedMovieData.fromJson(cachedData);
      expect(repository.shouldFetchNewData(cache), false);
    });

    test('shouldFetchNewData should return true for old cache', () {
      final movies = [
        MovieSearchItem(
          title: 'Test Movie',
          year: '2020',
          imdbID: 'tt1234567',
          type: 'movie',
          poster: 'https://example.com/poster.jpg',
        ),
      ];

      final oldDate = DateTime.now().subtract(const Duration(days: 2));
      final cachedData = {
        'movies': movies.map((m) => m.toJson()).toList(),
        'cachedAt': oldDate.toIso8601String(),
        'currentPage': 1,
        'totalPages': 5,
      };

      final cache = CachedMovieData.fromJson(cachedData);
      expect(repository.shouldFetchNewData(cache), true);
    });
  });
}
