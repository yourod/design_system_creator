# Flutter-дизайн-система из YAML

Этот репозиторий генерирует Flutter-пакет production-уровня и локальный
Flutter Web preview из YAML-манифеста. Production-артефакт для встраивания в
другие Flutter-приложения создаётся в скрытой ignored-папке
`.generated/design_system/`.

Видимая структура первой итерации:

```text
core/
scripts/
workspace/
```

Назначение:

| Папка | Назначение |
| --- | --- |
| `workspace/` | YAML-источник истины, который редактирует дизайнер. |
| `core/` | Генератор, схема, пакет preview и Docker toolchain. |
| `scripts/` | Удобный API поверх Docker-команд. |

Сгенерированные выходные файлы:

```text
.generated/design_system/
core/packages/design_system_preview/lib/
core/packages/design_system_preview/build/
```

Они не являются источником истины и не должны коммититься.
`docs/SOT.md` является архитектурным источником истины и должен оставаться в git.

Текущий YAML-контракт:

```text
workspace/ds.yaml
workspace/generator.yaml
workspace/tokens/
workspace/themes/
workspace/components/
workspace/preview/
```

Минимальный контракт компонента сейчас реализован только для кнопки:

```text
workspace/components/button.yaml
  button.default_variant
  button.variants.<variant>.text_style
  button.variants.<variant>.radius
  button.variants.<variant>.padding_x
  button.variants.<variant>.padding_y
  button.variants.<variant>.min_height
  button.variants.<variant>.states.default
```

Validator принимает только известные состояния кнопки:

```text
default
hover
pressed
focused
disabled
loading
error
success
selected
```

На текущем этапе поддерживаются только:

- foundation-токены
- темы
- component theme для кнопки
- сгенерированный `AppButton`
- адаптеры тем Material/Cupertino
- сгенерированное preview-приложение

Пока не поддерживаются:

- сгенерированные компонентные виджеты, кроме `AppButton`
- component themes для input/card
- handwritten-виджеты как источник истины

## Что генерируется

Из YAML генерируются:

- `DesignSystemApp`
- `AppThemeData`
- `AppTheme`
- `AppColors`
- `AppTextStyles`
- compatibility alias `AppTypography`
- `AppSpacing`
- `AppRadii`
- `AppSizes`
- `AppDurations`
- `AppBreakpoints`
- `AppShadows`
- `AppComponentThemes`
- `AppButtonTheme`
- `AppButton`
- `AppMaterialTheme`
- `AppMaterialColorScheme`
- `AppMaterialTextTheme`
- `AppMaterialComponentThemes`
- `AppCupertinoTheme`
- `AppCupertinoTextTheme`
- минимальная Flutter Web preview-обвязка для локальной проверки

Структура сгенерированного production-пакета:

`.generated/design_system/` - это самостоятельный Dart/Flutter-пакет. После
генерации его можно подключать как `path` dependency, Git dependency или Git
submodule.

```text
.generated/design_system/
  pubspec.yaml
  analysis_options.yaml
  README.md
  CHANGELOG.md
  LICENSE
  .gitignore
  lib/
    design_system.dart
    design_system_app.dart
    design_system_components.dart
    design_system_cupertino.dart
    design_system_foundation.dart
    design_system_material.dart
    design_system_theme.dart
    src/generated/
      app/design_system_app.dart
      theme/app_theme.dart
      theme/app_theme_data.dart
      theme/app_theme_context.dart
      theme/app_theme_mode.dart
      theme/app_component_themes.dart
      theme/components/app_button_theme.dart
      components/buttons/app_button.dart
      theme/material/app_material_theme.dart
      theme/material/app_material_color_scheme.dart
      theme/material/app_material_text_theme.dart
      theme/material/app_material_component_themes.dart
      theme/cupertino/app_cupertino_theme.dart
      theme/cupertino/app_cupertino_text_theme.dart
      tokens/app_colors.dart
      tokens/app_text_styles.dart
      tokens/app_typography.dart
      tokens/app_spacing.dart
      tokens/app_radii.dart
      tokens/app_sizes.dart
      tokens/app_durations.dart
      tokens/app_breakpoints.dart
      tokens/app_shadows.dart
  test/
    design_system_test.dart
  example/
    pubspec.yaml
    lib/main.dart
```

Выходные файлы preview-приложения:

Генератор создаёт только минимальную Flutter Web обвязку preview. Этот код не
является API production-пакета и не должен подключаться внешними приложениями.

Сгенерированные wrapper-файлы preview:

```text
core/packages/design_system_preview/lib/
  main.dart
  preview_app.dart
```

Handwritten Flutter-код preview, который можно развивать с помощью AI-агента,
находится здесь:

```text
core/packages/design_system_preview/lib/user_preview/preview_content.dart
```

`preview_content.dart` создается generator только если файла еще нет. Повторная
генерация не должна перетирать handwritten preview-код.

## Запуск

Весь pipeline работает только через Docker:

```bash
./scripts/up.sh
./scripts/down.sh
```

`up.sh` использует локальный Docker image
`design_system_flutter_toolchain:local`, если он уже собран. Это позволяет
запускать pipeline без обращения к `ghcr.io` при каждом старте.

Если toolchain image ещё не собран и Docker не может достучаться до `ghcr.io`,
нужно либо повторить запуск при рабочей сети, либо заранее подтянуть базовый
image:

```bash
docker pull ghcr.io/cirruslabs/flutter:beta
```

Можно также указать другой локальный Flutter image:

```bash
FLUTTER_TOOLCHAIN_IMAGE=your_flutter_image:tag ./scripts/up.sh
```

Для принудительной пересборки:

```bash
FORCE_DOCKER_BUILD=1 ./scripts/up.sh
```

`up.sh` делает:

1. Собирает Docker toolchain.
2. Валидирует YAML.
3. Генерирует Dart-файлы.
4. Очищает `build/web` и собирает Flutter Web preview без PWA/service worker cache.
5. Пересоздаёт и публикует preview локально через `preview_server`.

После запуска preview доступен на `http://127.0.0.1:8080` или на порту из `PREVIEW_PORT`.

## CLI

Внутри Docker используются команды:

```text
design_system validate
design_system generate
```

`validate` проверяет:

- структуру `workspace/ds.yaml`
- imports
- resolver ссылок `{...}`
- отсутствующие токены
- циклы
- неправильные типы
- неизвестные поля

`generate` поверх валидного graph создаёт самостоятельный пакет
`.generated/design_system/` и локальное preview-приложение.

## Использование пакета

Во внешнем Flutter-проекте подключение должно быть таким:

```yaml
dependencies:
  design_system:
    path: .generated/design_system
```

```dart
import 'package:design_system/design_system.dart';
```

Пример:

```dart
runApp(
  DesignSystemApp(
    theme: AppThemeData.light(),
    darkTheme: AppThemeData.dark(),
    home: const MyHomePage(),
  ),
);
```

## Ссылки между токенами

Формат ссылок:

```text
{colors.palette.blue.600}
{typography.styles.body}
{spacing.scale.md}
```

Resolver поддерживает:

- ссылки внутри токенов
- ссылки внутри тем
- ошибки отсутствующих ссылок
- ошибки циклических ссылок
- ошибки несовпадения типов
