# VOID

Лёгкий независимый клиент Telegram для телефона на Flutter + официальном **TDLib**.

**Скачать APK для Android:** [последний Release](https://github.com/jelatinchik78/void-messenger/releases/latest) → universal `void-messenger-v0.1.3.apk` или `...-arm64-v8a.apk` / `...-armeabi-v7a.apk`.

**Важно:** публичные ключи из интернета не работают — Telegram возвращает `API_ID_PUBLISHED_FLOOD`. Нужны свои ключи из https://my.telegram.org/apps. Если сайт пишет «Too many attempts», подождите 2–24 часа и зайдите через мобильный интернет без VPN (IP должен совпадать со страной номера). Свои ключи можно заменить в `Настройки → Ключи Telegram API`.

- **Material 3** и продвинутая система тем
- **Жидкое стекло** (`BackdropFilter` + полупрозрачные поверхности), полностью настраивается
- **Фирменная иконка** «чёрная дыра»: legacy + adaptive для Android, источник — `assets/void_logo.jpg`
- **AMOLED-тема по умолчанию** (`#000000` фон, без свечения — экономия батареи)
- Редактор темы: цвета, размытие, прозрачность, границы, радиусы, масштаб шрифта, пресеты, экспорт/импорт JSON
- Реальная авторизация и сообщения через TDLib (не демо-данные)

> VOID — независимый проект и не связан с Telegram.

## Требования

- Flutter **3.38+** (проверено на 3.50.1)
- Android SDK (для сборки APK)
- Ключи API приложения Telegram: [my.telegram.org/apps](https://my.telegram.org/apps)

## Быстрый старт

```bash
flutter pub get
flutter run
```

При первом запуске приложение попросит **API ID** и **API hash**. Их можно также передать при сборке:

```bash
flutter run --dart-define=API_ID=123456 --dart-define=API_HASH=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Сборка APK:

```bash
flutter build apk --release
# или один APK для всех архитектур:
flutter build apk --release --split-per-abi
```

## Устройство

```
lib/
  main.dart                 точка входа, выбор экрана по состоянию авторизации
  core/
    td_service.dart          обёртка над TdClient: auth, чаты, история, отправка
    ui_models.dart           лёгкие модели уровня UI
    prefs.dart               локальные настройки (SharedPreferences)
  theme/
    void_theme.dart          модель темы, пресеты, Material 3 ThemeData
    glass.dart               VoidBackdrop / GlassPanel / GlassChip
  ui/
    credentials_screen.dart  ввод API-ключей
    auth_screen.dart         телефон → код → пароль → регистрация
    chat_list_screen.dart    список чатов и поиск по @username
    chat_screen.dart         диалог и отправка сообщений
    settings_screen.dart     настройки, пресеты, выход
    theme_editor_screen.dart редактор оформления
    widgets.dart             аватар, слайдер, HSV-пикер, утилиты цвета
```

TDLib поставляется нативно пакетом `tdlib` (архив `libtdjson` для Android/iOS/Desktop загружается build hook'ом). Свой вариант можно задать в `pubspec.yaml`:

```yaml
hooks:
  user_defines:
    tdlib:
      library_path: path/to/libtdjson.so
```

## Кастомизация

Все параметры темы хранятся в JSON и редактируются в `Настройки → Редактор темы`:

| Параметр | Что меняет |
|---|---|
| `seed` / `accent` | цветовая схема Material 3 (`ColorScheme.fromSeed`) |
| `brightness` | светлая / тёмная / системная |
| `blur` | сила размытия стекла; `0` полностью отключает `BackdropFilter` |
| `glassOpacity` | прозрачность панелей |
| `borderOpacity` | яркость тонкой границы стекла |
| `radius` | скругление панелей и кнопок |
| `bgTop` / `bgBottom` | градиент фона (для AMOLED — чёрный) |
| `fontScale` | масштаб текста |
| `glassBubbles` | стеклянные пузыри сообщений |
| `glow` | мягкие цветные пятна на фоне |

Пресеты: **VOID AMOLED** (по умолчанию), VOID Noir, Aurora Frost, Ultraviolet, Ocean Glass, Ember, Paper, Mono.

## Ограничения первой версии

Пока реализованы текст, список чатов и базовая авторизация. Медиа-вложения, звонки, каналы и полный набор настроек TDLib будут добавлены следующими шагами.

## Лицензия

MIT. TDLib распространяется по BSD-3-Clause (см. репозиторий `tdlib/td`).
