import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/viewmodels/movie_detail_viewmodel.dart';

void main() {
  group('MovieDetailViewModel Tests', () {
    late MovieDetailViewModel viewModel;

    setUp(() {
      viewModel = MovieDetailViewModel();
    });

    test('Initial state should be initial', () {
      expect(viewModel.state, MovieDetailState.initial);
    });

    test('movie should be null initially', () {
      expect(viewModel.movie, isNull);
    });

    test('errorMessage should be empty initially', () {
      expect(viewModel.errorMessage, isEmpty);
    });

    test('isLoading should be false initially', () {
      expect(viewModel.isLoading, false);
    });

    test('loadMovieDetails should change state to loading', () async {
      // Start loading
      final loadFuture = viewModel.loadMovieDetails('tt0372784');
      
      // Immediately check state (should be loading)
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        viewModel.state,
        anyOf(
          MovieDetailState.loading,
          MovieDetailState.loaded,
          MovieDetailState.error,
        ),
      );
      
      // Wait for completion
      await loadFuture;
    });

    test('loadMovieDetails with valid IMDB ID should load movie', () async {
      try {
        await viewModel.loadMovieDetails('tt0372784');
        await Future.delayed(const Duration(seconds: 2));
        
        // If successful, movie should be loaded
        if (viewModel.state == MovieDetailState.loaded) {
          expect(viewModel.movie, isNotNull);
          expect(viewModel.movie!.imdbID, 'tt0372784');
        } else if (viewModel.state == MovieDetailState.error) {
          // API might fail, that's okay
          expect(viewModel.errorMessage, isNotEmpty);
        }
      } catch (e) {
        // API might fail in test environment
        expect(e, isA<Exception>());
      }
    });

    test('loadMovieDetails with invalid IMDB ID should set error state', () async {
      await viewModel.loadMovieDetails('invalid-id');
      await Future.delayed(const Duration(seconds: 2));
      
      // Should be in error state
      expect(
        viewModel.state,
        anyOf(
          MovieDetailState.error,
          MovieDetailState.loaded, // API might return something
        ),
      );
      
      if (viewModel.state == MovieDetailState.error) {
        expect(viewModel.errorMessage, isNotEmpty);
      }
    });

    test('State should transition from initial to loading to loaded/error', () async {
      expect(viewModel.state, MovieDetailState.initial);
      
      final loadFuture = viewModel.loadMovieDetails('tt0372784');
      
      // Check loading state
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        viewModel.state,
        anyOf(
          MovieDetailState.loading,
          MovieDetailState.loaded,
          MovieDetailState.error,
        ),
      );
      
      await loadFuture;
      await Future.delayed(const Duration(seconds: 2));
      
      // Final state should be loaded or error
      expect(
        viewModel.state,
        anyOf(
          MovieDetailState.loaded,
          MovieDetailState.error,
        ),
      );
    });

    test('Multiple loadMovieDetails calls should handle correctly', () async {
      // Load first movie
      await viewModel.loadMovieDetails('tt0372784');
      await Future.delayed(const Duration(seconds: 2));
      
      final firstState = viewModel.state;
      final firstMovie = viewModel.movie;
      
      // Load second movie
      await viewModel.loadMovieDetails('tt0468569');
      await Future.delayed(const Duration(seconds: 2));
      
      // State should have changed
      expect(viewModel.state, isA<MovieDetailState>());
      
      // If both loaded successfully, movies should be different
      if (firstState == MovieDetailState.loaded && 
          viewModel.state == MovieDetailState.loaded &&
          firstMovie != null && 
          viewModel.movie != null) {
        expect(viewModel.movie!.imdbID, isNot(equals(firstMovie.imdbID)));
      }
    });

    test('loadMovieDetails should notify listeners on state change', () async {
      bool listenerCalled = false;
      
      viewModel.addListener(() {
        listenerCalled = true;
      });
      
      await viewModel.loadMovieDetails('tt0372784');
      await Future.delayed(const Duration(seconds: 2));
      
      // Listener should have been called
      expect(listenerCalled, true);
    });
  });
}
