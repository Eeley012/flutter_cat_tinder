import 'parsing.dart';

/// Порода из `/breeds` или из поля `breeds` ответа `/images/search`.
///
/// Обязательны только [id] и [name]. Остальное необязательно по факту:
/// в каталоге из 107 пород `origin`, `breed_group` и `history` заполнены
/// у 100, а картинка есть лишь у 66. Незаполненное поле скрывается на
/// экране целиком.
///
/// Полей-уровней вида `energy_level` в ответе нет, поэтому характеристики
/// строятся на том, что API действительно отдаёт.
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

  /// Бросает [FormatException], если у породы нет названия: такую строку
  /// в каталоге показывать нечем, и пропустить её честнее, чем вывести
  /// пустую плитку.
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
      // Из двух систем единиц берём метрическую: интерфейс русский.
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

  /// Группа вроде `Short-haired` или `Semi-longhair`.
  final String? breedGroup;

  final String? description;
  final String? history;

  /// Диапазон лет, например `14–17`. Без единиц: они в подписи поля.
  final String? lifeSpanYears;

  /// Диапазон килограммов, например `3.6–5.4`.
  final String? weightKg;

  /// Диапазон сантиметров, например `25–30`.
  final String? heightCm;

  /// Изображение для плитки каталога. `null` у 41 породы из 107.
  final String? imageUrl;

  /// Настоящие пропорции [imageUrl]: нужны, чтобы показать фото без обрезки.
  /// В каталоге встречается от 0.63 до 1.93.
  final double? imageAspectRatio;

  final List<String> temperament;
}
