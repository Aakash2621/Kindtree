import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import '../models/movie_search_response.dart';
import '../models/movie_search_item.dart';
import '../models/cached_movie_data.dart';
import '../utils/network_utils.dart';

class MovieRepository {
  static const String _baseUrl = 'https://www.omdbapi.com/';
  static const String _apiKey = 'b1b6b7fe';
  static const String _cacheKey = 'cached_movie_data';
  static const String _cacheTimestampKey = 'cache_timestamp';

  Future<MovieSearchResponse> searchMovies(String query, int page) async {
    try {
      // Check internet connection first
      final hasInternet = await NetworkUtils.hasInternetConnection();
      if (!hasInternet) {
        throw Exception('No internet connection. Please check your network settings.');
      }

      final uri = Uri.parse(
        '$_baseUrl?apikey=$_apiKey&s=${Uri.encodeComponent(query)}&page=$page',
      );
      
      // Add timeout to prevent hanging requests
      final response = await http.get(uri).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return MovieSearchResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load movies: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network settings.');
    } on HttpException catch (e) {
      throw Exception('HTTP error: ${e.message}');
    } on FormatException {
      throw Exception('Invalid response format from server.');
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Request timeout. Please try again.');
      }
      throw Exception('Error fetching movies: ${e.toString()}');
    }
  }

  Future<Movie> getMovieDetails(String imdbID) async {
    try {
      // Check internet connection first
      final hasInternet = await NetworkUtils.hasInternetConnection();
      if (!hasInternet) {
        throw Exception('No internet connection. Please check your network settings.');
      }

      final uri = Uri.parse('$_baseUrl?apikey=$_apiKey&i=$imdbID');
      
      // Add timeout to prevent hanging requests
      final response = await http.get(uri).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        return Movie.fromJson(jsonData);
      } else {
        throw Exception('Failed to load movie details: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network settings.');
    } on HttpException catch (e) {
      throw Exception('HTTP error: ${e.message}');
    } on FormatException {
      throw Exception('Invalid response format from server.');
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Request timeout. Please try again.');
      }
      throw Exception('Error fetching movie details: ${e.toString()}');
    }
  }

  Future<void> cacheMovieData(
    List<MovieSearchItem> movies,
    int currentPage,
    int totalPages,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = CachedMovieData(
        movies: movies,
        cachedAt: DateTime.now(),
        currentPage: currentPage,
        totalPages: totalPages,
      );
      final jsonString = json.encode(cachedData.toJson());
      await prefs.setString(_cacheKey, jsonString);
      await prefs.setString(_cacheTimestampKey, DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error caching data: $e');
    }
  }

  Future<CachedMovieData?> getCachedMovieData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_cacheKey);
      final timestampString = prefs.getString(_cacheTimestampKey);

      if (jsonString != null && timestampString != null) {
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        final cachedData = CachedMovieData.fromJson(jsonData);
        
        // kept cache data valid for 1 day, if not 
        final cachedAt = DateTime.parse(timestampString);
        final now = DateTime.now();
        final difference = now.difference(cachedAt);
        
        if (difference.inDays < 1) {
          return cachedData;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  bool shouldFetchNewData(CachedMovieData? cachedData) {
    if (cachedData == null) return true;
    final now = DateTime.now();
    final difference = now.difference(cachedData.cachedAt);
    return difference.inDays >= 1;
  }
}

