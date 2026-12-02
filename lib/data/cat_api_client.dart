import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_config.dart';
import 'app_failure.dart';
import 'models/breed.dart';
import 'models/cat.dart';
import 'models/parsing.dart';

/// Единственное место в приложении, которое знает про HTTP и JSON.
///
/// Наружу отдаёт только модели и [AppFailure]: ни код ответа, ни исключения
/// транспорта за эту границу не выходят. Поменять источник данных — значит
/// поменять этот файл и больше ничего.
class CatApiClient {
  CatApiClient() : _http = http.Client();

  final http.Client _http;

  /// Ожидание ограничено: без таймаута «медленный ответ» выглядит как
  /// зависшая загрузка без конца (состояние О3). 10 секунд заметно больше
  /// обычного времени ответа и ещё терпимы для пользователя.
  static const _timeout = Duration(seconds: 10);

  /// Случайный кот.
  ///
  /// `has_breeds=1` просит API выбрать кота, у которого порода известна, но
  /// гарантии не даёт: поле `breeds` может прийти пустым или отсутствовать.
  /// Это не ошибка, а состояние О6 — [Cat.breed] тогда `null`.
  Future<Cat> randomCat() async {
    final decoded = await _getJson('/images/search?has_breeds=1&limit=1');
    if (decoded is! List || decoded.isEmpty) {
      // Пустой массив — синтаксически корректный ответ, но показывать
      // нечего, поэтому это ошибка данных, а не пустой экран (О5).
      throw const AppFailure(FailureKind.badData);
    }
    final json = asMap(decoded.first);
    if (json == null) {
      throw const AppFailure(FailureKind.badData);
    }
    try {
      return Cat.fromJson(json);
    } on FormatException {
      throw const AppFailure(FailureKind.badData);
    }
  }

  /// Полный каталог пород, отсортированный по названию.
  ///
  /// Сортировка здесь, а не в интерфейсе: порядок не должен зависеть от того,
  /// какой экран первым получил список.
  Future<List<Breed>> breeds() async {
    final decoded = await _getJson('/breeds');
    if (decoded is! List) {
      throw const AppFailure(FailureKind.badData);
    }

    final breeds = <Breed>[];
    for (final item in decoded) {
      final json = asMap(item);
      if (json == null) continue;
      try {
        breeds.add(Breed.fromJson(json));
      } on FormatException {
        // Одна порода без названия не повод терять весь каталог.
        continue;
      }
    }
    breeds.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return breeds;
  }

  /// Заголовок с ключом отправляется только если ключ задан.
  ///
  /// Так адрес из `CAT_API_BASE_URL` можно направить на источник, которому
  /// ключ не нужен, и приложение не откажется работать заранее.
  Map<String, String> get _headers =>
      AppConfig.hasApiKey ? {'x-api-key': AppConfig.apiKey} : const {};

  Future<Object?> _getJson(String path) async {
    final http.Response response;
    try {
      response = await _http
          .get(Uri.parse('${AppConfig.baseUrl}$path'), headers: _headers)
          .timeout(_timeout);
    } on TimeoutException {
      throw const AppFailure(FailureKind.timeout);
    } on http.ClientException {
      // Одного обработчика хватает на обе платформы: на web `dart:io`
      // недоступен и сбои сети приходят сюда, а на Android package:http
      // сам заворачивает SocketException в ClientException.
      throw const AppFailure(FailureKind.noConnection);
    } on ArgumentError {
      // Неразборный CAT_API_BASE_URL. Для пользователя это та же
      // недоступность данных, и кнопка «Повторить» тут уместна.
      throw const AppFailure(FailureKind.noConnection);
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      // Различаем «ключа нет» и «ключ не принят». Спутать их — значит
      // отправить человека искать опечатку в ключе, которого он не задавал.
      throw AppFailure(
        AppConfig.hasApiKey
            ? FailureKind.rejectedApiKey
            : FailureKind.missingApiKey,
      );
    }
    if (response.statusCode != 200) {
      throw const AppFailure(FailureKind.server);
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      // Пустое тело и HTML вместо JSON попадают сюда же.
      throw const AppFailure(FailureKind.badData);
    }
  }
}
