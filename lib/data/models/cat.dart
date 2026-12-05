import 'breed.dart';
import 'parsing.dart';

class Cat {
  const Cat({
    required this.id,
    required this.imageUrl,
    this.imageAspectRatio,
    this.breed,
  });

  factory Cat.fromJson(Map<String, dynamic> json) {
    final id = asText(json['id']);
    final imageUrl = asText(json['url']);
    if (id == null || imageUrl == null) {
      throw const FormatException('В ответе нет id или url изображения');
    }

    // breeds может прийти пустым даже с has_breeds=1, а без ключа API не
    // присылает его вовсе: всё это значит «порода неизвестна».
    final Object? breeds = json['breeds'];
    final Object? first = breeds is List && breeds.isNotEmpty
        ? breeds.first
        : null;

    return Cat(
      id: id,
      imageUrl: imageUrl,
      imageAspectRatio: asAspectRatio(json['width'], json['height']),
      breed: _breedOrNull(first),
    );
  }

  final String id;
  final String imageUrl;
  final double? imageAspectRatio;
  final Breed? breed;

  bool get hasBreed => breed != null;
}

Breed? _breedOrNull(Object? value) {
  final json = asMap(value);
  if (json == null) return null;
  try {
    return Breed.fromJson(json);
  } on FormatException {
    // Порода без названия — всё равно что без породы; самого кота не теряем.
    return null;
  }
}
