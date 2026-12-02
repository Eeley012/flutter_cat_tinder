# Кототиндер

Мобильное приложение: случайные коты, лайки и пропуски, каталог пород. Источник данных — [TheCatAPI](https://thecatapi.com).

## Запуск

Нужен бесплатный ключ TheCatAPI. Скопируйте пример конфигурации и впишите свой ключ:

```sh
cp config.example.json config.json
```

`config.json` в `.gitignore` и в репозиторий не попадает.

```sh
flutter pub get
flutter run --dart-define-from-file=config.json
```

Сборка release APK:

```sh
flutter build apk --release --dart-define-from-file=config.json
```

Без ключа приложение запускается и сообщает об этом: `/images/search` без ключа не возвращает породу, а `/breeds` отвечает 403.

Версия Flutter: 3.47.5 (stable).

## Документы

- [docs/spec.md](docs/spec.md) — границы, сценарии и критерии приёмки, состояния ошибок, принятые решения
- [docs/design.md](docs/design.md) — токены, матрица состояний, макет
- [docs/quality-gates.md](docs/quality-gates.md) — проверки и журнал их прогонов
- [docs/tasks.md](docs/tasks.md) — чеклист реализации со ссылками на код
