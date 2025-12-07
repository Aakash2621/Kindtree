import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/models/movie.dart';

void main() {
  group('Movie Model Tests', () {
    test('Movie fromJson should parse correctly with all fields', () {
      final json = {
        'Title': 'The Dark Knight',
        'Year': '2008',
        'Rated': 'PG-13',
        'Released': '18 Jul 2008',
        'Runtime': '152 min',
        'Genre': 'Action, Crime, Drama',
        'Director': 'Christopher Nolan',
        'Writer': 'Jonathan Nolan, Christopher Nolan',
        'Actors': 'Christian Bale, Heath Ledger, Aaron Eckhart',
        'Plot': 'When the menace known as the Joker wreaks havoc...',
        'Language': 'English, Mandarin',
        'Country': 'United States, United Kingdom',
        'Awards': 'Won 2 Oscars. 159 wins & 163 nominations total',
        'Poster': 'https://example.com/poster.jpg',
        'Ratings': [
          {'Source': 'Internet Movie Database', 'Value': '9.0/10'},
          {'Source': 'Rotten Tomatoes', 'Value': '94%'},
          {'Source': 'Metacritic', 'Value': '84/100'}
        ],
        'Metascore': '84',
        'imdbRating': '9.0',
        'imdbVotes': '2,500,000',
        'imdbID': 'tt0468569',
        'Type': 'movie',
        'DVD': '09 Dec 2008',
        'BoxOffice': r'$534,858,444',
        'Production': 'N/A',
        'Website': 'N/A',
        'Response': 'True',
      };

      final movie = Movie.fromJson(json);

      expect(movie.title, 'The Dark Knight');
      expect(movie.year, '2008');
      expect(movie.rated, 'PG-13');
      expect(movie.released, '18 Jul 2008');
      expect(movie.runtime, '152 min');
      expect(movie.genre, 'Action, Crime, Drama');
      expect(movie.director, 'Christopher Nolan');
      expect(movie.imdbRating, '9.0');
      expect(movie.imdbID, 'tt0468569');
      expect(movie.ratings?.length, 3);
      expect(movie.ratings?.first.source, 'Internet Movie Database');
      expect(movie.ratings?.first.value, '9.0/10');
    });

    test('Movie fromJson should handle N/A values', () {
      final json = {
        'Title': 'Test Movie',
        'Year': '2020',
        'Rated': 'N/A',
        'Released': 'N/A',
        'Runtime': 'N/A',
        'Genre': 'N/A',
        'Director': 'N/A',
        'Writer': 'N/A',
        'Actors': 'N/A',
        'Plot': 'N/A',
        'Language': 'N/A',
        'Country': 'N/A',
        'Awards': 'N/A',
        'Poster': 'N/A',
        'Ratings': [],
        'Metascore': 'N/A',
        'imdbRating': 'N/A',
        'imdbVotes': 'N/A',
        'imdbID': 'tt1234567',
        'Type': 'movie',
        'DVD': 'N/A',
        'BoxOffice': 'N/A',
        'Production': 'N/A',
        'Website': 'N/A',
        'Response': 'True',
      };

      final movie = Movie.fromJson(json);

      expect(movie.rated, 'N/A');
      expect(movie.released, 'N/A');
      expect(movie.runtime, 'N/A');
      expect(movie.poster, 'N/A');
    });

    test('Movie fromJson should handle null Ratings', () {
      final json = {
        'Title': 'Test Movie',
        'Year': '2020',
        'Rated': 'PG-13',
        'Released': '2020-01-01',
        'Runtime': '120 min',
        'Genre': 'Action',
        'Director': 'Test Director',
        'Writer': 'Test Writer',
        'Actors': 'Test Actor',
        'Plot': 'Test Plot',
        'Language': 'English',
        'Country': 'USA',
        'Awards': 'None',
        'Poster': 'https://example.com/poster.jpg',
        'Ratings': null,
        'Metascore': '50',
        'imdbRating': '7.5',
        'imdbVotes': '1000',
        'imdbID': 'tt1234567',
        'Type': 'movie',
        'DVD': 'N/A',
        'BoxOffice': 'N/A',
        'Production': 'N/A',
        'Website': 'N/A',
        'Response': 'True',
      };

      final movie = Movie.fromJson(json);

      expect(movie.ratings, isNull);
    });

    test('Movie fromJson should handle empty Ratings array', () {
      final json = {
        'Title': 'Test Movie',
        'Year': '2020',
        'Rated': 'PG-13',
        'Released': '2020-01-01',
        'Runtime': '120 min',
        'Genre': 'Action',
        'Director': 'Test Director',
        'Writer': 'Test Writer',
        'Actors': 'Test Actor',
        'Plot': 'Test Plot',
        'Language': 'English',
        'Country': 'USA',
        'Awards': 'None',
        'Poster': 'https://example.com/poster.jpg',
        'Ratings': [],
        'Metascore': '50',
        'imdbRating': '7.5',
        'imdbVotes': '1000',
        'imdbID': 'tt1234567',
        'Type': 'movie',
        'DVD': 'N/A',
        'BoxOffice': 'N/A',
        'Production': 'N/A',
        'Website': 'N/A',
        'Response': 'True',
      };

      final movie = Movie.fromJson(json);

      expect(movie.ratings, isEmpty);
    });

    test('Movie toJson should serialize correctly', () {
      final movie = Movie(
        title: 'Inception',
        year: '2010',
        rated: 'PG-13',
        released: '16 Jul 2010',
        runtime: '148 min',
        genre: 'Action, Adventure, Sci-Fi',
        director: 'Christopher Nolan',
        writer: 'Christopher Nolan',
        actors: 'Leonardo DiCaprio, Marion Cotillard, Tom Hardy',
        plot: 'A thief who steals corporate secrets...',
        language: 'English, Japanese, French',
        country: 'United States, United Kingdom',
        awards: 'Won 4 Oscars. 143 wins & 198 nominations total',
        poster: 'https://example.com/inception.jpg',
        metascore: '74',
        imdbRating: '8.8',
        imdbVotes: '2,200,000',
        imdbID: 'tt1375666',
        type: 'movie',
        dvd: '07 Dec 2010',
        boxOffice: r'$292,576,195',
        production: 'N/A',
        website: 'N/A',
        response: 'True',
        ratings: [
          Rating(source: 'Internet Movie Database', value: '8.8/10'),
          Rating(source: 'Rotten Tomatoes', value: '87%'),
        ],
      );

      final json = movie.toJson();

      expect(json['Title'], 'Inception');
      expect(json['Year'], '2010');
      expect(json['imdbID'], 'tt1375666');
      expect(json['imdbRating'], '8.8');
      expect(json['Ratings'], isA<List>());
      expect(json['Ratings'].length, 2);
    });

    test('Movie should handle multiple ratings', () {
      final json = {
        'Title': 'Test Movie',
        'Year': '2020',
        'Rated': 'PG-13',
        'Released': '2020-01-01',
        'Runtime': '120 min',
        'Genre': 'Action',
        'Director': 'Test Director',
        'Writer': 'Test Writer',
        'Actors': 'Test Actor',
        'Plot': 'Test Plot',
        'Language': 'English',
        'Country': 'USA',
        'Awards': 'None',
        'Poster': 'https://example.com/poster.jpg',
        'Ratings': [
          {'Source': 'Internet Movie Database', 'Value': '8.5/10'},
          {'Source': 'Rotten Tomatoes', 'Value': '90%'},
          {'Source': 'Metacritic', 'Value': '85/100'},
        ],
        'Metascore': '85',
        'imdbRating': '8.5',
        'imdbVotes': '5000',
        'imdbID': 'tt1234567',
        'Type': 'movie',
        'DVD': 'N/A',
        'BoxOffice': 'N/A',
        'Production': 'N/A',
        'Website': 'N/A',
        'Response': 'True',
      };

      final movie = Movie.fromJson(json);

      expect(movie.ratings?.length, 3);
      expect(movie.ratings?.last.source, 'Metacritic');
      expect(movie.ratings?.last.value, '85/100');
    });

    test('Movie round-trip conversion should work', () {
      final original = Movie(
        title: 'Interstellar',
        year: '2014',
        rated: 'PG-13',
        released: '07 Nov 2014',
        runtime: '169 min',
        genre: 'Adventure, Drama, Sci-Fi',
        director: 'Christopher Nolan',
        writer: 'Jonathan Nolan, Christopher Nolan',
        actors: 'Matthew McConaughey, Anne Hathaway, Jessica Chastain',
        plot: 'A team of explorers travel through a wormhole...',
        language: 'English',
        country: 'United States, United Kingdom',
        awards: 'Won 1 Oscar. 44 wins & 148 nominations total',
        poster: 'https://example.com/interstellar.jpg',
        metascore: '74',
        imdbRating: '8.6',
        imdbVotes: '1,700,000',
        imdbID: 'tt0816692',
        type: 'movie',
        dvd: '31 Mar 2015',
        boxOffice: r'$188,020,017',
        production: 'N/A',
        website: 'N/A',
        response: 'True',
        ratings: [
          Rating(source: 'Internet Movie Database', value: '8.6/10'),
        ],
      );

      final json = original.toJson();
      final recreated = Movie.fromJson(json);

      expect(recreated.title, original.title);
      expect(recreated.year, original.year);
      expect(recreated.imdbID, original.imdbID);
      expect(recreated.imdbRating, original.imdbRating);
      expect(recreated.ratings?.length, original.ratings?.length);
    });
  });
}
