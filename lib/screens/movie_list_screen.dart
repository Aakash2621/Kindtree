import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/movie_list_viewmodel.dart';
import '../models/movie_search_item.dart';
import '../theme/app_colors.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  // ATTACHING SCROLL FOR PAGINATION TO AVOID LARGE AMOUNT OF DATA IN ONE API CALL  
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // THIS IS FOR PAGINATION
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final viewModel = context.read<MovieListViewModel>();
      if (viewModel.hasMore && !viewModel.isLoadingMore) {
        viewModel.loadMoreMovies();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Consumer<MovieListViewModel>(
              builder: (context, viewModel, child) {
                return _buildSearchBar(context, viewModel);
              },
            ),
            _buildTabs(),
            Expanded(
              child: Consumer<MovieListViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.state == MovieListState.initial ||
                      viewModel.state == MovieListState.loading) {
                    return const Center(
                      child: CircularProgressIndicator(color: kintreePurple),
                    );
                  }

                  if (viewModel.state == MovieListState.error) {
                    final isNetworkError = viewModel.errorMessage.toLowerCase().contains('internet') ||
                        viewModel.errorMessage.toLowerCase().contains('network') ||
                        viewModel.errorMessage.toLowerCase().contains('connection');
                    
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isNetworkError ? Icons.wifi_off : Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              children: [
                                Text(
                                  isNetworkError ? 'No Internet Connection' : 'Error',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isNetworkError
                                      ? 'Please check your internet connection and try again.'
                                      : viewModel.errorMessage,
                                  style: const TextStyle(fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => viewModel.loadMovies(),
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

                  if (viewModel.movies.isEmpty) {
                    return const Center(
                      child: Text(
                        'No movies found',
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => viewModel.refresh(),
                    color: kintreePurple,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount:
                          viewModel.movies.length +
                          (viewModel.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == viewModel.movies.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(
                                color: kintreePurple,
                              ),
                            ),
                          );
                        }
                        return _MoviePostCard(movie: viewModel.movies[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
      child: Container(
        color: kintreePurple,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Logo and app name
            Row(
              children: [
                Image.asset(
                  'assets/kintree_logo.jpeg',
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Text(
                  'kintree',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, MovieListViewModel viewModel) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search movies...',
          prefixIcon: const Icon(Icons.search, color: kintreePurple),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _clearSearch(context, viewModel);
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kintreePurple, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        
        onChanged: (value) {
          setState(() {}); 
        },
        // INSTEAD OF CALLING SEARCH API ON CHANGE, WE CALL IT ON SUBMIT
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) {
            viewModel.searchMovies(value.trim());
          }
        },
      ),
    );
  }

  void _clearSearch(BuildContext context, MovieListViewModel viewModel) {
    _searchController.clear();
    viewModel.searchMovies('movie'); // Reset to default
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: kintreePurple, width: 3),
                ),
              ),
              child: const Text(
                'Feed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kintreePurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: const Text(
                'Recipe',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: _buildNavItem(Icons.home, 'Foreroom', isSelected: true),
              ),
              Expanded(
                child: _buildNavItem(Icons.account_tree, 'Family Tree'),
              ),
              Expanded(
                child: _buildCenterButton(),
              ),
              Expanded(
                child: _buildNavItem(Icons.science, 'DNA'),
              ),
              Expanded(
                child: _buildNavItem(Icons.person, 'Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterButton() {
    return Center(
      child: InkWell(
        onTap: () {
          // Handle add action, not implemented here
        },
        customBorder: const CircleBorder(),
        child: Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            color: kintreePurple,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false}) {
    return InkWell(
      onTap: () {
        // Handle navigation, In this example, not implemented those
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? kintreePurple : Colors.grey, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? kintreePurple : Colors.grey,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

}

class _MoviePostCard extends StatelessWidget {
  final MovieSearchItem movie;

  const _MoviePostCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieDetailScreen(imdbID: movie.imdbID),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile section
              Row(
                children: [
                  _buildProfilePicture(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 12,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${movie.year} • ${movie.type.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: kintreePurple,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.circle,
                                size: 4,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Movie poster/image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildPoster(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildEngagementButton(
                    Icons.favorite_border,
                    '2',
                    Colors.red,
                  ),
                  const SizedBox(width: 16),
                  _buildEngagementButton(
                    Icons.chat_bubble_outline,
                    '0',
                    Colors.grey,
                  ),
                  const SizedBox(width: 16),
                  _buildEngagementButton(Icons.share, '', Colors.grey),
                  const Spacer(),
                  //  avatars
                  SizedBox(
                    width: 40,
                    height: 24,
                    child: Stack(
                      children: [
                        Positioned(left: 0, child: _buildSmallAvatar()),
                        Positioned(left: 16, child: _buildSmallAvatar()),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePicture() {
    if (movie.poster != 'N/A' && movie.poster.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          movie.poster,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildDefaultAvatar();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildDefaultAvatar();
          },
        ),
      );
    }
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kintreePurpleLight, kintreePurpleDark],
        ),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.movie, color: Colors.white, size: 24),
    );
  }

  Widget _buildPoster() {
    if (movie.poster == 'N/A' || movie.poster.isEmpty) {
      return Container(
        width: double.infinity,
        height: 200,
        color: Colors.grey[200],
        child: const Icon(Icons.movie, size: 60, color: Colors.grey),
      );
    }

    return Image.network(
      movie.poster,
      width: double.infinity,
      height: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: double.infinity,
          height: 200,
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: double.infinity,
          height: 200,
          color: Colors.grey[200],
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

  Widget _buildEngagementButton(IconData icon, String count, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        if (count.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(count, style: TextStyle(color: color, fontSize: 14)),
        ],
      ],
    );
  }

  Widget _buildSmallAvatar() {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Icon(Icons.person, size: 16, color: Colors.grey),
    );
  }
}
