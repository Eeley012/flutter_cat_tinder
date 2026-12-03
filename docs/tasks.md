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
- [x] Обе темы проверены глазами; временный `_ThemeCheck` удалён вместе с заменой `main.dart` на `HomeShell`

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

- [x] `SwipeController extends ChangeNotifier`: текущий кот, счётчик, префетч следующего, флаг `isActing` → [swipe_controller.dart](../lib/features/swipe/swipe_controller.dart)
- [x] `like()` и `skip()` ведут в один приватный `_act` (С2, С3); guard на входе (С4)
- [x] `_notify()` вместо `notifyListeners()` — аналог `mounted` для контроллера (О9)
- [x] `BreedsController`: `loadOnce()` работает только в первый раз, при сбое прежний список не стирается (С6) → [breeds_controller.dart](../lib/features/breeds/breeds_controller.dart)
- [x] Оба контроллера провайдятся **выше** `MaterialApp`, то есть выше `Navigator` и вкладок (Р1) → [main.dart](../lib/main.dart)

## 4. Главный экран

- [x] `HomeShell`: `NavigationBar`, две вкладки в `IndexedStack`, метка `breeds_tab` → [home_shell.dart](../lib/home_shell.dart)
- [x] Компактная строка сверху: заголовок + чип счётчика `like_counter` с анимацией цифры → [swipe_screen.dart](../lib/features/swipe/swipe_screen.dart)
- [x] `CatCard`: фото, затемнение, название породы, метки `cat_card` и `cat_breed_name`; при отсутствии ключа подпись про ключ (Р13) → [cat_card.dart](../lib/features/swipe/cat_card.dart)
- [x] Карточка-подложка под текущей
- [x] Жест: следование за пальцем, наклон до 16°, улёт после порога 28% ширины либо по скорости, упругий возврат → [swipe_deck.dart](../lib/features/swipe/swipe_deck.dart)
- [x] Кнопки `like_button` и `dislike_button` вызывают тот же `_fling`, что и жест → [swipe_deck.dart](../lib/features/swipe/swipe_deck.dart)
- [x] Подсказка-значок поверх карточки по мере увода в сторону
- [x] Вибрация на лайке (`HapticFeedback.lightImpact`, без await)
- [x] С4 проверен на устройстве: десять одновременных нажатий дали +1, а не +10

## 5. Детали кота

- [x] Экран: то же изображение, характеристики, описание, история (С5) → [cat_detail_screen.dart](../lib/features/cat_detail/cat_detail_screen.dart)
- [x] Кот передаётся готовым объектом, повторного запроса нет, поэтому у экрана нет ни загрузки, ни ошибки
- [x] Детали открываются с тем же котом и фото; Back возвращает к нему же

## 6. Каталог пород

- [x] Список плиток: миниатюра, название, происхождение; у 41 породы без картинки — первая буква названия → [breeds_screen.dart](../lib/features/breeds/breeds_screen.dart)
- [x] Скелетон списка на загрузке, сбой с повтором, пустой каталог отдельным состоянием
- [x] Каталог на устройстве: 107 пород, буква вместо фото у пород без картинки

## 7. Детали породы

- [x] Описание, история и до пяти характеристик (С7) → [breed_detail_screen.dart](../lib/features/breeds/breed_detail_screen.dart)
- [x] `BreedFacts` — один виджет на оба экрана деталей; разница между ними получается из nullable-полей сама → [breed_facts.dart](../lib/widgets/breed_facts.dart)
- [x] Пустые поля скрываются целиком, «null» на экране не появляется

## 8. Надёжность

- [x] `ErrorView`: иконка под причину, заголовок, пояснение, `retry_button` — один виджет на все экраны → [error_view.dart](../lib/widgets/error_view.dart)
- [x] `Skeleton` с пульсацией, для карточки и для списка → [skeleton.dart](../lib/widgets/skeleton.dart)
- [x] О6: кот без породы — плашка вместо названия, «Подробнее» и переход в детали недоступны
- [x] О7: пустой и неверный ключ — отдельные сообщения, не путаются с О6 (Р13)
- [x] `CatPhoto` — кадр по настоящим пропорциям снимка, с ограничением высоты и центрированием → [cat_image.dart](../lib/widgets/cat_image.dart)
- [x] `CatImage` — единственный виджет, через который идут все картинки: `loadingBuilder`, `errorBuilder`, плавное появление (Р4, О8) → [cat_image.dart](../lib/widgets/cat_image.dart)
- [x] О9: `BuildContext` после `await` не используется; линт `use_build_context_synchronously` включён, в контроллерах есть `_notify()` вместо прямого `notifyListeners()`
- [x] О5: пустой каталог — отдельное состояние с кнопкой повтора, а не пустой экран
- [x] О1, О3, О4, О5, О6, О7 и не-JSON прогнаны на подменном источнике, результаты в [quality-gates.md](quality-gates.md)
- [x] О2 и О8 проверены на устройстве: при потере сети счётчик сохранился, при сбое загрузки фото показан плейсхолдер

## 9. Доступность и узкий экран

- [x] Все семь меток на месте, проверено построчным поиском: у каждой есть и `Semantics(identifier:)`, и одноимённый `Key`
- [x] Кнопки-иконки несут `Semantics(label:)`: «Лайк», «Пропустить», «Назад»; счётчик читается как «Лайков: N`»
- [x] Статический аудит вёрстки: жёстких ширин больше 96 точек нет, строка с происхождением сделана гибкой, сетка характеристик переключается в одну колонку при ширине меньше 320
- [x] Проверка на 320 dp на устройстве через `wm size 320x640`: ничего не обрезано
- [x] `SafeArea` у оболочки вкладок; на экранах деталей нижний отступ учитывает системную панель через `MediaQuery.viewPaddingOf`

## 10. Иконка и сборка

- [x] Иконка: силуэт кота на акцентном фоне, нос сердечком → `assets/icon/app_icon.png` и `app_icon_foreground.png`, SVG-исходники вне репозитория
- [x] `flutter_launcher_icons` настроен в [pubspec.yaml](../pubspec.yaml), сгенерированы пять плотностей mipmap, adaptive-иконка и `colors.xml`
- [x] `flutter build apk --release --dart-define-from-file=config.json` проходит: 45.4 МБ, три ABI
- [x] Содержимое APK проверено: `applicationId`, метка «Кототиндер», adaptive-иконка
- [x] Проверка на эмуляторе Android 16: установка, запуск, С1, С3, С4, С5, С6, О1, О8, узкий экран 320×640

## 11. Релиз

- [x] Удалены `web/` (7 файлов) и `webHtmlElementStrategy` из `CatImage` (Р9, Р14); из настроек генератора иконок убран ключ `web`
- [x] Финальная чистка пройдена аудитом: файлов без ссылок нет, `TODO` и `print` нет, закомментированного кода нет, оператор `!` не используется нигде
- [ ] Скриншоты всех экранов в обеих темах + состояние ошибки
- [ ] README: описание, реализованный функционал, известные проблемы, скриншоты, ссылка на APK, команда запуска и выполненные проверки, устройство приложения. **Раздел «Устройство приложения» пишет автор, не агент**
- [ ] Журнал gates заполнен, находки ревью записаны
- [ ] Тег и GitHub Release с APK на релизном коммите — делает автор
- [ ] Проверить доступ к репозиторию, медиа и Release из инкогнито
