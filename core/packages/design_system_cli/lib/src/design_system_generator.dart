import 'dart:io';

import 'package:design_system_schema/design_system_schema.dart';

class GenerationException implements Exception {
  const GenerationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DesignSystemGenerationResult {
  const DesignSystemGenerationResult({
    required this.outputDirectory,
    required this.generatedFiles,
  });

  final String outputDirectory;
  final List<String> generatedFiles;
}

class DesignSystemGenerator {
  Future<DesignSystemGenerationResult> generateProject(
    String projectRootPath, {
    void Function(String relativePath)? onValidationFileCheckStart,
    void Function(String relativePath)? onFileGenerated,
    void Function(String outputDirectory)? onFormatStart,
  }) async {
    final loader = DesignSystemProjectLoader();

    ResolvedDesignSystemProject project;
    try {
      project = await loader.loadProject(
        projectRootPath,
        onFileCheckStart: onValidationFileCheckStart,
      );
    } on DesignSystemValidationException catch (error) {
      throw GenerationException(
        'Generation aborted because validation failed.\n'
        '${error.report.format()}',
      );
    }

    final generatedFiles = _renderFiles(project);

    if (project.generator.cleanBeforeGenerate) {
      await _cleanOutputDirectories(projectRootPath, project);
    }

    final writtenFiles = <String>[];
    for (final entry in generatedFiles.entries) {
      final relativePath = entry.key;
      final file = File('$projectRootPath/$relativePath');
      await file.parent.create(recursive: true);
      await file.writeAsString(entry.value);
      writtenFiles.add(relativePath);
      onFileGenerated?.call(relativePath);
    }

    final previewContentPath = await _ensurePreviewContentFile(
      projectRootPath,
      project,
    );
    if (previewContentPath != null) {
      writtenFiles.add(previewContentPath);
      onFileGenerated?.call(previewContentPath);
    }

    if (writtenFiles.isNotEmpty) {
      onFormatStart?.call(project.generator.packageDirectory);
      await _formatFiles(projectRootPath, project, writtenFiles);
    }

    return DesignSystemGenerationResult(
      outputDirectory: project.generator.packageDirectory,
      generatedFiles: writtenFiles,
    );
  }

  Future<void> _cleanOutputDirectories(
    String projectRootPath,
    ResolvedDesignSystemProject project,
  ) async {
    final generatedOutput = Directory(
      '$projectRootPath/${_joinPath(project.generator.packageDirectory, project.generator.outputDirectory)}',
    );
    if (await generatedOutput.exists()) {
      await generatedOutput.delete(recursive: true);
    }

    if (project.generator.generatedFiles.previewApp) {
      const generatedPreviewFiles = <String>[
        'core/packages/design_system_preview/lib/main.dart',
        'core/packages/design_system_preview/lib/preview_app.dart',
        'core/packages/design_system_preview/lib/preview_home_page.dart',
      ];

      for (final relativePath in generatedPreviewFiles) {
        final file = File('$projectRootPath/$relativePath');
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
  }

  Future<String?> _ensurePreviewContentFile(
    String projectRootPath,
    ResolvedDesignSystemProject project,
  ) async {
    if (!project.generator.generatedFiles.previewApp) {
      return null;
    }

    const relativePath =
        'core/packages/design_system_preview/lib/user_preview/preview_content.dart';
    final file = File('$projectRootPath/$relativePath');

    if (await file.exists()) {
      return null;
    }

    await file.parent.create(recursive: true);
    await file.writeAsString(_renderPreviewContentTemplate());
    return relativePath;
  }

  Future<void> _formatFiles(
    String projectRootPath,
    ResolvedDesignSystemProject project,
    List<String> writtenFiles,
  ) async {
    final packageFiles = <String>[];
    final previewFiles = <String>[];
    final packageDirectory = _normalizeRelativeDirectory(
      project.generator.packageDirectory,
    );

    for (final path in writtenFiles) {
      if (!path.endsWith('.dart')) {
        continue;
      }

      if (path.startsWith('core/packages/design_system_preview/')) {
        previewFiles.add(
          path.replaceFirst('core/packages/design_system_preview/', ''),
        );
      } else if (packageDirectory.isEmpty || packageDirectory == '.') {
        packageFiles.add(path);
      } else if (path.startsWith('$packageDirectory/')) {
        packageFiles.add(path.replaceFirst('$packageDirectory/', ''));
      }
    }

    if (packageFiles.isNotEmpty) {
      await _runFormat(
        workingDirectory: packageDirectory.isEmpty || packageDirectory == '.'
            ? projectRootPath
            : '$projectRootPath/$packageDirectory',
        files: packageFiles,
      );
    }

    if (previewFiles.isNotEmpty) {
      await _runFormat(
        workingDirectory:
            '$projectRootPath/core/packages/design_system_preview',
        files: previewFiles,
      );
    }
  }

  Future<void> _runFormat({
    required String workingDirectory,
    required List<String> files,
  }) async {
    final result = await Process.run('dart', [
      'format',
      ...files,
    ], workingDirectory: workingDirectory);

    if (result.exitCode != 0) {
      throw GenerationException(
        'dart format failed in $workingDirectory.\n'
        '${result.stdout}\n${result.stderr}',
      );
    }
  }

  Map<String, String> _renderFiles(ResolvedDesignSystemProject project) {
    final packageDirectory = project.generator.packageDirectory;
    final outputDirectory = project.generator.outputDirectory;
    final files = <String, String>{};

    files[_packagePath(packageDirectory, 'pubspec.yaml')] =
        _renderPackagePubspec(project);
    files[_packagePath(packageDirectory, 'analysis_options.yaml')] =
        _renderAnalysisOptions();
    files[_packagePath(packageDirectory, 'README.md')] = _renderPackageReadme(
      project,
    );
    files[_packagePath(packageDirectory, 'CHANGELOG.md')] =
        _renderPackageChangelog(project);
    files[_packagePath(packageDirectory, 'LICENSE')] = _renderPackageLicense();
    files[_packagePath(packageDirectory, '.gitignore')] =
        _renderPackageGitignore();
    files[_packagePath(packageDirectory, 'test/design_system_test.dart')] =
        _withHeader(_renderPackageSmokeTest(project));
    files[_packagePath(packageDirectory, 'example/pubspec.yaml')] =
        _renderExamplePubspec(project);
    files[_packagePath(packageDirectory, 'example/lib/main.dart')] =
        _withHeader(_renderExampleMain(project));

    files[_packagePath(
      packageDirectory,
      'lib/design_system.dart',
    )] = _withHeader('''
export 'design_system_app.dart';
export 'design_system_components.dart';
export 'design_system_cupertino.dart';
export 'design_system_foundation.dart';
export 'design_system_material.dart';
export 'design_system_theme.dart';
''');

    files[_packagePath(packageDirectory, 'lib/design_system_app.dart')] =
        _withHeader("export 'src/generated/app/design_system_app.dart';\n");

    files[_packagePath(
      packageDirectory,
      'lib/design_system_foundation.dart',
    )] = _withHeader('''
export 'src/generated/tokens/app_colors.dart';
export 'src/generated/tokens/app_breakpoints.dart';
export 'src/generated/tokens/app_durations.dart';
export 'src/generated/tokens/app_radii.dart';
export 'src/generated/tokens/app_sizes.dart';
export 'src/generated/tokens/app_shadows.dart';
export 'src/generated/tokens/app_spacing.dart';
export 'src/generated/tokens/app_text_styles.dart';
export 'src/generated/tokens/app_typography.dart';
''');

    files[_packagePath(
      packageDirectory,
      'lib/design_system_theme.dart',
    )] = _withHeader('''
export 'src/generated/theme/app_component_themes.dart';
export 'src/generated/theme/app_theme.dart';
export 'src/generated/theme/app_theme_context.dart';
export 'src/generated/theme/app_theme_data.dart';
export 'src/generated/theme/app_theme_mode.dart';
export 'src/generated/theme/components/app_button_theme.dart';
''');

    files[_packagePath(
      packageDirectory,
      'lib/design_system_components.dart',
    )] = _withHeader('''
export 'src/generated/components/buttons/app_button.dart';
export 'src/generated/theme/app_component_themes.dart';
export 'src/generated/theme/components/app_button_theme.dart';
''');

    files[_packagePath(
      packageDirectory,
      'lib/design_system_material.dart',
    )] = _withHeader('''
export 'src/generated/theme/material/app_material_color_scheme.dart';
export 'src/generated/theme/material/app_material_component_themes.dart';
export 'src/generated/theme/material/app_material_text_theme.dart';
export 'src/generated/theme/material/app_material_theme.dart';
''');

    files[_packagePath(
      packageDirectory,
      'lib/design_system_cupertino.dart',
    )] = _withHeader('''
export 'src/generated/theme/cupertino/app_cupertino_text_theme.dart';
export 'src/generated/theme/cupertino/app_cupertino_theme.dart';
''');

    if (project.generator.generatedFiles.app) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/app/design_system_app.dart',
      )] = _withHeader(
        _renderDesignSystemApp(project),
      );
    }
    if (project.generator.generatedFiles.themeData) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/app_theme_data.dart',
      )] = _withHeader(
        _renderAppThemeData(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/app_theme_mode.dart',
      )] = _withHeader(
        _renderAppThemeMode(),
      );
      if (project.generator.generatedFiles.componentThemes &&
          project.componentThemes != null) {
        files[_packagePath(
          packageDirectory,
          '$outputDirectory/components/buttons/app_button.dart',
        )] = _withHeader(
          _renderAppButton(project),
        );
        files[_packagePath(
          packageDirectory,
          '$outputDirectory/theme/app_component_themes.dart',
        )] = _withHeader(
          _renderAppComponentThemes(),
        );
        files[_packagePath(
          packageDirectory,
          '$outputDirectory/theme/components/app_button_theme.dart',
        )] = _withHeader(
          _renderAppButtonTheme(),
        );
      }
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/material/app_material_color_scheme.dart',
      )] = _withHeader(
        _renderAppMaterialColorScheme(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/material/app_material_text_theme.dart',
      )] = _withHeader(
        _renderAppMaterialTextTheme(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/material/app_material_component_themes.dart',
      )] = _withHeader(
        _renderAppMaterialComponentThemes(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/material/app_material_theme.dart',
      )] = _withHeader(
        _renderAppMaterialTheme(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/cupertino/app_cupertino_text_theme.dart',
      )] = _withHeader(
        _renderAppCupertinoTextTheme(project),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/cupertino/app_cupertino_theme.dart',
      )] = _withHeader(
        _renderAppCupertinoTheme(project),
      );
    }
    if (project.generator.generatedFiles.themeProvider) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/app_theme.dart',
      )] = _withHeader(
        _renderAppTheme(),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/theme/app_theme_context.dart',
      )] = _withHeader(
        _renderAppThemeContext(),
      );
    }
    if (project.generator.generatedFiles.colors) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_colors.dart',
      )] = _withHeader(
        _renderAppColors(project.lightTheme.colors.keys),
      );
    }
    if (project.generator.generatedFiles.typography) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_text_styles.dart',
      )] = _withHeader(
        _renderAppTextStyles(project.lightTheme.typography.keys),
      );
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_typography.dart',
      )] = _withHeader(
        _renderAppTypographyCompatibility(),
      );
    }
    if (project.generator.generatedFiles.spacing) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_spacing.dart',
      )] = _withHeader(
        _renderNumericTokenClass('AppSpacing', project.lightTheme.spacing),
      );
    }
    if (project.generator.generatedFiles.radii) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_radii.dart',
      )] = _withHeader(
        _renderNumericTokenClass('AppRadii', project.lightTheme.radii),
      );
    }
    files[_packagePath(
      packageDirectory,
      '$outputDirectory/tokens/app_sizes.dart',
    )] = _withHeader(
      _renderNumericTokenClass('AppSizes', project.lightTheme.sizes),
    );
    files[_packagePath(
      packageDirectory,
      '$outputDirectory/tokens/app_durations.dart',
    )] = _withHeader(
      _renderNumericTokenClass('AppDurations', project.lightTheme.durations),
    );
    files[_packagePath(
      packageDirectory,
      '$outputDirectory/tokens/app_breakpoints.dart',
    )] = _withHeader(
      _renderNumericTokenClass(
        'AppBreakpoints',
        project.lightTheme.breakpoints,
      ),
    );
    if (project.generator.generatedFiles.shadows) {
      files[_packagePath(
        packageDirectory,
        '$outputDirectory/tokens/app_shadows.dart',
      )] = _withHeader(
        _renderAppShadows(project.lightTheme.shadows.keys),
      );
    }
    if (project.generator.generatedFiles.previewApp) {
      files['core/packages/design_system_preview/lib/main.dart'] = _withHeader(
        _renderPreviewMain(),
      );
      files['core/packages/design_system_preview/lib/preview_app.dart'] =
          _withHeader(_renderPreviewApp(project));
    }

    return files;
  }

  String _renderPackagePubspec(ResolvedDesignSystemProject project) {
    return '''
name: ${project.manifest.flutter.packageName}
description: Generated Flutter design system package.
publish_to: none
version: 0.1.0

environment:
  sdk: ">=3.11.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter

flutter:
  uses-material-design: false
''';
  }

  String _renderAnalysisOptions() {
    return '''
linter:
  rules:
    always_declare_return_types: true
    avoid_print: true
    prefer_const_constructors: true
    prefer_final_fields: true
    prefer_final_locals: true
    unnecessary_this: true
''';
  }

  String _renderPackageReadme(ResolvedDesignSystemProject project) {
    return '''
# ${project.manifest.name}

Generated Flutter design system package.

## Usage

```dart
import 'package:${project.manifest.flutter.packageName}/design_system.dart';

runApp(
  DesignSystemApp(
    theme: AppThemeData.light(),
    darkTheme: AppThemeData.dark(),
    home: const MyHomePage(),
  ),
);
```

This package is generated from YAML. Do not edit generated Dart files manually.
''';
  }

  String _renderPackageChangelog(ResolvedDesignSystemProject project) {
    return '''
# Changelog

## 0.1.0

- Generated initial ${project.manifest.name} package.
''';
  }

  String _renderPackageLicense() {
    return '''
Proprietary

This generated design system package is intended for internal application use.
Replace this file with the license required by your organization before publishing.
''';
  }

  String _renderPackageGitignore() {
    return '''
.dart_tool/
.flutter-plugins-dependencies
.pub-cache/
.pub/
build/
coverage/
pubspec.lock
''';
  }

  String _renderPackageSmokeTest(ResolvedDesignSystemProject project) {
    return '''
import 'package:${project.manifest.flutter.packageName}/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generated light and dark themes are available', () {
    expect(AppThemeData.light().id, ${_quote(project.lightTheme.id)});
    expect(AppThemeData.dark().id, ${_quote(project.darkTheme.id)});
  });

  test('generated foundation token groups are available', () {
    final theme = AppThemeData.light();

    expect(theme.sizes.contentMaxWidth, greaterThan(0));
    expect(theme.durations.normal, greaterThanOrEqualTo(0));
    expect(theme.breakpoints.desktop, greaterThan(theme.breakpoints.tablet));
  });

  testWidgets('context.appTheme reads the nearest generated theme', (tester) async {
    late AppThemeData capturedTheme;

    await tester.pumpWidget(
      AppTheme(
        data: AppThemeData.light(),
        child: Builder(
          builder: (context) {
            capturedTheme = context.appTheme;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(capturedTheme.id, ${_quote(project.lightTheme.id)});
  });

  test('generated Material and Cupertino adapters are available', () {
    final theme = AppThemeData.light();

    expect(AppMaterialTheme.fromAppTheme(theme).brightness, theme.brightness);
    expect(
      AppMaterialColorScheme.fromAppTheme(theme).primary,
      theme.colors.primary,
    );
    expect(AppCupertinoTheme.fromAppTheme(theme).brightness, theme.brightness);
  });

  test('generated component themes are available', () {
    final button = AppThemeData.light().components.button;
    final primary = button.variant(button.defaultVariant);

    expect(button.defaultVariant, ${_quote(project.componentThemes?.button.defaultVariant ?? 'primary')});
    expect(primary.minHeight, greaterThan(0));
    expect(primary.state('default').background, AppThemeData.light().colors.primary);
  });

  testWidgets('AppButton renders enabled state and handles taps', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      DesignSystemApp(
        theme: AppThemeData.light(),
        home: AppButton(
          label: 'Save',
          onPressed: () {
            taps += 1;
          },
        ),
      ),
    );

    expect(find.text('Save'), findsOneWidget);

    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
  });

  testWidgets('AppButton does not call onPressed when disabled', (tester) async {
    final taps = 0;

    await tester.pumpWidget(
      DesignSystemApp(
        theme: AppThemeData.light(),
        home: const AppButton(
          label: 'Save',
          onPressed: null,
        ),
      ),
    );

    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });

  testWidgets('AppButton renders loading state and blocks taps', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      DesignSystemApp(
        theme: AppThemeData.light(),
        home: AppButton(
          label: 'Save',
          loading: true,
          onPressed: () {
            taps += 1;
          },
        ),
      ),
    );

    expect(find.byKey(const ValueKey<String>('app_button_loading_indicator')), findsOneWidget);

    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });
}
''';
  }

  String _renderExamplePubspec(ResolvedDesignSystemProject project) {
    return '''
name: ${project.manifest.flutter.packageName}_example
description: Example app for the generated design system package.
publish_to: none
version: 0.1.0

environment:
  sdk: ">=3.11.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  ${project.manifest.flutter.packageName}:
    path: ..

flutter:
  uses-material-design: false
''';
  }

  String _renderExampleMain(ResolvedDesignSystemProject project) {
    return '''
import 'package:${project.manifest.flutter.packageName}/design_system.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(
    DesignSystemApp(
      theme: AppThemeData.light(),
      darkTheme: AppThemeData.dark(),
      home: const _ExampleHome(),
    ),
  );
}

class _ExampleHome extends StatelessWidget {
  const _ExampleHome();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ColoredBox(
      color: theme.colors.background,
      child: Center(
        child: Text(
          ${_quote(project.manifest.name)},
          style: theme.typography.body.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
''';
  }

  String _renderAppColors(Iterable<String> keys) {
    final buffer = StringBuffer()
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln()
      ..writeln('class AppColors {')
      ..writeln('  const AppColors({');

    for (final key in keys) {
      buffer.writeln('    required this.${_toLowerCamel(key)},');
    }

    buffer
      ..writeln('  });')
      ..writeln();

    for (final key in keys) {
      buffer.writeln('  final Color ${_toLowerCamel(key)};');
    }

    buffer.writeln('}');
    return buffer.toString();
  }

  String _renderAppTextStyles(Iterable<String> keys) {
    final buffer = StringBuffer()
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln()
      ..writeln('class AppTextStyles {')
      ..writeln('  const AppTextStyles({');

    for (final key in keys) {
      buffer.writeln('    required this.${_toLowerCamel(key)},');
    }

    buffer
      ..writeln('  });')
      ..writeln();

    for (final key in keys) {
      buffer.writeln('  final TextStyle ${_toLowerCamel(key)};');
    }

    buffer.writeln('}');
    return buffer.toString();
  }

  String _renderAppTypographyCompatibility() {
    return '''
import 'app_text_styles.dart';

export 'app_text_styles.dart';

typedef AppTypography = AppTextStyles;
''';
  }

  String _renderNumericTokenClass(
    String className,
    Map<String, double> values,
  ) {
    final buffer = StringBuffer()
      ..writeln('class $className {')
      ..writeln('  const $className({');

    for (final key in values.keys) {
      buffer.writeln('    required this.${_toLowerCamel(key)},');
    }

    buffer
      ..writeln('  });')
      ..writeln();

    for (final key in values.keys) {
      buffer.writeln('  final double ${_toLowerCamel(key)};');
    }

    buffer.writeln('}');
    return buffer.toString();
  }

  String _renderAppShadows(Iterable<String> keys) {
    final buffer = StringBuffer()
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln()
      ..writeln('class AppShadows {')
      ..writeln('  const AppShadows({');

    for (final key in keys) {
      buffer.writeln('    required this.${_toLowerCamel(key)},');
    }

    buffer
      ..writeln('  });')
      ..writeln();

    for (final key in keys) {
      buffer.writeln('  final BoxShadow ${_toLowerCamel(key)};');
    }

    buffer.writeln('}');
    return buffer.toString();
  }

  String _renderAppThemeData(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile = '$outputDirectory/theme/app_theme_data.dart';
    final hasComponentThemes =
        project.generator.generatedFiles.componentThemes &&
        project.componentThemes != null;
    final defaultBodyStyle = _toLowerCamel(
      _pickKey(project.lightTheme.typography.keys, ['body']),
    );

    final buffer = StringBuffer()
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln()
      ..write(hasComponentThemes ? "import 'app_component_themes.dart';\n" : '')
      ..write(
        hasComponentThemes
            ? "import 'components/app_button_theme.dart';\n"
            : '',
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_breakpoints.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_colors.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_durations.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_radii.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_sizes.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_shadows.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_spacing.dart')}';",
      )
      ..writeln(
        "import '${_relativeImport(currentFile, '$outputDirectory/tokens/app_text_styles.dart')}';",
      )
      ..writeln()
      ..writeln('class AppThemeData {')
      ..writeln('  const AppThemeData({')
      ..writeln('    required this.id,')
      ..writeln('    required this.brightness,')
      ..writeln('    required this.colors,')
      ..writeln('    required this.typography,')
      ..writeln('    required this.spacing,')
      ..writeln('    required this.radii,')
      ..writeln('    required this.sizes,')
      ..writeln('    required this.durations,')
      ..writeln('    required this.breakpoints,')
      ..writeln('    required this.shadows,')
      ..write(hasComponentThemes ? '    required this.components,\n' : '')
      ..writeln('  });')
      ..writeln()
      ..writeln('  final String id;')
      ..writeln('  final Brightness brightness;')
      ..writeln('  final AppColors colors;')
      ..writeln('  final AppTextStyles typography;')
      ..writeln('  final AppSpacing spacing;')
      ..writeln('  final AppRadii radii;')
      ..writeln('  final AppSizes sizes;')
      ..writeln('  final AppDurations durations;')
      ..writeln('  final AppBreakpoints breakpoints;')
      ..writeln('  final AppShadows shadows;')
      ..write(
        hasComponentThemes ? '  final AppComponentThemes components;\n' : '',
      )
      ..writeln()
      ..writeln(
        '  factory AppThemeData.light() => AppThemeData.byId(${_quote(project.lightTheme.id)});',
      )
      ..writeln(
        '  factory AppThemeData.dark() => AppThemeData.byId(${_quote(project.darkTheme.id)});',
      )
      ..writeln()
      ..writeln('  factory AppThemeData.byId(String id) {')
      ..writeln('    switch (id) {');

    for (final theme in project.themes) {
      buffer
        ..writeln('      case ${_quote(theme.id)}:')
        ..writeln('        return const AppThemeData(')
        ..writeln('          id: ${_quote(theme.id)},')
        ..writeln(
          '          brightness: Brightness.${theme.brightness == 'dark' ? 'dark' : 'light'},',
        )
        ..writeln('          colors: ${_renderColorsInstance(theme.colors)},')
        ..writeln(
          '          typography: ${_renderTypographyInstance(theme.typography)},',
        )
        ..writeln(
          '          spacing: ${_renderNumericInstance('AppSpacing', theme.spacing)},',
        )
        ..writeln(
          '          radii: ${_renderNumericInstance('AppRadii', theme.radii)},',
        )
        ..writeln(
          '          sizes: ${_renderNumericInstance('AppSizes', theme.sizes)},',
        )
        ..writeln(
          '          durations: ${_renderNumericInstance('AppDurations', theme.durations)},',
        )
        ..writeln(
          '          breakpoints: ${_renderNumericInstance('AppBreakpoints', theme.breakpoints)},',
        )
        ..writeln('          shadows: ${_renderShadowInstance(theme.shadows)},')
        ..write(
          hasComponentThemes
              ? '          components: ${_renderAppComponentThemesInstance(project.componentThemes!, baseTheme: project.lightTheme, theme: theme)},\n'
              : '',
        )
        ..writeln('        );');
    }

    buffer
      ..writeln('    }')
      ..writeln()
      ..writeln(
        "    throw ArgumentError.value(id, 'id', 'Unknown generated theme id.');",
      )
      ..writeln('  }')
      ..writeln()
      ..writeln(
        '  TextStyle get defaultTextStyle => typography.$defaultBodyStyle;',
      )
      ..writeln('}');

    return buffer.toString();
  }

  String _renderAppThemeMode() {
    return '''
enum AppThemeMode { light, dark, system }
''';
  }

  String _renderAppComponentThemes() {
    return '''
import 'components/app_button_theme.dart';

class AppComponentThemes {
  const AppComponentThemes({required this.button});

  final AppButtonTheme button;
}
''';
  }

  String _renderAppButtonTheme() {
    return '''
import 'package:flutter/widgets.dart';

class AppButtonTheme {
  const AppButtonTheme({
    required this.defaultVariant,
    required this.variants,
  });

  final String defaultVariant;
  final Map<String, AppButtonVariantStyle> variants;

  AppButtonVariantStyle variant([String? id]) {
    final resolvedId = id ?? defaultVariant;
    final variant = variants[resolvedId];
    if (variant == null) {
      throw ArgumentError.value(resolvedId, 'id', 'Unknown button variant.');
    }
    return variant;
  }
}

class AppButtonVariantStyle {
  const AppButtonVariantStyle({
    required this.textStyle,
    required this.radius,
    required this.paddingX,
    required this.paddingY,
    required this.minHeight,
    required this.states,
  });

  final TextStyle textStyle;
  final double radius;
  final double paddingX;
  final double paddingY;
  final double minHeight;
  final Map<String, AppButtonStateStyle> states;

  AppButtonStateStyle state(String id) {
    return states[id] ?? states['default']!;
  }
}

class AppButtonStateStyle {
  const AppButtonStateStyle({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}
''';
  }

  String _renderAppButton(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile = '$outputDirectory/components/buttons/app_button.dart';

    return '''
import 'package:flutter/widgets.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_context.dart')}';

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant,
    this.loading = false,
    this.autofocus = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? variant;
  final bool loading;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _canPress => widget.onPressed != null && !widget.loading;

  String get _stateId {
    if (widget.loading) {
      return 'loading';
    }
    if (!_canPress) {
      return 'disabled';
    }
    if (_pressed) {
      return 'pressed';
    }
    if (_focused) {
      return 'focused';
    }
    if (_hovered) {
      return 'hover';
    }
    return 'default';
  }

  @override
  void didUpdateWidget(covariant AppButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_canPress && _pressed) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final buttonTheme = appTheme.components.button;
    final variant = buttonTheme.variant(widget.variant);
    final state = variant.state(_stateId);
    final duration = Duration(milliseconds: appTheme.durations.fast.round());

    return Semantics(
      button: true,
      enabled: _canPress,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: _canPress,
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
        onShowFocusHighlight: (value) {
          setState(() {
            _focused = value;
          });
        },
        onShowHoverHighlight: (value) {
          setState(() {
            _hovered = value;
          });
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _canPress ? widget.onPressed : null,
          onTapDown: _canPress
              ? (_) {
                  setState(() {
                    _pressed = true;
                  });
                }
              : null,
          onTapUp: _canPress
              ? (_) {
                  setState(() {
                    _pressed = false;
                  });
                }
              : null,
          onTapCancel: _canPress
              ? () {
                  setState(() {
                    _pressed = false;
                  });
                }
              : null,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOut,
            constraints: BoxConstraints(minHeight: variant.minHeight),
            padding: EdgeInsets.symmetric(
              horizontal: variant.paddingX,
              vertical: variant.paddingY,
            ),
            decoration: BoxDecoration(
              color: state.background,
              borderRadius: BorderRadius.circular(variant.radius),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: Curves.easeOut,
                style: variant.textStyle.copyWith(color: state.foreground),
                child: _AppButtonContent(
                  label: widget.label,
                  loading: widget.loading,
                  foreground: state.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppButtonContent extends StatelessWidget {
  const _AppButtonContent({
    required this.label,
    required this.loading,
    required this.foreground,
  });

  final String label;
  final bool loading;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    if (!loading) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          key: const ValueKey<String>('app_button_loading_indicator'),
          width: 12,
          height: 12,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: foreground,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
''';
  }

  String _renderColorsInstance(Map<String, String> values) {
    final parts = values.entries
        .map(
          (entry) =>
              '${_toLowerCamel(entry.key)}: ${_colorLiteral(entry.value)}',
        )
        .join(', ');
    return 'AppColors($parts)';
  }

  String _renderTypographyInstance(Map<String, TextStyleToken> values) {
    final parts = values.entries
        .map(
          (entry) =>
              '${_toLowerCamel(entry.key)}: ${_textStyleLiteral(entry.value)}',
        )
        .join(', ');
    return 'AppTextStyles($parts)';
  }

  String _renderNumericInstance(String className, Map<String, double> values) {
    final parts = values.entries
        .map(
          (entry) =>
              '${_toLowerCamel(entry.key)}: ${_doubleLiteral(entry.value)}',
        )
        .join(', ');
    return '$className($parts)';
  }

  String _renderShadowInstance(Map<String, ShadowToken> values) {
    final parts = values.entries
        .map(
          (entry) =>
              '${_toLowerCamel(entry.key)}: ${_boxShadowLiteral(entry.value)}',
        )
        .join(', ');
    return 'AppShadows($parts)';
  }

  String _renderAppComponentThemesInstance(
    AppComponentThemesDefinition componentThemes, {
    required ResolvedThemeDefinition baseTheme,
    required ResolvedThemeDefinition theme,
  }) {
    return 'AppComponentThemes(button: ${_renderButtonThemeInstance(componentThemes.button, baseTheme: baseTheme, theme: theme)})';
  }

  String _renderButtonThemeInstance(
    ButtonThemeDefinition button, {
    required ResolvedThemeDefinition baseTheme,
    required ResolvedThemeDefinition theme,
  }) {
    final variants = button.variants.entries
        .map(
          (entry) =>
              '${_quote(entry.key)}: ${_renderButtonVariantInstance(entry.value, baseTheme: baseTheme, theme: theme)}',
        )
        .join(', ');

    return 'AppButtonTheme('
        'defaultVariant: ${_quote(button.defaultVariant)}, '
        'variants: <String, AppButtonVariantStyle>{$variants})';
  }

  String _renderButtonVariantInstance(
    ButtonVariantStyleDefinition variant, {
    required ResolvedThemeDefinition baseTheme,
    required ResolvedThemeDefinition theme,
  }) {
    final states = variant.states.entries
        .map(
          (entry) =>
              '${_quote(entry.key)}: ${_renderButtonStateInstance(entry.value, baseTheme: baseTheme, theme: theme)}',
        )
        .join(', ');

    return 'AppButtonVariantStyle('
        'textStyle: ${_textStyleLiteral(variant.textStyle)}, '
        'radius: ${_doubleLiteral(variant.radius)}, '
        'paddingX: ${_doubleLiteral(variant.paddingX)}, '
        'paddingY: ${_doubleLiteral(variant.paddingY)}, '
        'minHeight: ${_doubleLiteral(variant.minHeight)}, '
        'states: <String, AppButtonStateStyle>{$states})';
  }

  String _renderButtonStateInstance(
    ButtonStateStyleDefinition state, {
    required ResolvedThemeDefinition baseTheme,
    required ResolvedThemeDefinition theme,
  }) {
    return 'AppButtonStateStyle('
        'background: ${_colorLiteral(_resolveThemeColor(state.background, baseTheme: baseTheme, theme: theme))}, '
        'foreground: ${_colorLiteral(_resolveThemeColor(state.foreground, baseTheme: baseTheme, theme: theme))})';
  }

  String _resolveThemeColor(
    String color, {
    required ResolvedThemeDefinition baseTheme,
    required ResolvedThemeDefinition theme,
  }) {
    for (final entry in baseTheme.colors.entries) {
      if (_normalizeHexColor(entry.value) == _normalizeHexColor(color)) {
        return theme.colors[entry.key] ?? color;
      }
    }
    return color;
  }

  String _normalizeHexColor(String value) {
    return value.toUpperCase();
  }

  String _renderAppTheme() {
    return '''
import 'package:flutter/widgets.dart';

import 'app_theme_data.dart';

class AppTheme extends InheritedTheme {
  const AppTheme({super.key, required this.data, required super.child});

  final AppThemeData data;

  static AppThemeData of(BuildContext context) {
    final theme = maybeOf(context);
    assert(theme != null, 'AppTheme is missing in the widget tree.');
    return theme!.data;
  }

  static AppTheme? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppTheme>();
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return AppTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(covariant AppTheme oldWidget) {
    return data != oldWidget.data;
  }
}
''';
  }

  String _renderAppThemeContext() {
    return '''
import 'package:flutter/widgets.dart';

import 'app_theme.dart';
import 'app_theme_data.dart';

extension AppThemeContext on BuildContext {
  AppThemeData get appTheme => AppTheme.of(this);
}
''';
  }

  String _renderAppMaterialColorScheme(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/material/app_material_color_scheme.dart';

    return '''
import 'package:flutter/material.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';

class AppMaterialColorScheme {
  const AppMaterialColorScheme._();

  static ColorScheme fromAppTheme(AppThemeData theme) {
    final onPrimary = _onColor(theme.colors.primary, theme);

    return ColorScheme(
      brightness: theme.brightness,
      primary: theme.colors.primary,
      onPrimary: onPrimary,
      secondary: theme.colors.primary,
      onSecondary: onPrimary,
      error: theme.colors.primary,
      onError: onPrimary,
      surface: theme.colors.surface,
      onSurface: theme.colors.textPrimary,
    );
  }

  static Color _onColor(Color color, AppThemeData theme) {
    return color.computeLuminance() > 0.5
        ? theme.colors.textPrimary
        : theme.colors.background;
  }
}
''';
  }

  String _renderAppMaterialTextTheme(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/material/app_material_text_theme.dart';

    return '''
import 'package:flutter/material.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';

class AppMaterialTextTheme {
  const AppMaterialTextTheme._();

  static TextTheme fromAppTheme(AppThemeData theme) {
    final body = theme.defaultTextStyle.copyWith(
      color: theme.colors.textPrimary,
    );

    return TextTheme(
      displayLarge: body,
      headlineMedium: body,
      titleLarge: body,
      bodyLarge: body,
      bodyMedium: body,
      labelLarge: body,
    );
  }
}
''';
  }

  String _renderAppMaterialComponentThemes(
    ResolvedDesignSystemProject project,
  ) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/material/app_material_component_themes.dart';

    return '''
import 'package:flutter/material.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';

class AppMaterialComponentThemes {
  const AppMaterialComponentThemes._();

  static ThemeData applyTo(ThemeData base, AppThemeData theme) {
    return base.copyWith(
      canvasColor: theme.colors.background,
      cardColor: theme.colors.surface,
      disabledColor: theme.colors.textSecondary.withValues(alpha: 0.38),
      dividerColor: theme.colors.textSecondary.withValues(alpha: 0.24),
      scaffoldBackgroundColor: theme.colors.background,
    );
  }
}
''';
  }

  String _renderAppMaterialTheme(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/material/app_material_theme.dart';

    return '''
import 'package:flutter/material.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';
import 'app_material_color_scheme.dart';
import 'app_material_component_themes.dart';
import 'app_material_text_theme.dart';

class AppMaterialTheme {
  const AppMaterialTheme._();

  static ThemeData fromAppTheme(AppThemeData theme) {
    final base = ThemeData(
      colorScheme: AppMaterialColorScheme.fromAppTheme(theme),
      scaffoldBackgroundColor: theme.colors.background,
      textTheme: AppMaterialTextTheme.fromAppTheme(theme),
      useMaterial3: true,
    );

    return AppMaterialComponentThemes.applyTo(base, theme);
  }
}
''';
  }

  String _renderAppCupertinoTextTheme(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/cupertino/app_cupertino_text_theme.dart';

    return '''
import 'package:flutter/cupertino.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';

class AppCupertinoTextTheme {
  const AppCupertinoTextTheme._();

  static CupertinoTextThemeData fromAppTheme(AppThemeData theme) {
    final textStyle = theme.defaultTextStyle.copyWith(
      color: theme.colors.textPrimary,
    );

    return CupertinoTextThemeData(
      textStyle: textStyle,
      actionTextStyle: textStyle.copyWith(color: theme.colors.primary),
      navTitleTextStyle: textStyle,
    );
  }
}
''';
  }

  String _renderAppCupertinoTheme(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile =
        '$outputDirectory/theme/cupertino/app_cupertino_theme.dart';

    return '''
import 'package:flutter/cupertino.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';
import 'app_cupertino_text_theme.dart';

class AppCupertinoTheme {
  const AppCupertinoTheme._();

  static CupertinoThemeData fromAppTheme(AppThemeData theme) {
    return CupertinoThemeData(
      brightness: theme.brightness,
      primaryColor: theme.colors.primary,
      scaffoldBackgroundColor: theme.colors.background,
      textTheme: AppCupertinoTextTheme.fromAppTheme(theme),
    );
  }
}
''';
  }

  String _renderDesignSystemApp(ResolvedDesignSystemProject project) {
    final outputDirectory = project.generator.outputDirectory;
    final currentFile = '$outputDirectory/app/design_system_app.dart';

    return '''
import 'package:flutter/widgets.dart';

import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme.dart')}';
import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_data.dart')}';
import '${_relativeImport(currentFile, '$outputDirectory/theme/app_theme_mode.dart')}';

class DesignSystemApp extends StatelessWidget {
  DesignSystemApp({
    super.key,
    this.title = ${_quote(project.manifest.name)},
    AppThemeData? theme,
    AppThemeData? darkTheme,
    this.themeMode = AppThemeMode.system,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute = '/',
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorKey,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.locale,
    this.supportedLocales = const <Locale>[Locale('en')],
    this.localizationsDelegates,
    this.debugShowCheckedModeBanner = false,
  }) : theme = theme ?? AppThemeData.light(),
       darkTheme = darkTheme ?? AppThemeData.dark();

  final String title;
  final AppThemeData theme;
  final AppThemeData darkTheme;
  final AppThemeMode themeMode;
  final Widget? home;
  final Map<String, WidgetBuilder> routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final RouteFactory? onUnknownRoute;
  final GlobalKey<NavigatorState>? navigatorKey;
  final List<NavigatorObserver> navigatorObservers;
  final TransitionBuilder? builder;
  final Locale? locale;
  final Iterable<Locale> supportedLocales;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = _resolveTheme();
    final hasNavigatorConfiguration =
        home != null ||
        routes.isNotEmpty ||
        onGenerateRoute != null ||
        onUnknownRoute != null;

    return WidgetsApp(
      title: title,
      color: resolvedTheme.colors.primary,
      textStyle: resolvedTheme.defaultTextStyle,
      home: home,
      routes: routes,
      initialRoute: hasNavigatorConfiguration ? initialRoute : null,
      onGenerateRoute: onGenerateRoute,
      onUnknownRoute: onUnknownRoute,
      navigatorKey: hasNavigatorConfiguration ? navigatorKey : null,
      navigatorObservers: hasNavigatorConfiguration
          ? navigatorObservers
          : const <NavigatorObserver>[],
      pageRouteBuilder: hasNavigatorConfiguration ? _pageRouteBuilder : null,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      builder: (context, child) {
        final themedChild = AppTheme(
          data: resolvedTheme,
          child: child ?? const SizedBox.shrink(),
        );

        if (builder == null) {
          return themedChild;
        }

        return builder!(context, themedChild);
      },
    );
  }

  AppThemeData _resolveTheme() {
    switch (themeMode) {
      case AppThemeMode.light:
        return theme;
      case AppThemeMode.dark:
        return darkTheme;
      case AppThemeMode.system:
        final brightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.dark ? darkTheme : theme;
    }
  }

  static PageRoute<T> _pageRouteBuilder<T>(
    RouteSettings settings,
    WidgetBuilder builder,
  ) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) {
        return builder(context);
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
    );
  }
}
''';
  }

  String _renderPreviewMain() {
    return '''
import 'package:flutter/widgets.dart';

import 'preview_app.dart';

void main() {
  runApp(const PreviewApp());
}
''';
  }

  String _renderPreviewApp(ResolvedDesignSystemProject project) {
    final previewTitle =
        project.preview?.title ?? '${project.manifest.name} Preview';

    return '''
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

import 'user_preview/preview_content.dart';

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  AppThemeMode _themeMode = AppThemeMode.light;

  void _setThemeMode(AppThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DesignSystemApp(
      title: ${_quote(previewTitle)},
      theme: AppThemeData.light(),
      darkTheme: AppThemeData.dark(),
      themeMode: _themeMode,
      home: PreviewContent(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}
''';
  }

  String _renderPreviewContentTemplate() {
    return '''
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

// Handwritten preview-код живет в этом файле. Generator создает его только если
// файла еще нет и дальше не перетирает изменения.
class PreviewContent extends StatelessWidget {
  const PreviewContent({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ColoredBox(
      color: theme.colors.background,
      child: const SizedBox.expand(),
    );
  }
}
''';
  }

  String _textStyleLiteral(TextStyleToken style) {
    final height = style.fontSize == 0
        ? 1.0
        : style.lineHeight / style.fontSize;
    return 'TextStyle('
        'fontFamily: ${_quote(style.fontFamily)}, '
        'fontSize: ${_doubleLiteral(style.fontSize)}, '
        'height: ${_doubleLiteral(height)}, '
        'fontWeight: ${_fontWeightLiteral(style.fontWeight)})';
  }

  String _boxShadowLiteral(ShadowToken shadow) {
    return 'BoxShadow('
        'color: ${_colorLiteral(shadow.color)}, '
        'offset: Offset(${_doubleLiteral(shadow.offsetX)}, ${_doubleLiteral(shadow.offsetY)}), '
        'blurRadius: ${_doubleLiteral(shadow.blur)})';
  }

  String _fontWeightLiteral(int weight) {
    final normalized = weight.clamp(100, 900);
    return 'FontWeight.w$normalized';
  }

  String _colorLiteral(String value) {
    final hex = value.substring(1).toUpperCase();
    if (hex.length == 6) {
      return 'Color(0xFF$hex)';
    }

    final rgb = hex.substring(0, 6);
    final alpha = hex.substring(6, 8);
    return 'Color(0x$alpha$rgb)';
  }

  String _doubleLiteral(double value) {
    if (value == value.roundToDouble()) {
      return '${value.toInt()}.0';
    }
    return value.toString();
  }

  String _toLowerCamel(String input) {
    final parts = input
        .split(RegExp(r'[^A-Za-z0-9]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return input;
    }
    final first = parts.first.toLowerCase();
    final rest = parts
        .skip(1)
        .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase());
    return '$first${rest.join()}';
  }

  String _quote(String value) {
    final escaped = value.replaceAll('\\', '\\\\').replaceAll("'", "\\'");
    return "'$escaped'";
  }

  String _withHeader(String content) {
    return '// Generated by design system generator. Do not edit manually.\n\n$content';
  }

  String _packagePath(String packageDirectory, String path) {
    return _joinPath(_normalizeRelativeDirectory(packageDirectory), path);
  }

  String _joinPath(String first, String second) {
    final normalizedFirst = _normalizeRelativeDirectory(first);
    final normalizedSecond = _normalizeRelativeDirectory(second);

    if (normalizedFirst.isEmpty || normalizedFirst == '.') {
      return normalizedSecond;
    }
    if (normalizedSecond.isEmpty || normalizedSecond == '.') {
      return normalizedFirst;
    }

    return '$normalizedFirst/$normalizedSecond';
  }

  String _normalizeRelativeDirectory(String? value) {
    if (value == null) {
      return '';
    }

    return value
        .replaceAll('\\', '/')
        .split('/')
        .where((segment) => segment.isNotEmpty && segment != '.')
        .join('/');
  }

  String _relativeImport(String fromPath, String toPath) {
    final fromSegments = fromPath.split('/');
    final toSegments = toPath.split('/');

    if (fromSegments.isNotEmpty) {
      fromSegments.removeLast();
    }

    while (fromSegments.isNotEmpty &&
        toSegments.isNotEmpty &&
        fromSegments.first == toSegments.first) {
      fromSegments.removeAt(0);
      toSegments.removeAt(0);
    }

    final prefix = List<String>.filled(fromSegments.length, '..');
    return [...prefix, ...toSegments].join('/');
  }

  String _pickKey(Iterable<String> keys, List<String> preferred) {
    final available = keys.toList();
    for (final candidate in preferred) {
      if (available.contains(candidate)) {
        return candidate;
      }
    }
    return available.first;
  }
}
