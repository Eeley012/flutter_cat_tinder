enum FailureKind {
  noConnection,
  timeout,
  server,
  badData,
  missingApiKey,
  rejectedApiKey,
}

class AppFailure implements Exception {
  const AppFailure(this.kind);

  final FailureKind kind;

  String get title => switch (kind) {
    FailureKind.noConnection => 'Нет соединения',
    FailureKind.timeout => 'Сервер не ответил',
    FailureKind.server => 'Сервер недоступен',
    FailureKind.badData => 'Неожиданный ответ',
    FailureKind.missingApiKey => 'Ключ API не задан',
    FailureKind.rejectedApiKey => 'Ключ API отклонён',
  };

  String get message => switch (kind) {
    FailureKind.noConnection =>
      'Не удалось связаться с сервером. Проверьте интернет и попробуйте снова.',
    FailureKind.timeout =>
      'Ожидание заняло слишком много времени. Попробуйте ещё раз.',
    FailureKind.server => 'Сервис сейчас не отвечает. Попробуйте позже.',
    FailureKind.badData => 'Сервер вернул данные в неожидаемом виде.',
    FailureKind.missingApiKey =>
      'Приложение собрано без ключа TheCatAPI, поэтому данные о породах '
          'недоступны.',
    FailureKind.rejectedApiKey =>
      'Сервис не принял ключ. Проверьте значение CAT_API_KEY.',
  };
}
