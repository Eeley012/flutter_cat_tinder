import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app_config.dart';
import '../../data/app_failure.dart';
import '../../data/cat_api_client.dart';
import '../../data/models/cat.dart';

/// Состояние главного экрана: текущий кот и счётчик лайков.
///
/// Живёт выше навигации и выше вкладок (решение Р1). Поэтому переход в детали
/// кота, переключение на каталог пород и возврат Back не трогают ни кота, ни
/// счётчик — им просто некуда деться. Побочное следствие: контроллер не
/// пересоздаётся при навигации, так что запрос, начатый на одном экране,
/// не оказывается «подвешенным» на размонтированном виджете.
class SwipeController extends ChangeNotifier {
  SwipeController(this._client);

  final CatApiClient _client;

  Cat? _current;

  /// Следующий кот, загруженный заранее (решение Р7). Благодаря нему переход
  /// после свайпа мгновенный, а под текущей карточкой есть что показать.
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

  /// Пока действие выполняется, интерфейс не принимает новых: это и есть
  /// защита из С4 — одно действие даёт один переход и не больше одного лайка.
  bool get isActing => _isActing;

  /// Ключ не задан при сборке. В этом случае API отдаёт котов вообще без
  /// породы, поэтому экран должен говорить про ключ, а не про породу (Р13).
  bool get isApiKeyMissing => !AppConfig.hasApiKey;

  /// Первая загрузка и повтор после ошибки — один и тот же путь.
  Future<void> load() async {
    await _loadCurrent();
    if (_current != null) {
      unawaited(_prefetchNext());
    }
  }

  /// Лайк: счётчик плюс один и переход к следующему коту.
  Future<void> like() => _act(countLike: true);

  /// Пропуск: переход к следующему коту, счётчик не меняется.
  Future<void> skip() => _act(countLike: false);

  /// Единственный путь для кнопки и для жеста (С2, С3).
  ///
  /// Если бы их было два, они разошлись бы при первой же правке: одно
  /// действие перестало бы соответствовать одному переходу.
  Future<void> _act({required bool countLike}) async {
    // Повторные нажатия и свайпы во время действия игнорируются молча.
    if (_isActing || _current == null) return;
    _isActing = true;

    // Счётчик растёт сразу: лайк относится к коту, которого человек видел,
    // и остаётся в силе, даже если следующего загрузить не удастся.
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
    // Префетч не успел или не удался — грузим обычным путём, с загрузкой
    // на экране.
    await _loadCurrent();
    if (_current != null) {
      unawaited(_prefetchNext());
    }
  }

  Future<void> _loadCurrent() async {
    _isLoading = true;
    _failure = null;
    // Предыдущего кота уже «пролистали», поэтому карточка пустеет. Счётчик
    // при этом не трогается — требование О2.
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
      // Префетч — оптимизация, а не обязательство. Его провал не должен
      // показывать ошибку: следующий кот будет запрошен заново в момент
      // действия, и тогда сбой увидят по делу.
      _next = null;
    } finally {
      _isPrefetching = false;
    }
  }

  /// Аналог проверки `mounted` для контроллера.
  ///
  /// Запрос может завершиться после того, как контроллер уничтожен, —
  /// например при закрытии приложения. Уведомлять слушателей после dispose
  /// нельзя, и это ровно то, чего требует состояние О9.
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
