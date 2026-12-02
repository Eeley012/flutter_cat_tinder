import 'package:flutter/foundation.dart';

import '../../data/app_failure.dart';
import '../../data/cat_api_client.dart';
import '../../data/models/breed.dart';

/// Состояние каталога пород.
///
/// Как и `SwipeController`, живёт выше вкладок (Р1): каталог загружается один
/// раз, и переключение вкладок туда-обратно его не перезагружает — С6.
class BreedsController extends ChangeNotifier {
  BreedsController(this._client);

  final CatApiClient _client;

  List<Breed> _breeds = const [];
  AppFailure? _failure;
  bool _isLoading = false;
  bool _isLoaded = false;
  bool _disposed = false;

  List<Breed> get breeds => _breeds;

  AppFailure? get failure => _failure;

  bool get isLoading => _isLoading;

  /// Загружает каталог, если он ещё не загружен.
  ///
  /// Вызывается каждый раз при открытии вкладки, но работу делает только
  /// в первый раз. Так требование С6 выполняется без того, чтобы экран
  /// помнил, открывали его уже или нет.
  Future<void> loadOnce() async {
    if (_isLoaded || _isLoading) return;
    await _load();
  }

  /// Повтор после ошибки. В отличие от [loadOnce] идёт всегда.
  Future<void> retry() => _load();

  Future<void> _load() async {
    _isLoading = true;
    _failure = null;
    // Прежний список намеренно НЕ стирается. Если повторная загрузка упадёт,
    // человек должен видеть то, что уже было загружено, — О2 и С6.
    _notify();

    try {
      _breeds = await _client.breeds();
      _isLoaded = true;
    } on AppFailure catch (failure) {
      _failure = failure;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Аналог проверки `mounted` для контроллера — см. `SwipeController`.
  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
