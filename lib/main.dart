import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'models/pokemon.dart';
import 'screens/search_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/favorites_screen.dart';

void main() async {
  await dotenv.load();
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokédex App',
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.red,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> favorites = [];          // État partagé: liste des favoris
  int _selectedIndex = 0;               // Index de l'onglet actif
  Pokemon? _selectedPokemon;            // Pokémon actuellement affiché en détail
  bool _showDetail = false;             // Afficher l'écran de détail

  void _toggleFavorite(String pokemonName) {
    setState(() {
      // Basculer l'état du favori: ajouter ou retirer
      if (favorites.contains(pokemonName)) {
        favorites.remove(pokemonName);
      } else {
        favorites.add(pokemonName);
      }
    });
  }

  void _selectPokemon(Pokemon pokemon) {
    setState(() {
      _selectedPokemon = pokemon;
      _showDetail = true;
    });
  }

  void _backFromDetail() {
    setState(() {
      _showDetail = false;
      _selectedPokemon = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showDetail && _selectedPokemon != null) {
      return DetailScreen(
        pokemon: _selectedPokemon!,
        isFavorite: favorites.contains(_selectedPokemon!.name),
        onToggleFavorite: (name) {
          _toggleFavorite(name);
        },
        onBack: _backFromDetail,
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          'Pokédex',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.red,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SearchScreen(
            favorites: favorites,
            onToggleFavorite: _toggleFavorite,
            onSelectPokemon: _selectPokemon,
          ),
          FavoritesScreen(
            favorites: favorites,
            onToggleFavorite: _toggleFavorite,
            onSelectPokemon: _selectPokemon,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Recherche',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Favoris',
          ),
        ],
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.amber.shade50,
      ),
    );
  }
}
