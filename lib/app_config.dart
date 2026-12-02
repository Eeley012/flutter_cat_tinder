/// Значения, которые передаются компилятору через `--dart-define`.
///
/// Все поля обязаны быть `const`: [String.fromEnvironment] читается во время
/// компиляции, и без `const` молча вернулось бы значение по умолчанию.
abstract final class AppConfig {
  /// Ключ TheCatAPI.
  ///
  /// Пустая строка означает, что ключ не передан при сборке. Это штатное
  /// состояние, а не повод падать: приложение обязано внятно о нём сказать.
  static const apiKey = String.fromEnvironment('CAT_API_KEY');

  /// Адрес API без завершающего слэша. Пути `/images/search` и `/breeds`
  /// дописываются к нему, поэтому адрес можно подменить при сборке и
  /// направить приложение на другой источник данных.
  static const baseUrl = String.fromEnvironment(
    'CAT_API_BASE_URL',
    defaultValue: 'https://api.thecatapi.com/v1',
  );

  static bool get hasApiKey => apiKey.isNotEmpty;
}
