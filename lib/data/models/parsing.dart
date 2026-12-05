// TheCatAPI обозначает пустое поле то null, то "", а диапазоны шлёт
// строками вида "14-17": нормализация собрана здесь для всех моделей.

String? asText(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? asRange(Object? value) => asText(value)?.replaceAll('-', '–');

List<String> asCommaList(Object? value) {
  final text = asText(value);
  if (text == null) return const [];
  return text
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
}

Map<String, dynamic>? asMap(Object? value) =>
    value is Map<String, dynamic> ? value : null;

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
