# design_system_preview

Локальное Flutter Web-приложение для предпросмотра сгенерированной дизайн-системы.

## Назначение

Пакет показывает реальные Flutter-компоненты из `.generated/design_system/`.
Он не является production API и нужен только для локальной визуальной проверки
тем, токенов и компонентов.

Generated-файлы preview:

```text
lib/main.dart
lib/preview_app.dart
```

Handwritten preview-блоки:

```text
lib/user_preview/
  preview_content.dart
  basic_widgets.dart
  buttons.dart
  inputs.dart
  lists.dart
  navigation.dart
  scrolling.dart
```

`preview_content.dart` отвечает за общую раскладку, переключение темы и нижний
navigation bar между preview-страницами. Каждая новая группа виджетов должна
получать отдельную страницу и отдельный одноимённый файл внутри
`lib/user_preview/`.

Правило добавления новой группы:

1. Создать файл группы, например `inputs.dart` или `cards.dart`.
2. Вынести в него все preview-виджеты этой группы.
3. Подключить страницу группы в `preview_content.dart`.
4. Добавить пункт группы в нижний navigation bar.
5. Читать активную тему только через `context.appTheme`.

## Запуск

Запускать preview нужно из корня репозитория:

```bash
./scripts/up.sh
```

После сборки приложение доступно по адресу `http://127.0.0.1:8080`.

Preview-пакет не является production API. Сгенерированные `lib/main.dart` и
`lib/preview_app.dart` создаются pipeline и не коммитятся.
