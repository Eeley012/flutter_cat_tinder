import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app_config.dart';
import '../../data/app_failure.dart';
import '../../data/cat_api_client.dart';
import '../../data/models/cat.dart';

/// Текущий кот, префетч следующего и счётчик лайков; живёт выше навигации.
class SwipeController extends ChangeNotifier {
  SwipeController(this._client);

  final CatApiClient _client;

  Cat? _current;
  Cat? _next;
  int _likes = 0;
  AppFailure? _failure;
  bool _isLoading = false;
  bool _isActing = false;
  bool _isPrefetching = false;
  bool _disposed = false;

  Cat? get cat => _current;

  int get likes => _likes;

  AppFailure? get failure => _failure;

  bool get isLoading => _isLoading;

  bool get isActing => _isActing;

  bool get isApiKeyMissing => !AppConfig.hasApiKey;

  Future<void> load() async {
    await _loadCurrent();
    if (_current != null) {
      unawaited(_prefetchNext());
    }
  }

  Future<void> like() => _act(countLike: true);

  Future<void> skip() => _act(countLike: false);

  Future<void> _act({required bool countLike}) async {
    if (_isActing || _current == null) return;
    _isActing = true;

    // Лайк засчитывается до загрузки следующего кота и её сбоем не отменяется.
    if (countLike) _likes++;
    _notify();

    try {
      await _advance();
    } finally {
      _isActing = false;
      _notify();
    }
  }

  Future<void> _advance() async {
    final ready = _next;
    if (ready != null) {
      _next = null;
      _current = ready;
      _failure = null;
      _notify();
      unawaited(_prefetchNext());
      return;
    }
    await _loadCurrent();
    if (_current != null) {
      unawaited(_prefetchNext());
    }
  }

  Future<void> _loadCurrent() async {
    _isLoading = true;
    _failure = null;
    _current = null;
    _notify();

    try {
      _current = await _client.randomCat();
    } on AppFailure catch (failure) {
      _failure = failure;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> _prefetchNext() async {
    if (_isPrefetching || _next != null || _disposed) return;
    _isPrefetching = true;
    try {
      _next = await _client.randomCat();
    } on AppFailure {
      // Сбой префетча не показываем: следующий кот загрузится по действию.
      _next = null;
    } finally {
      _isPrefetching = false;
    }
  }

  /// Запрос может завершиться уже после dispose — тогда уведомлять нельзя.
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
