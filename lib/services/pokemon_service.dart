import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/pokemon.dart';

class PokemonService {
  late String baseUrl;

  PokemonService() {
    baseUrl = dotenv.env['POKEMON_API_URL'] ?? 'https://pokeapi.co/api/v2';
  }

  Future<List<Pokemon>> getPokemonList({int offset = 0, int limit = 30}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pokemon?limit=$limit&offset=$offset'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['results'] as List<dynamic>;

        return results
            .map((p) => Pokemon.fromJson(p as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Pokemon>> searchPokemon(String query) async {
    if (query.isEmpty) {
      return [];
    }

    try {
      // Charger une large liste de pokémons et filtrer par nom côté client
      final response = await http.get(
        Uri.parse('$baseUrl/pokemon?limit=1000'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['results'] as List<dynamic>;

        // Filtrer par la requête
        final filtered = results
            .where((p) => (p['name'] as String)
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();

        return filtered
            .map((p) => Pokemon.fromJson(p as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de recherche: $e');
    }
  }

  Future<PokemonDetail> getPokemonDetail(String nameOrId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pokemon/${nameOrId.toLowerCase()}'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return PokemonDetail.fromJson(json as Map<String, dynamic>);
      } else {
        throw Exception('Pokémon non trouvé');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}
