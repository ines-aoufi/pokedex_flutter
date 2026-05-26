class Pokemon {
  final String name;
  final String url;
  final String imageUrl;

  Pokemon({
    required this.name,
    required this.url,
    required this.imageUrl,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    // Extraire l'ID depuis l'URL
    String url = json['url'] ?? '';
    String id = url.split('/').where((e) => e.isNotEmpty).last;
    
    return Pokemon(
      name: json['name'] ?? '',
      url: url,
      imageUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
    );
  }
}

class PokemonDetail {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final double height;
  final double weight;
  final String description;
  final List<String> abilities;
  final int baseExperience;

  PokemonDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.height,
    required this.weight,
    required this.description,
    required this.abilities,
    required this.baseExperience,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    List<String> types = [];
    if (json['types'] != null) {
      for (var type in json['types']) {
        types.add(type['type']['name'] ?? '');
      }
    }

    List<String> abilities = [];
    if (json['abilities'] != null) {
      for (var ability in json['abilities']) {
        abilities.add(ability['ability']['name'] ?? '');
      }
    }

    return PokemonDetail(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imageUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${json['id']}.png',
      types: types,
      height: (json['height'] ?? 0).toDouble() / 10,
      weight: (json['weight'] ?? 0).toDouble() / 10,
      description: 'Type: ${types.isNotEmpty ? types.join(", ") : "Normal"}',
      abilities: abilities,
      baseExperience: json['base_experience'] ?? 0,
    );
  }
}
