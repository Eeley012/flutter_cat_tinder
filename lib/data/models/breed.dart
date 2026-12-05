import 'parsing.dart';

class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.origin,
    this.breedGroup,
    this.description,
    this.history,
    this.lifeSpanYears,
    this.weightKg,
    this.heightCm,
    this.imageUrl,
    this.imageAspectRatio,
    this.temperament = const [],
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    final name = asText(json['name']);
    if (name == null) {
      throw const FormatException('Порода без названия');
    }
    return Breed(
      id: asText(json['id']) ?? name,
      name: name,
      origin: asText(json['origin']),
      breedGroup: asText(json['breed_group']),
      description: asText(json['description']),
      history: asText(json['history']),
      lifeSpanYears: asRange(json['life_span']),
      weightKg: asRange(asMap(json['weight'])?['metric']),
      heightCm: asRange(asMap(json['height'])?['metric']),
      imageUrl: asText(asMap(json['image'])?['url']),
      imageAspectRatio: asAspectRatio(
        asMap(json['image'])?['width'],
        asMap(json['image'])?['height'],
      ),
      temperament: asCommaList(json['temperament']),
    );
  }

  final String id;
  final String name;
  final String? origin;
  final String? breedGroup;
  final String? description;
  final String? history;
  final String? lifeSpanYears;
  final String? weightKg;
  final String? heightCm;
  final String? imageUrl;
  final double? imageAspectRatio;
  final List<String> temperament;
}
