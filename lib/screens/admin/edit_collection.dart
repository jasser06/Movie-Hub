// edit_collection.dart
// Screen to edit collection details and manage movies

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/collection_model.dart';
import '../../models/movie_model.dart';
import '../../providers/collections_provider.dart';
import '../../providers/movie_provider.dart';

class EditCollectionScreen extends StatefulWidget {
  final MovieCollection collection;

  const EditCollectionScreen({
    Key? key,
    required this.collection,
  }) : super(key: key);

  @override
  State<EditCollectionScreen> createState() => _EditCollectionScreenState();
}

class _EditCollectionScreenState extends State<EditCollectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late bool _isVisible;
  late List<int> _currentMovieIds;

  List<Movie> _collectionMovies = [];
  bool _isLoadingMovies = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.collection.name);
    _descriptionController =
        TextEditingController(text: widget.collection.description);
    _isVisible = widget.collection.isVisible;
    _currentMovieIds = List.from(widget.collection.movieIds);
    _loadCollectionMovies();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCollectionMovies() async {
    if (_currentMovieIds.isEmpty) {
      setState(() {
        _collectionMovies = [];
        _isLoadingMovies = false;
      });
      return;
    }

    setState(() => _isLoadingMovies = true);

    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final movies = <Movie>[];

    for (final movieId in _currentMovieIds) {
      try {
        final movie = await movieProvider.getMovieById(movieId);
        if (movie != null) movies.add(movie);
      } catch (e) {
        print('Error loading movie $movieId: $e');
      }
    }

    setState(() {
      _collectionMovies = movies;
      _isLoadingMovies = false;
    });
  }

  Future<void> _updateCollection() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<CollectionsProvider>(context, listen: false);
    final updatedCollection = widget.collection.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      isVisible: _isVisible,
      movieIds: _currentMovieIds, // Use the updated movie IDs list!
    );

    final success = await provider.updateCollection(updatedCollection);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collection updated successfully')),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update collection')),
      );
    }
  }

  Future<void> _addMovie() async {
    final movie = await showDialog<Movie>(
      context: context,
      builder: (context) => const MovieSearchDialog(),
    );

    if (movie != null) {
      if (_currentMovieIds.contains(movie.id)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text('"${movie.title}" is already in this collection')),
          );
        }
        return;
      }

      final provider = Provider.of<CollectionsProvider>(context, listen: false);
      final success =
          await provider.addMovieToCollection(widget.collection.id, movie.id);

      if (success) {
        setState(() => _currentMovieIds.add(movie.id));
        await _loadCollectionMovies();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Added "${movie.title}" to collection')),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add movie')),
        );
      }
    }
  }

  Future<void> _removeMovie(int movieId) async {
    final provider = Provider.of<CollectionsProvider>(context, listen: false);
    final success =
        await provider.removeMovieFromCollection(widget.collection.id, movieId);

    if (success) {
      setState(() => _currentMovieIds.remove(movieId));
      await _loadCollectionMovies();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movie removed from collection')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove movie')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Collection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _updateCollection,
            tooltip: 'Save collection details',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info message
            Card(
              color: Colors.blue.shade50,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Movies are saved automatically. Click save to update name, description, or visibility.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Collection Name', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a collection name'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                  labelText: 'Description', border: OutlineInputBorder()),
              maxLines: 3,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a description'
                  : null,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Visible to Users'),
              subtitle: const Text('Show this collection on the home screen'),
              value: _isVisible,
              onChanged: (value) => setState(() => _isVisible = value),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Movies (${_collectionMovies.length})',
                    style: Theme.of(context).textTheme.titleLarge),
                ElevatedButton.icon(
                    onPressed: _addMovie,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Movie')),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingMovies)
              const Center(child: CircularProgressIndicator())
            else if (_collectionMovies.isEmpty)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No movies in this collection yet')))
            else
              ..._collectionMovies.map((movie) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: movie.posterPath != null
                          ? Image.network(
                              'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                              width: 40,
                              fit: BoxFit.cover)
                          : const Icon(Icons.movie),
                      title: Text(movie.title),
                      subtitle: Text(movie.releaseDate),
                      trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeMovie(movie.id)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class MovieSearchDialog extends StatefulWidget {
  const MovieSearchDialog({Key? key}) : super(key: key);

  @override
  State<MovieSearchDialog> createState() => _MovieSearchDialogState();
}

class _MovieSearchDialogState extends State<MovieSearchDialog> {
  final _searchController = TextEditingController();
  List<Movie> _searchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchMovies(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearching = true);
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    await movieProvider.searchMovies(query);
    setState(() {
      _searchResults = movieProvider.searchResults;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: 600,
        height: 700,
        child: Column(
          children: [
            AppBar(
              title: const Text('Search Movies'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context))
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search for a movie...',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchResults = []);
                          })
                      : null,
                ),
                onChanged: _searchMovies,
              ),
            ),
            Expanded(
              child: _isSearching
                  ? const Center(child: CircularProgressIndicator())
                  : _searchResults.isEmpty
                      ? const Center(child: Text('Search for movies to add'))
                      : ListView.builder(
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final movie = _searchResults[index];
                            return ListTile(
                              leading: movie.posterPath != null
                                  ? Image.network(
                                      'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                                      width: 40,
                                      fit: BoxFit.cover)
                                  : const Icon(Icons.movie),
                              title: Text(movie.title),
                              subtitle: Text(
                                  '${movie.releaseDate} • ⭐ ${movie.voteAverage.toStringAsFixed(1)}'),
                              onTap: () => Navigator.pop(context, movie),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
