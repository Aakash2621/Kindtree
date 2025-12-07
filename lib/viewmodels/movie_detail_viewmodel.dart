import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

enum MovieDetailState { initial, loading, loaded, error }

class MovieDetailViewModel extends ChangeNotifier {
  final MovieRepository _repository = MovieRepository();
  
  MovieDetailState _state = MovieDetailState.initial;
  Movie? _movie;
  String _errorMessage = '';

  MovieDetailState get state => _state;
  Movie? get movie => _movie;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == MovieDetailState.loading;

  Future<void> loadMovieDetails(String imdbID) async {
    _state = MovieDetailState.loading;
    notifyListeners();

    try {
      _movie = await _repository.getMovieDetails(imdbID);
      _state = MovieDetailState.loaded;
      notifyListeners();
    } catch (e) {
      _state = MovieDetailState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}



