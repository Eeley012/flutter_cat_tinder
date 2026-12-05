import 'package:flutter/foundation.dart';

import '../../data/app_failure.dart';
import '../../data/cat_api_client.dart';
import '../../data/models/breed.dart';

/// Состояние каталога пород: грузится один раз и переживает смену вкладок.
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

  Future<void> loadOnce() async {
    if (_isLoaded || _isLoading) return;
    await _load();
  }

  Future<void> retry() => _load();

  Future<void> _load() async {
    _isLoading = true;
    _failure = null;
    // Список не очищаем: если повтор упадёт, загруженное остаётся на экране.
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
