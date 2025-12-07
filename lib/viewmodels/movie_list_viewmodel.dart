import 'package:flutter/foundation.dart';
import '../models/movie_search_item.dart';
import '../repositories/movie_repository.dart';

enum MovieListState { initial, loading, loaded, error, loadingMore }

class MovieListViewModel extends ChangeNotifier {
  final MovieRepository _repository = MovieRepository();
  
  MovieListState _state = MovieListState.initial;
  List<MovieSearchItem> _movies = [];
  String _errorMessage = '';
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _searchQuery = 'movie'; 

  MovieListState get state => _state;
  List<MovieSearchItem> get movies => _movies;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _state == MovieListState.loadingMore;
  String get searchQuery => _searchQuery;

  MovieListViewModel() {
    loadMovies();
  }

  Future<void> loadMovies({bool useCache = true}) async {
    try {
      // Try to load from cache first if useCache is true
      if (useCache) {
        final cachedData = await _repository.getCachedMovieData();
        if (cachedData != null && !cachedData.isExpired) {
          _movies = cachedData.movies;
          _currentPage = cachedData.currentPage;
          _totalPages = cachedData.totalPages;
          _hasMore = _currentPage < _totalPages;
          _state = MovieListState.loaded;
          notifyListeners();
          
          // Still try to fetch fresh data in background if cache is old
          if (_repository.shouldFetchNewData(cachedData)) {
            _fetchMoviesFromApi();
          }
          return;
        } else if (cachedData != null && cachedData.isExpired) {
          // Use expired cache while fetching new data
          _movies = cachedData.movies;
          _currentPage = cachedData.currentPage;
          _totalPages = cachedData.totalPages;
          _hasMore = _currentPage < _totalPages;
          _state = MovieListState.loaded;
          notifyListeners();
        }
      }

      await _fetchMoviesFromApi();
    } catch (e) {
      // If API fails, try to use cached data
      final cachedData = await _repository.getCachedMovieData();
      if (cachedData != null) {
        _movies = cachedData.movies;
        _currentPage = cachedData.currentPage;
        _totalPages = cachedData.totalPages;
        _hasMore = _currentPage < _totalPages;
        _state = MovieListState.loaded;
        notifyListeners();
      } else {
        _state = MovieListState.error;
        _errorMessage = e.toString();
        notifyListeners();
      }
    }
  }

  Future<void> _fetchMoviesFromApi() async {
    _state = MovieListState.loading;
    notifyListeners();

    try {
      final response = await _repository.searchMovies(_searchQuery, 1);
      
      if (response.isSuccess && response.search != null) {
        _movies = response.search!;
        _currentPage = 1;
        final totalResults = int.tryParse(response.totalResults) ?? 0;
        _totalPages = (totalResults / 10).ceil();
        _hasMore = _currentPage < _totalPages;
        
        // Cache the data
        await _repository.cacheMovieData(_movies, _currentPage, _totalPages);
        
        _state = MovieListState.loaded;
        notifyListeners();
      } else {
        throw Exception(response.error ?? 'Failed to load movies');
      }
    } catch (e) {
      _state = MovieListState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMoreMovies() async {
    if (!_hasMore || _state == MovieListState.loadingMore) return;

    try {
      _state = MovieListState.loadingMore;
      notifyListeners();

      final nextPage = _currentPage + 1;
      final response = await _repository.searchMovies(_searchQuery, nextPage);

      if (response.isSuccess && response.search != null) {
        _movies.addAll(response.search!);
        _currentPage = nextPage;
        final totalResults = int.tryParse(response.totalResults) ?? 0;
        _totalPages = (totalResults / 10).ceil();
        _hasMore = _currentPage < _totalPages;
        
        // Update cache with new data
        await _repository.cacheMovieData(_movies, _currentPage, _totalPages);
        
        _state = MovieListState.loaded;
        notifyListeners();
      } else {
        _hasMore = false;
        _state = MovieListState.loaded;
        notifyListeners();
      }
    } catch (e) {
      _state = MovieListState.loaded;
      notifyListeners();
    }
  }

  void refresh() {
    loadMovies(useCache: false);
  }

  Future<void> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      query = 'movie'; // Default to 'movie' if empty
    }
    
    _searchQuery = query.trim();
    _movies = [];
    _currentPage = 1;
    _totalPages = 1;
    _hasMore = true;
    
    await _fetchMoviesFromApi();
  }
}

