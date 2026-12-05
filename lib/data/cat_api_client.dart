import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_config.dart';
import 'app_failure.dart';
import 'models/breed.dart';
import 'models/cat.dart';
import 'models/parsing.dart';

/// Единственная точка доступа к API: наружу только модели и [AppFailure].
class CatApiClient {
  CatApiClient() : _http = http.Client();

  final http.Client _http;

  static const _timeout = Duration(seconds: 10);

  Future<Cat> randomCat() async {
    final decoded = await _getJson('/images/search?has_breeds=1&limit=1');
    if (decoded is! List || decoded.isEmpty) {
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
      // package:http сам заворачивает SocketException в ClientException.
      throw const AppFailure(FailureKind.noConnection);
    } on ArgumentError {
      // Неразборный CAT_API_BASE_URL.
      throw const AppFailure(FailureKind.noConnection);
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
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
      throw const AppFailure(FailureKind.badData);
    }
  }
}
