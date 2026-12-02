# Чеклист реализации

Рабочий список. Галочки и ссылки на файлы проставляются вместе с кодом, одним изменением, — чтобы по нему можно было пройтись при ревью и при написании README.
Ссылки ведут на файл, а не на строку: номера строк протухают через два коммита.

Обозначения: `[ ]` не начато · `[~]` в работе · `[x]` готово и проверено · ⚠️ находка ревью, см. [quality-gates.md](quality-gates.md)

---

## 0. Каркас

- [x] `flutter create . --platforms=android,web --org com.eeley012 --project-name flutter_cat_tinder --empty` (Р9, Р11)
- [x] Вычистить остатки шаблона: `--empty` не создал ни демо-счётчика, ни `test/`; заменён шаблонный README, убраны TODO-подсказки из [build.gradle.kts](../android/app/build.gradle.kts)
- [x] `applicationId` → `com.eeley012.cattinder`, `android:label` → «Кототиндер» → [AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml)
- [x] `analysis_options.yaml`: `flutter_lints`, `strict-casts`, `strict-raw-types` + 7 правил → [analysis_options.yaml](../analysis_options.yaml)
- [x] Зависимости: `http`, `provider`; dev — `flutter_lints`, `flutter_launcher_icons`; `flutter_test` и `cached_network_image` убраны как неиспользуемые → [pubspec.yaml](../pubspec.yaml)
- [x] Шрифт Inter ассетом + лицензия OFL (Р12) → `assets/fonts/`
- [x] G1 и G2 пройдены

## 1. Тема

- [x] Токены цветов, отступов, радиусов одним файлом; `AppPalette.of(context)` для цветов, которым нет роли в `ColorScheme` → [tokens.dart](../lib/theme/tokens.dart)
- [x] `ThemeData` светлая и тёмная: `ColorScheme.fromSeed` + перекрытие поверхностных ролей, 11 ролей `TextTheme`, темы `NavigationBar`, `SnackBar`, `FilledButton` → [app_theme.dart](../lib/theme/app_theme.dart)
- [x] Вес вариативного Inter задаётся осью `wght` через `fontVariations` и дублируется в `fontWeight` → [app_theme.dart](../lib/theme/app_theme.dart)
- [x] `main.dart`: `CatTinderApp`, `themeMode` системный (С8) → [main.dart](../lib/main.dart)
- [~] Проверить обе темы глазами — временный `_ThemeCheck` в `main.dart`, удаляется в разделе 4

## 2. Слой данных

### 2.1 Конфигурация
- [x] `AppConfig` на `const String.fromEnvironment` — именно `const`, иначе молча вернётся значение по умолчанию → [app_config.dart](../lib/app_config.dart)
- [x] `baseUrl` с `defaultValue`, `apiKey` без: пустой ключ — это состояние О7, а не повод падать

### 2.2 Модели
- [x] `asText`, `asRange`, `asCommaList`, `asMap` — нормализация JSON в одном месте для обеих моделей → [parsing.dart](../lib/data/models/parsing.dart)
- [x] `Breed.fromJson` — обязательны только `id` и `name`, пустые строки нормализуются в `null`; уровней 1–5 в API нет → [breed.dart](../lib/data/models/breed.dart)
- [x] `Cat` — изображение и порода в одном объекте (Р2); `breeds` может отсутствовать целиком, быть пустым или содержать породу → [cat.dart](../lib/data/models/cat.dart)

### 2.3 Ошибки
- [x] `FailureKind` на шесть причин, `AppFailure` с `title` и `message` без текста исключения → [app_failure.dart](../lib/data/app_failure.dart)

### 2.4 Клиент API
- [x] `CatApiClient`: заголовок `x-api-key` только при заданном ключе (Р13), таймаут 10 с (Р5), единственное место, где живёт `http` → [cat_api_client.dart](../lib/data/cat_api_client.dart)
- [x] Маппинг сбоёв: `TimeoutException` → таймаут, `http.ClientException` → нет сети (хватает на web и Android), `ArgumentError` → нет сети, 401/403 → ключ, прочие коды → сервер, `FormatException` → данные
- [x] `randomCat()` и `breeds()` — два метода, больше ничего; каталог сортируется по названию
- [x] Проверено на живом API: с ключом, без ключа, с неверным ключом, с недостижимым хостом

## 3. Состояние

- [ ] `SwipeController extends ChangeNotifier`: текущий кот, счётчик, префетч следующего, флаг «действие выполняется» → `lib/features/swipe/swipe_controller.dart`
- [ ] `like()` и `skip()` — **один** общий путь для кнопки и жеста (С2, С3); guard на входе (С4)
- [ ] `BreedsController extends ChangeNotifier`: список пород, загружается один раз, кэшируется, при ошибке прежний список не стирается (С6) → `lib/features/breeds/breeds_controller.dart`
- [ ] Оба контроллера провайдятся **выше** `NavigationBar` и навигации (Р1) → `lib/main.dart`

## 4. Главный экран

- [ ] `HomeShell`: `NavigationBar`, две вкладки, `breeds_tab` → `lib/home_shell.dart`
- [ ] Компактная строка сверху: заголовок + чип счётчика `like_counter` → `lib/features/swipe/swipe_screen.dart`
- [ ] `CatCard`: фото, скрим, название породы, метки `cat_card` и `cat_breed_name` → `lib/features/swipe/cat_card.dart`
- [ ] Карточка-подложка под текущей (видна следующая)
- [ ] Жест: следование за пальцем, наклон, улёт после порога → `lib/features/swipe/swipe_gesture.dart`
- [ ] Кнопки `like_button` и `dislike_button`, та же анимация, что у жеста → `lib/features/swipe/action_buttons.dart`
- [ ] Вибрация на лайке, анимация цифры счётчика
- [ ] Проверить С4 вручную: десять быстрых тапов → +1 к счётчику, один переход

## 5. Детали кота

- [ ] Экран: то же изображение, полная информация о породе (С5) → `lib/features/cat_detail/cat_detail_screen.dart`
- [ ] Кот передаётся объектом, повторный запрос не делается
- [ ] Проверить: Back не меняет кота и не сбрасывает счётчик

## 6. Каталог пород

- [ ] Список плиток: миниатюра, название, происхождение → `lib/features/breeds/breeds_screen.dart`
- [ ] Скелетон списка на загрузке, ошибка с повтором
- [ ] Проверить: переключение вкладок туда-обратно не перезагружает список

## 7. Детали породы

- [ ] Описание и минимум четыре характеристики (С7) → `lib/features/breeds/breed_detail_screen.dart`
- [ ] Пустые поля скрываются целиком, «null» на экране не появляется

## 8. Надёжность

- [ ] `ErrorView`: иконка, текст, `retry_button` — один виджет на все экраны → `lib/widgets/error_view.dart`
- [ ] `Skeleton` для карточки и списка → `lib/widgets/skeleton.dart`
- [ ] О6: кот без породы — плашка вместо названия, детали недоступны
- [ ] О7: пустой и неверный ключ — **отдельные** сообщения, не путаются с О6
- [ ] `CatImage` — единственный виджет, через который идут все картинки: `loadingBuilder` и `errorBuilder` (Р4, О8) → `lib/widgets/cat_image.dart`
- [ ] О9: пройти по коду и убедиться, что `BuildContext` после `await` не используется; `flutter analyze` ловит это линтом
- [ ] Прогнать О1–О9 по рецептам из [quality-gates.md](quality-gates.md)

## 9. Доступность и узкий экран

- [ ] Все семь меток из `spec.md` на месте: `Semantics(identifier:)` + одноимённый `Key`
- [ ] `aria`-аналоги: `tooltip`/`semanticLabel` у кнопок-иконок
- [ ] Проверка на 320 dp: перенос названия породы, `Wrap` у чипов, сетка характеристик в одну колонку
- [ ] `SafeArea` у карточки и нижней панели

## 10. Иконка и сборка

- [ ] Иконка 1024×1024 → `assets/icon/app_icon.png`
- [ ] `flutter_launcher_icons` настроен, `dart run flutter_launcher_icons` выполнен
- [ ] `flutter build apk --release --dart-define-from-file=config.json` проходит
- [ ] Проверка на реальном устройстве или эмуляторе

## 11. Релиз

- [ ] Удалить `web/` (Р9)
- [ ] Финальная чистка: ни одного неиспользуемого файла, класса, зависимости; ни одного закомментированного блока
- [ ] Скриншоты всех экранов в обеих темах + состояние ошибки
- [ ] README: описание, реализованный функционал, известные проблемы, скриншоты, ссылка на APK, команда запуска и выполненные проверки, устройство приложения. **Раздел «Устройство приложения» пишет автор, не агент**
- [ ] Журнал gates заполнен, находки ревью записаны
- [ ] Тег и GitHub Release с APK на релизном коммите — делает автор
- [ ] Проверить доступ к репозиторию, медиа и Release из инкогнито
