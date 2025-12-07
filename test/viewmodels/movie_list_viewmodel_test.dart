import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/viewmodels/movie_list_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MovieListViewModel Tests', () {
    late MovieListViewModel viewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      viewModel = MovieListViewModel();

      await Future.delayed(const Duration(milliseconds: 100));
    });

    test('Initial state should be initial before loading', () {
      final newViewModel = MovieListViewModel();
      expect(newViewModel.state, MovieListState.initial);
    });

    test('should have default search query as "movie"', () {
      expect(viewModel.searchQuery, 'movie');
    });

    test('movies list should be empty initially', () {
      final newViewModel = MovieListViewModel();
      expect(newViewModel.movies.isEmpty, true);
    });

    test('hasMore should be true initially', () {
      final newViewModel = MovieListViewModel();
      expect(newViewModel.hasMore, true);
    });

    test('isLoadingMore should be false initially', () {
      expect(viewModel.isLoadingMore, false);
    });

    test('searchMovies should update search query', () async {
      await viewModel.searchMovies('batman');
      expect(viewModel.searchQuery, 'batman');
    });

  });
}
