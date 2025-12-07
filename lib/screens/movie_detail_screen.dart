import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/movie_detail_viewmodel.dart';
import '../theme/app_colors.dart';

class MovieDetailScreen extends StatelessWidget {
  final String imdbID;

  const MovieDetailScreen({super.key, required this.imdbID});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieDetailViewModel()..loadMovieDetails(imdbID),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text(
            'Movie Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: kintreePurple,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Consumer<MovieDetailViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.state == MovieDetailState.loading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: kintreePurple,
                ),
              );
            }

            if (viewModel.state == MovieDetailState.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Error: ${viewModel.errorMessage}',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => viewModel.loadMovieDetails(imdbID),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kintreePurple,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final movie = viewModel.movie;
            if (movie == null) {
              return const Center(
                child: Text('No movie data available'),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPoster(movie.poster),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildInfoChip(Icons.calendar_today, movie.year),
                            if (movie.runtime != 'N/A' && movie.runtime.isNotEmpty)
                              _buildInfoChip(Icons.access_time, movie.runtime),
                            if (movie.imdbRating != 'N/A' && movie.imdbRating.isNotEmpty)
                              _buildInfoChip(
                                Icons.star,
                                movie.imdbRating,
                                color: Colors.amber,
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (movie.plot != 'N/A' && movie.plot.isNotEmpty) ...[
                          const Text(
                            'Plot',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kintreePurple,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Text(
                              movie.plot,
                              style: const TextStyle(fontSize: 15, height: 1.5),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        _buildDetailSection('Genre', movie.genre),
                        _buildDetailSection('Director', movie.director),
                        _buildDetailSection('Writer', movie.writer),   
                        _buildDetailSection('Actors', movie.actors),
                        _buildDetailSection('Language', movie.language),
                        _buildDetailSection('Country', movie.country),
                        if (movie.awards != 'N/A' && movie.awards.isNotEmpty)
                          _buildDetailSection('Awards', movie.awards),
                        if (movie.ratings != null && movie.ratings!.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const Text(
                            'Ratings',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kintreePurple,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...movie.ratings!.map((rating) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        rating.source,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      rating.value,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPoster(String posterUrl) {
    if (posterUrl == 'N/A' || posterUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 400,
        color: Colors.grey[300],
        child: const Icon(
          Icons.movie,
          size: 100,
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      posterUrl,
      width: double.infinity,
      height: 400,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: double.infinity,
          height: 400,
          color: Colors.grey[300],
          child: const Icon(
            Icons.broken_image,
            size: 100,
            color: Colors.grey,
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: double.infinity,
          height: 400,
          color: Colors.grey[300],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
                              color: kintreePurple,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(IconData icon, String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color ?? kintreePurple),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color ?? Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String label, String value) {
    if (value == 'N/A' || value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              value,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
