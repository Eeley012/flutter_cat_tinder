import 'breed.dart';
import 'parsing.dart';

/// Кот для главного экрана: изображение и порода в одном объекте.
///
/// Это главное решение модели (Р2). Пока ссылка на картинку и порода лежат
/// вместе, показать фото одного кота с названием породы другого структурно
/// невозможно — для этого пришлось бы сначала разобрать объект на части.
class Cat {
  const Cat({
    required this.id,
    required this.imageUrl,
    this.imageAspectRatio,
    this.breed,
  });

  /// Бросает [FormatException], если в ответе нет `id` или `url`: без
  /// картинки показывать нечего, и это ошибка данных, а не пустой экран.
  factory Cat.fromJson(Map<String, dynamic> json) {
    final id = asText(json['id']);
    final imageUrl = asText(json['url']);
    if (id == null || imageUrl == null) {
      throw const FormatException('В ответе нет id или url изображения');
    }

    // Поле breeds может отсутствовать целиком — так отвечает API, если
    // запрос пришёл без ключа, — быть пустым массивом или содержать одну
    // породу. Все три случая законны и означают «порода неизвестна».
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

  /// Настоящие пропорции фото: нужны, чтобы показать его без обрезки.
  final double? imageAspectRatio;

  /// `null` означает, что порода не указана, — состояние О6.
  final Breed? breed;

  bool get hasBreed => breed != null;
}

Breed? _breedOrNull(Object? value) {
  final json = asMap(value);
  if (json == null) return null;
  try {
    return Breed.fromJson(json);
  } on FormatException {
    // Для кота порода без названия равнозначна её отсутствию: фото
    // показать можно, подпись — нет. Терять из-за этого самого кота
    // было бы хуже.
    return null;
  }
}
