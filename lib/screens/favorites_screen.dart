import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class FavoritesScreen extends StatefulWidget {
  final List<String> favorites;
  final Function(String) onToggleFavorite;
  final Function(Pokemon) onSelectPokemon;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onSelectPokemon,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final PokemonService _service = PokemonService();
  Map<String, PokemonDetail> _details = {};
  bool _isLoading = false;
  List<String> _previousFavorites = [];

  @override
  void initState() {
    super.initState();
    _previousFavorites = List.from(widget.favorites);
    _loadFavorites();
  }

  void _loadFavorites() {
    if (widget.favorites.isEmpty) {
      setState(() {
        _details = {};
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    // Charger les détails de tous les favoris en parallèle
    final futures = widget.favorites.map((name) =>
        _service.getPokemonDetail(name).then((detail) => {name: detail}));

    Future.wait(futures).then((results) {
      if (mounted) {
        setState(() {
          _details = {};
          for (var result in results) {
            _details.addAll(result);
          }
          _isLoading = false;
        });
      }
    }).catchError((e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  void didUpdateWidget(FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recharger uniquement si la liste de favoris a changé
    if (oldWidget.favorites.length != widget.favorites.length ||
        !_listEquals(oldWidget.favorites, widget.favorites)) {
      _previousFavorites = List.from(widget.favorites);
      _loadFavorites();
    }
  }

  /// Compare deux listes de strings pour vérifier leur égalité
  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        elevation: 0,
        title: const Text(
          '⭐ Mes Favoris',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: widget.favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '☆',
                    style: TextStyle(fontSize: 80, color: Colors.amber),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucun favori pour le moment',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ajoutez des Pokémon à vos favoris!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: widget.favorites.length,
                  itemBuilder: (context, index) {
                    final name = widget.favorites[index];
                    final detail = _details[name];

                    if (detail == null) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.red,
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.red),
                          ),
                        ),
                      );
                    }

                    return GestureDetector(
                      onTap: () {
                        final pokemon = Pokemon(
                          name: detail.name,
                          url: '',
                          imageUrl: detail.imageUrl,
                        );
                        widget.onSelectPokemon(pokemon);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.red,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha: 0.3),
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
                                  detail.imageUrl,
                                  height: 100,
                                  width: 100,
                                  errorBuilder:
                                      (context, error, stackTrace) {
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
                                    detail.name.toUpperCase(),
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
                                onTap: () {
                                  widget.onToggleFavorite(name);
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Text(
                                    '⭐',
                                    style: TextStyle(fontSize: 16),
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
    );
  }
}
