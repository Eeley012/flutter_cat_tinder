// Приведение значений из JSON к ожидаемым типам.
//
// TheCatAPI обозначает отсутствующее поле то как null, то как пустую строку,
// а числовые диапазоны присылает строками вида "14-17" и "3.6-5.4". Разбор
// собран в одном месте, чтобы обе модели нормализовали значения одинаково
// и слово «null» никогда не доехало до экрана.

/// Непустая строка или `null`. Пробелы по краям срезаются.
String? asText(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Диапазон с типографским тире: `14-17` превращается в `14–17`.
///
/// Единицы измерения живут в подписи поля, а не в значении. Иначе их
/// пришлось бы согласовывать по числу: встречается и `14-17`, и просто `1`,
/// а «1 лет» на экране выглядит как недоделка.
String? asRange(Object? value) => asText(value)?.replaceAll('-', '–');

/// Список из строки через запятую: `temperament` приходит именно так.
List<String> asCommaList(Object? value) {
  final text = asText(value);
  if (text == null) return const [];
  return text
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
}

/// Вложенный объект или `null`: так приходят `weight`, `height` и `image`.
Map<String, dynamic>? asMap(Object? value) =>
    value is Map<String, dynamic> ? value : null;

/// Отношение ширины к высоте изображения.
///
/// API сообщает размеры и у кота, и у картинки породы, поэтому форму блока
/// под фото можно взять настоящую, а не угаданную: тогда кадр не приходится
/// обрезать совсем. `null`, если размеров нет или они бессмысленные.
double? asAspectRatio(Object? width, Object? height) {
  final w = asPositiveNumber(width);
  final h = asPositiveNumber(height);
  if (w == null || h == null) return null;
  return w / h;
}

double? asPositiveNumber(Object? value) {
  final number = switch (value) {
    final int v => v.toDouble(),
    final double v => v,
    final String v => double.tryParse(v.trim()),
    _ => null,
  };
  if (number == null || number <= 0 || !number.isFinite) return null;
  return number;
}
