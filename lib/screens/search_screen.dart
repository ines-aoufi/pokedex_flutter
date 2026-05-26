import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class SearchScreen extends StatefulWidget {
  final List<String> favorites;
  final Function(String) onToggleFavorite;
  final Function(Pokemon) onSelectPokemon;

  const SearchScreen({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onSelectPokemon,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PokemonService _service = PokemonService();
  
  // État de la liste
  List<Pokemon> _results = [];          // Pokémons affichés actuellement
  List<Pokemon> _allPokemon = [];       // Tous les pokémons chargés (cache)
  
  // État du chargement
  bool _isLoading = false;              // Chargement initial ou recherche
  bool _isLoadingMore = false;          // Chargement des 30 prochains
  String _error = '';                   // Message d'erreur le cas échéant
  
  // Pagination
  int _currentOffset = 0;
  final int _pageSize = 30;

  @override
  void initState() {
    super.initState();
    _loadAllPokemon();
  }

  void _loadAllPokemon() {
    setState(() {
      _isLoading = true;
      _error = '';
      _currentOffset = 0;
    });

    // Charger la première page (30 pokémons)
    _service.getPokemonList(offset: 0, limit: _pageSize).then((allPokemon) {
      if (mounted) {
        setState(() {
          _allPokemon = allPokemon;
          _results = allPokemon;
          _isLoading = false;
          _currentOffset = _pageSize;
        });
      }
    }).catchError((e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Erreur lors du chargement des pokémons';
        });
      }
    });
  }

  void _loadMorePokemon() {
    setState(() => _isLoadingMore = true);

    // Charger les 30 pokémons suivants
    _service
        .getPokemonList(offset: _currentOffset, limit: _pageSize)
        .then((morePokemon) {
      if (mounted) {
        setState(() {
          _allPokemon.addAll(morePokemon);
          if (_searchController.text.isEmpty) {
            _results = _allPokemon;
          }
          _isLoadingMore = false;
          _currentOffset += _pageSize;
        });
      }
    }).catchError((e) {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    });
  }

  void _search(String query) {
    if (query.isEmpty) {
      setState(() {
        _results = _allPokemon;
        _error = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    // Chercher les pokémons correspondant à la requête
    _service.searchPokemon(query).then((results) {
      if (mounted) {
        setState(() {
          // Limiter à 30 résultats
          _results = results.take(30).toList();
          _isLoading = false;
          if (_results.isEmpty) {
            _error = 'Aucun Pokémon trouvé';
          }
        });
      }
    }).catchError((e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Erreur: $e';
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height - 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            const SizedBox(height: 16),
            const Text(
              'Rechercher un Pokémon',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Entrez le nom du Pokémon...',
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.amber, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const SizedBox(
                height: 60,
                width: 60,
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                ),
              ),
            if (_error.isNotEmpty && !_isLoading)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_results.isNotEmpty && !_isLoading)
              Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final pokemon = _results[index];
                      final isFavorite = widget.favorites.contains(pokemon.name);

                      return GestureDetector(
                        onTap: () => widget.onSelectPokemon(pokemon),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isFavorite ? Colors.red : Colors.amber,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.network(
                                    pokemon.imageUrl,
                                    height: 100,
                                    width: 100,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.image_not_supported,
                                        size: 80,
                                        color: Colors.amber,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: Text(
                                      pokemon.name.toUpperCase(),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.red,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () =>
                                      widget.onToggleFavorite(pokemon.name),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      isFavorite ? '⭐' : '☆',
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_searchController.text.isEmpty)
                    _isLoadingMore
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.red),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _loadMorePokemon,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              'Charger plus',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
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
}
