import 'dart:io';

import 'package:yaml/yaml.dart';

class ValidationIssue {
  const ValidationIssue({
    required this.filePath,
    required this.path,
    required this.message,
  });

  final String filePath;
  final String path;
  final String message;

  String format() {
    return '[$filePath] $path: $message';
  }
}

class ValidationReport {
  const ValidationReport(this.issues);

  final List<ValidationIssue> issues;

  bool get isSuccess => issues.isEmpty;

  String format() {
    if (isSuccess) {
      return 'Validation passed. Design system YAML is valid.';
    }

    final buffer = StringBuffer(
      'Validation failed with ${issues.length} issue(s):',
    );

    for (final issue in issues) {
      buffer.writeln();
      buffer.write('- ${issue.format()}');
    }

    return buffer.toString();
  }
}

class DesignSystemValidationException implements Exception {
  const DesignSystemValidationException(this.report);

  final ValidationReport report;

  @override
  String toString() => report.format();
}

class DesignSystemManifest {
  const DesignSystemManifest({
    required this.schemaVersion,
    required this.name,
    required this.id,
    required this.capabilities,
    required this.flutter,
    required this.imports,
  });

  final int schemaVersion;
  final String name;
  final String id;
  final DesignSystemCapabilities capabilities;
  final FlutterGenerationConfig flutter;
  final DesignSystemImports imports;
}

class DesignSystemCapabilities {
  const DesignSystemCapabilities({
    required this.foundations,
    required this.themes,
    required this.components,
    required this.preview,
  });

  final bool foundations;
  final bool themes;
  final bool components;
  final bool preview;
}

class FlutterGenerationConfig {
  const FlutterGenerationConfig({
    required this.packageName,
    required this.packageOutputDirectory,
    required this.outputDirectory,
    required this.generatePreviewApp,
  });

  final String packageName;
  final String packageOutputDirectory;
  final String outputDirectory;
  final bool generatePreviewApp;
}

class DesignSystemImports {
  const DesignSystemImports({
    required this.tokens,
    required this.themes,
    required this.components,
    required this.preview,
  });

  final List<String> tokens;
  final List<String> themes;
  final List<String> components;
  final List<String> preview;
}

class GeneratorConfig {
  const GeneratorConfig({
    required this.packageDirectory,
    required this.outputDirectory,
    required this.cleanBeforeGenerate,
    required this.generatedFiles,
    required this.validation,
  });

  final String packageDirectory;
  final String outputDirectory;
  final bool cleanBeforeGenerate;
  final GeneratedFilesConfig generatedFiles;
  final ValidationBehaviorConfig validation;
}

class GeneratedFilesConfig {
  const GeneratedFilesConfig({
    required this.app,
    required this.themeData,
    required this.themeProvider,
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radii,
    required this.shadows,
    required this.componentThemes,
    required this.previewApp,
  });

  final bool app;
  final bool themeData;
  final bool themeProvider;
  final bool colors;
  final bool typography;
  final bool spacing;
  final bool radii;
  final bool shadows;
  final bool componentThemes;
  final bool previewApp;
}

class ValidationBehaviorConfig {
  const ValidationBehaviorConfig({
    required this.failOnMissingToken,
    required this.failOnUnknownField,
  });

  final bool failOnMissingToken;
  final bool failOnUnknownField;
}

class PreviewConfig {
  const PreviewConfig({
    required this.title,
    required this.foundationsTitle,
    required this.foundationsDescription,
  });

  final String title;
  final String foundationsTitle;
  final String foundationsDescription;
}

class TextStyleToken {
  const TextStyleToken({
    required this.fontFamily,
    required this.fontSize,
    required this.lineHeight,
    required this.fontWeight,
  });

  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final int fontWeight;
}

class ShadowToken {
  const ShadowToken({
    required this.color,
    required this.offsetX,
    required this.offsetY,
    required this.blur,
  });

  final String color;
  final double offsetX;
  final double offsetY;
  final double blur;
}

class ButtonStateStyleDefinition {
  const ButtonStateStyleDefinition({
    required this.background,
    required this.foreground,
  });

  final String background;
  final String foreground;
}

class ButtonVariantStyleDefinition {
  const ButtonVariantStyleDefinition({
    required this.textStyle,
    required this.radius,
    required this.paddingX,
    required this.paddingY,
    required this.minHeight,
    required this.states,
  });

  final TextStyleToken textStyle;
  final double radius;
  final double paddingX;
  final double paddingY;
  final double minHeight;
  final Map<String, ButtonStateStyleDefinition> states;
}

class ButtonThemeDefinition {
  const ButtonThemeDefinition({
    required this.defaultVariant,
    required this.variants,
  });

  final String defaultVariant;
  final Map<String, ButtonVariantStyleDefinition> variants;
}

class AppComponentThemesDefinition {
  const AppComponentThemesDefinition({required this.button});

  final ButtonThemeDefinition button;
}

class ResolvedThemeDefinition {
  const ResolvedThemeDefinition({
    required this.id,
    required this.brightness,
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radii,
    required this.sizes,
    required this.durations,
    required this.breakpoints,
    required this.shadows,
  });

  final String id;
  final String brightness;
  final Map<String, String> colors;
  final Map<String, TextStyleToken> typography;
  final Map<String, double> spacing;
  final Map<String, double> radii;
  final Map<String, double> sizes;
  final Map<String, double> durations;
  final Map<String, double> breakpoints;
  final Map<String, ShadowToken> shadows;
}

class ResolvedDesignSystemProject {
  const ResolvedDesignSystemProject({
    required this.manifest,
    required this.generator,
    required this.preview,
    required this.paletteColors,
    required this.semanticColors,
    required this.typographyStyles,
    required this.spacingScale,
    required this.radiiScale,
    required this.sizeScale,
    required this.durationScale,
    required this.breakpointScale,
    required this.shadowScale,
    required this.componentThemes,
    required this.themes,
    required this.lightTheme,
    required this.darkTheme,
  });

  final DesignSystemManifest manifest;
  final GeneratorConfig generator;
  final PreviewConfig? preview;
  final Map<String, String> paletteColors;
  final Map<String, String> semanticColors;
  final Map<String, TextStyleToken> typographyStyles;
  final Map<String, double> spacingScale;
  final Map<String, double> radiiScale;
  final Map<String, double> sizeScale;
  final Map<String, double> durationScale;
  final Map<String, double> breakpointScale;
  final Map<String, ShadowToken> shadowScale;
  final AppComponentThemesDefinition? componentThemes;
  final List<ResolvedThemeDefinition> themes;
  final ResolvedThemeDefinition lightTheme;
  final ResolvedThemeDefinition darkTheme;
}

class DesignSystemProjectLoader {
  static const String _manifestPath = 'workspace/ds.yaml';
  static const String _generatorPath = 'workspace/generator.yaml';

  Future<ResolvedDesignSystemProject> loadProject(
    String projectRootPath, {
    void Function(String relativePath)? onFileCheckStart,
  }) async {
    final context = _LoadContext(projectRootPath);

    final dsRoot = await _loadYamlFile(
      context,
      _manifestPath,
      onFileCheckStart: onFileCheckStart,
    );
    final generatorRoot = await _loadYamlFile(
      context,
      _generatorPath,
      onFileCheckStart: onFileCheckStart,
    );

    if (dsRoot == null || generatorRoot == null) {
      throw DesignSystemValidationException(ValidationReport(context.issues));
    }

    final generator = _parseGeneratorConfig(
      context,
      generatorRoot,
      filePath: _generatorPath,
    );
    final manifest = _parseManifest(context, dsRoot, filePath: _manifestPath);

    _validateManifestConsistency(context, manifest, generator);

    final failOnUnknownField = generator.validation.failOnUnknownField;

    final tokenGraph = <String, Object?>{};
    final pathSources = <String, _SourceLocation>{};

    for (final importPath in manifest.imports.tokens) {
      final resolvedImportPath = _workspaceImportPath(importPath);
      final fileRoot = await _loadYamlFile(
        context,
        resolvedImportPath,
        onFileCheckStart: onFileCheckStart,
      );
      if (fileRoot == null) {
        continue;
      }
      _mergeTokenImport(
        context,
        tokenGraph: tokenGraph,
        pathSources: pathSources,
        importPath: resolvedImportPath,
        root: fileRoot,
        failOnUnknownField: failOnUnknownField,
      );
    }

    PreviewConfig? preview;
    if (manifest.capabilities.preview || manifest.flutter.generatePreviewApp) {
      preview = await _loadPreviewConfig(
        context,
        manifest: manifest,
        onFileCheckStart: onFileCheckStart,
        failOnUnknownField: failOnUnknownField,
      );
    }

    final resolver = _ReferenceResolver(
      graph: tokenGraph,
      pathSources: pathSources,
      context: context,
      failOnMissingToken: generator.validation.failOnMissingToken,
    );

    final paletteColors = _parsePaletteColors(
      context,
      resolver,
      tokenGraph,
      failOnUnknownField: failOnUnknownField,
    );
    final semanticColors = _parseSemanticColors(
      context,
      resolver,
      tokenGraph,
      failOnUnknownField: failOnUnknownField,
    );
    final typographyStyles = _parseTypographyStyles(
      context,
      resolver,
      tokenGraph,
      failOnUnknownField: failOnUnknownField,
    );
    final spacingScale = _parseScaleMap(
      context,
      resolver,
      tokenGraph,
      rootKey: 'spacing',
      mapKey: 'scale',
      expectedPath: 'spacing.scale',
      filePath: _namespaceFilePath(pathSources, 'spacing'),
      failOnUnknownField: failOnUnknownField,
    );
    final radiiScale = _parseScaleMap(
      context,
      resolver,
      tokenGraph,
      rootKey: 'radii',
      mapKey: 'scale',
      expectedPath: 'radii.scale',
      filePath: _namespaceFilePath(pathSources, 'radii'),
      failOnUnknownField: failOnUnknownField,
    );
    final sizeScale = _parseScaleMap(
      context,
      resolver,
      tokenGraph,
      rootKey: 'sizes',
      mapKey: 'scale',
      expectedPath: 'sizes.scale',
      filePath: _namespaceFilePath(pathSources, 'sizes'),
      failOnUnknownField: failOnUnknownField,
    );
    final durationScale = _parseScaleMap(
      context,
      resolver,
      tokenGraph,
      rootKey: 'durations',
      mapKey: 'scale',
      expectedPath: 'durations.scale',
      filePath: _namespaceFilePath(pathSources, 'durations'),
      failOnUnknownField: failOnUnknownField,
    );
    final breakpointScale = _parseScaleMap(
      context,
      resolver,
      tokenGraph,
      rootKey: 'breakpoints',
      mapKey: 'scale',
      expectedPath: 'breakpoints.scale',
      filePath: _namespaceFilePath(pathSources, 'breakpoints'),
      failOnUnknownField: failOnUnknownField,
    );
    final shadowScale = _parseShadowScale(
      context,
      resolver,
      tokenGraph,
      failOnUnknownField: failOnUnknownField,
    );

    final componentThemes = await _loadComponentThemes(
      context,
      manifest: manifest,
      resolver: resolver,
      onFileCheckStart: onFileCheckStart,
      failOnUnknownField: failOnUnknownField,
    );

    final themes = <ResolvedThemeDefinition>[];
    for (final themePath in manifest.imports.themes) {
      final resolvedThemePath = _workspaceImportPath(themePath);
      final root = await _loadYamlFile(
        context,
        resolvedThemePath,
        onFileCheckStart: onFileCheckStart,
      );
      if (root == null) {
        continue;
      }
      final theme = _parseTheme(
        context,
        resolver,
        root,
        filePath: resolvedThemePath,
        failOnUnknownField: failOnUnknownField,
      );
      if (theme != null) {
        themes.add(theme);
      }
    }

    _validateThemeParity(context, themes);

    final lightThemes = themes.where((theme) => theme.brightness == 'light');
    final darkThemes = themes.where((theme) => theme.brightness == 'dark');

    if (lightThemes.length != 1) {
      context.addIssue(
        _manifestPath,
        'imports.themes',
        'exactly one light theme is required, found ${lightThemes.length}',
      );
    }
    if (darkThemes.length != 1) {
      context.addIssue(
        _manifestPath,
        'imports.themes',
        'exactly one dark theme is required, found ${darkThemes.length}',
      );
    }

    if (context.issues.isNotEmpty) {
      throw DesignSystemValidationException(ValidationReport(context.issues));
    }

    return ResolvedDesignSystemProject(
      manifest: manifest,
      generator: generator,
      preview: preview,
      paletteColors: paletteColors,
      semanticColors: semanticColors,
      typographyStyles: typographyStyles,
      spacingScale: spacingScale,
      radiiScale: radiiScale,
      sizeScale: sizeScale,
      durationScale: durationScale,
      breakpointScale: breakpointScale,
      shadowScale: shadowScale,
      componentThemes: componentThemes,
      themes: themes,
      lightTheme: lightThemes.single,
      darkTheme: darkThemes.single,
    );
  }

  Future<YamlMap?> _loadYamlFile(
    _LoadContext context,
    String relativePath, {
    void Function(String relativePath)? onFileCheckStart,
  }) async {
    onFileCheckStart?.call(relativePath);
    final file = File(context.resolve(relativePath));

    if (!await file.exists()) {
      context.addIssue(relativePath, r'$', 'file does not exist');
      return null;
    }

    try {
      final content = await file.readAsString();
      final parsed = loadYaml(content);
      if (parsed is! YamlMap) {
        context.addIssue(relativePath, r'$', 'root YAML value must be a map');
        return null;
      }
      return parsed;
    } on YamlException catch (error) {
      final location = error.span == null
          ? r'$'
          : 'line ${error.span!.start.line + 1}, '
                'column ${error.span!.start.column + 1}';
      context.addIssue(
        relativePath,
        location,
        'invalid YAML syntax: ${error.message}',
      );
      return null;
    } on FileSystemException catch (error) {
      context.addIssue(
        relativePath,
        r'$',
        'failed to read file: ${error.message}',
      );
      return null;
    }
  }

  DesignSystemManifest _parseManifest(
    _LoadContext context,
    YamlMap root, {
    required String filePath,
  }) {
    final map = _asStringKeyMap(root);
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: r'$',
      map: map,
      allowedKeys: const {
        'schema_version',
        'design_system',
        'capabilities',
        'flutter',
        'imports',
      },
      enabled: true,
    );

    final schemaVersion = _expectInt(
      context,
      value: map['schema_version'],
      filePath: filePath,
      path: 'schema_version',
    );
    final designSystem = _expectMap(
      context,
      value: map['design_system'],
      filePath: filePath,
      path: 'design_system',
    );
    final capabilities = _expectMap(
      context,
      value: map['capabilities'],
      filePath: filePath,
      path: 'capabilities',
    );
    final flutter = _expectMap(
      context,
      value: map['flutter'],
      filePath: filePath,
      path: 'flutter',
    );
    final imports = _expectMap(
      context,
      value: map['imports'],
      filePath: filePath,
      path: 'imports',
    );

    if (schemaVersion == null ||
        designSystem == null ||
        capabilities == null ||
        flutter == null ||
        imports == null) {
      return const DesignSystemManifest(
        schemaVersion: 1,
        name: '',
        id: '',
        capabilities: DesignSystemCapabilities(
          foundations: true,
          themes: true,
          components: false,
          preview: false,
        ),
        flutter: FlutterGenerationConfig(
          packageName: '',
          packageOutputDirectory: '',
          outputDirectory: '',
          generatePreviewApp: false,
        ),
        imports: DesignSystemImports(
          tokens: [],
          themes: [],
          components: [],
          preview: [],
        ),
      );
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'design_system',
      map: designSystem,
      allowedKeys: const {'name', 'id'},
      enabled: true,
    );
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'capabilities',
      map: capabilities,
      allowedKeys: const {'foundations', 'themes', 'components', 'preview'},
      enabled: true,
    );
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'flutter',
      map: flutter,
      allowedKeys: const {
        'package_name',
        'package_output_directory',
        'output_directory',
        'generate_preview_app',
      },
      enabled: true,
    );
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'imports',
      map: imports,
      allowedKeys: const {'tokens', 'themes', 'components', 'preview'},
      enabled: true,
    );

    return DesignSystemManifest(
      schemaVersion: schemaVersion,
      name:
          _expectString(
            context,
            value: designSystem['name'],
            filePath: filePath,
            path: 'design_system.name',
          ) ??
          '',
      id:
          _expectString(
            context,
            value: designSystem['id'],
            filePath: filePath,
            path: 'design_system.id',
          ) ??
          '',
      capabilities: DesignSystemCapabilities(
        foundations:
            _expectBool(
              context,
              value: capabilities['foundations'],
              filePath: filePath,
              path: 'capabilities.foundations',
            ) ??
            false,
        themes:
            _expectBool(
              context,
              value: capabilities['themes'],
              filePath: filePath,
              path: 'capabilities.themes',
            ) ??
            false,
        components:
            _expectBool(
              context,
              value: capabilities['components'],
              filePath: filePath,
              path: 'capabilities.components',
            ) ??
            false,
        preview:
            _expectBool(
              context,
              value: capabilities['preview'],
              filePath: filePath,
              path: 'capabilities.preview',
            ) ??
            false,
      ),
      flutter: FlutterGenerationConfig(
        packageName:
            _expectString(
              context,
              value: flutter['package_name'],
              filePath: filePath,
              path: 'flutter.package_name',
            ) ??
            '',
        packageOutputDirectory:
            _expectString(
              context,
              value: flutter['package_output_directory'],
              filePath: filePath,
              path: 'flutter.package_output_directory',
            ) ??
            '',
        outputDirectory:
            _expectString(
              context,
              value: flutter['output_directory'],
              filePath: filePath,
              path: 'flutter.output_directory',
            ) ??
            '',
        generatePreviewApp:
            _expectBool(
              context,
              value: flutter['generate_preview_app'],
              filePath: filePath,
              path: 'flutter.generate_preview_app',
            ) ??
            false,
      ),
      imports: DesignSystemImports(
        tokens: _expectStringList(
          context,
          value: imports['tokens'],
          filePath: filePath,
          path: 'imports.tokens',
        ),
        themes: _expectStringList(
          context,
          value: imports['themes'],
          filePath: filePath,
          path: 'imports.themes',
        ),
        components: imports.containsKey('components')
            ? _expectStringList(
                context,
                value: imports['components'],
                filePath: filePath,
                path: 'imports.components',
                allowEmpty: true,
              )
            : const [],
        preview: _expectStringList(
          context,
          value: imports['preview'],
          filePath: filePath,
          path: 'imports.preview',
          allowEmpty: true,
        ),
      ),
    );
  }

  GeneratorConfig _parseGeneratorConfig(
    _LoadContext context,
    YamlMap root, {
    required String filePath,
  }) {
    final map = _asStringKeyMap(root);
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: r'$',
      map: map,
      allowedKeys: const {'generator'},
      enabled: true,
    );

    final generator = _expectMap(
      context,
      value: map['generator'],
      filePath: filePath,
      path: 'generator',
    );
    if (generator == null) {
      return const GeneratorConfig(
        packageDirectory: '',
        outputDirectory: '',
        cleanBeforeGenerate: true,
        generatedFiles: GeneratedFilesConfig(
          app: true,
          themeData: true,
          themeProvider: true,
          colors: true,
          typography: true,
          spacing: true,
          radii: true,
          shadows: true,
          componentThemes: false,
          previewApp: true,
        ),
        validation: ValidationBehaviorConfig(
          failOnMissingToken: true,
          failOnUnknownField: true,
        ),
      );
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'generator',
      map: generator,
      allowedKeys: const {'output', 'generated_files', 'validation'},
      enabled: true,
    );

    final output = _expectMap(
      context,
      value: generator['output'],
      filePath: filePath,
      path: 'generator.output',
    );
    final generatedFiles = _expectMap(
      context,
      value: generator['generated_files'],
      filePath: filePath,
      path: 'generator.generated_files',
    );
    final validation = _expectMap(
      context,
      value: generator['validation'],
      filePath: filePath,
      path: 'generator.validation',
    );

    if (output == null || generatedFiles == null || validation == null) {
      return const GeneratorConfig(
        packageDirectory: '',
        outputDirectory: '',
        cleanBeforeGenerate: true,
        generatedFiles: GeneratedFilesConfig(
          app: true,
          themeData: true,
          themeProvider: true,
          colors: true,
          typography: true,
          spacing: true,
          radii: true,
          shadows: true,
          componentThemes: false,
          previewApp: true,
        ),
        validation: ValidationBehaviorConfig(
          failOnMissingToken: true,
          failOnUnknownField: true,
        ),
      );
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'generator.output',
      map: output,
      allowedKeys: const {
        'package_directory',
        'directory',
        'clean_before_generate',
      },
      enabled: true,
    );
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'generator.generated_files',
      map: generatedFiles,
      allowedKeys: const {
        'app',
        'theme_data',
        'theme_provider',
        'colors',
        'typography',
        'spacing',
        'radii',
        'sizes',
        'durations',
        'breakpoints',
        'shadows',
        'component_themes',
        'preview_app',
      },
      enabled: true,
    );
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'generator.validation',
      map: validation,
      allowedKeys: const {'fail_on_missing_token', 'fail_on_unknown_field'},
      enabled: true,
    );

    return GeneratorConfig(
      packageDirectory:
          _expectString(
            context,
            value: output['package_directory'],
            filePath: filePath,
            path: 'generator.output.package_directory',
          ) ??
          '',
      outputDirectory:
          _expectString(
            context,
            value: output['directory'],
            filePath: filePath,
            path: 'generator.output.directory',
          ) ??
          '',
      cleanBeforeGenerate:
          _expectBool(
            context,
            value: output['clean_before_generate'],
            filePath: filePath,
            path: 'generator.output.clean_before_generate',
          ) ??
          true,
      generatedFiles: GeneratedFilesConfig(
        app:
            _expectBool(
              context,
              value: generatedFiles['app'],
              filePath: filePath,
              path: 'generator.generated_files.app',
            ) ??
            true,
        themeData:
            _expectBool(
              context,
              value: generatedFiles['theme_data'],
              filePath: filePath,
              path: 'generator.generated_files.theme_data',
            ) ??
            true,
        themeProvider:
            _expectBool(
              context,
              value: generatedFiles['theme_provider'],
              filePath: filePath,
              path: 'generator.generated_files.theme_provider',
            ) ??
            true,
        colors:
            _expectBool(
              context,
              value: generatedFiles['colors'],
              filePath: filePath,
              path: 'generator.generated_files.colors',
            ) ??
            true,
        typography:
            _expectBool(
              context,
              value: generatedFiles['typography'],
              filePath: filePath,
              path: 'generator.generated_files.typography',
            ) ??
            true,
        spacing:
            _expectBool(
              context,
              value: generatedFiles['spacing'],
              filePath: filePath,
              path: 'generator.generated_files.spacing',
            ) ??
            true,
        radii:
            _expectBool(
              context,
              value: generatedFiles['radii'],
              filePath: filePath,
              path: 'generator.generated_files.radii',
            ) ??
            true,
        shadows:
            _expectBool(
              context,
              value: generatedFiles['shadows'],
              filePath: filePath,
              path: 'generator.generated_files.shadows',
            ) ??
            true,
        componentThemes:
            _expectBool(
              context,
              value: generatedFiles['component_themes'],
              filePath: filePath,
              path: 'generator.generated_files.component_themes',
            ) ??
            false,
        previewApp:
            _expectBool(
              context,
              value: generatedFiles['preview_app'],
              filePath: filePath,
              path: 'generator.generated_files.preview_app',
            ) ??
            true,
      ),
      validation: ValidationBehaviorConfig(
        failOnMissingToken:
            _expectBool(
              context,
              value: validation['fail_on_missing_token'],
              filePath: filePath,
              path: 'generator.validation.fail_on_missing_token',
            ) ??
            true,
        failOnUnknownField:
            _expectBool(
              context,
              value: validation['fail_on_unknown_field'],
              filePath: filePath,
              path: 'generator.validation.fail_on_unknown_field',
            ) ??
            true,
      ),
    );
  }

  void _validateManifestConsistency(
    _LoadContext context,
    DesignSystemManifest manifest,
    GeneratorConfig generator,
  ) {
    if (manifest.schemaVersion != 1) {
      context.addIssue(
        _manifestPath,
        'schema_version',
        'only schema_version: 1 is supported',
      );
    }

    if (!manifest.capabilities.foundations) {
      context.addIssue(
        _manifestPath,
        'capabilities.foundations',
        'foundations must be enabled in the current generator',
      );
    }
    if (!manifest.capabilities.themes) {
      context.addIssue(
        _manifestPath,
        'capabilities.themes',
        'themes must be enabled in the current generator',
      );
    }
    if (generator.generatedFiles.componentThemes &&
        !manifest.capabilities.components) {
      context.addIssue(
        _manifestPath,
        'capabilities.components',
        'components capability must be enabled when component theme generation is enabled',
      );
    }
    if (manifest.flutter.outputDirectory != generator.outputDirectory) {
      context.addIssue(
        _generatorPath,
        'generator.output.directory',
        'must match workspace/ds.yaml flutter.output_directory',
      );
    }
    if (manifest.flutter.packageOutputDirectory != generator.packageDirectory) {
      context.addIssue(
        _generatorPath,
        'generator.output.package_directory',
        'must match workspace/ds.yaml flutter.package_output_directory',
      );
    }
    if (manifest.imports.tokens.isEmpty) {
      context.addIssue(
        _manifestPath,
        'imports.tokens',
        'at least one token import is required',
      );
    }
    if (manifest.imports.themes.isEmpty) {
      context.addIssue(
        _manifestPath,
        'imports.themes',
        'at least one theme import is required',
      );
    }
    if (manifest.capabilities.components &&
        manifest.imports.components.isEmpty) {
      context.addIssue(
        _manifestPath,
        'imports.components',
        'at least one component import is required when components are enabled',
      );
    }
    if (manifest.capabilities.preview &&
        manifest.imports.preview.isEmpty &&
        manifest.flutter.generatePreviewApp) {
      context.addIssue(
        _manifestPath,
        'imports.preview',
        'preview imports are required when preview generation is enabled',
      );
    }
    if (!manifest.capabilities.preview &&
        (manifest.flutter.generatePreviewApp ||
            generator.generatedFiles.previewApp)) {
      context.addIssue(
        _manifestPath,
        'capabilities.preview',
        'preview capability must be enabled when preview app generation is enabled',
      );
    }
  }

  Future<PreviewConfig?> _loadPreviewConfig(
    _LoadContext context, {
    required DesignSystemManifest manifest,
    required void Function(String relativePath)? onFileCheckStart,
    required bool failOnUnknownField,
  }) async {
    if (manifest.imports.preview.isEmpty) {
      return const PreviewConfig(
        title: 'Design System Preview',
        foundationsTitle: 'Foundations',
        foundationsDescription:
            'Generated preview of colors, typography, spacing, radii and shadows.',
      );
    }

    final previewPath = _workspaceImportPath(manifest.imports.preview.first);
    final root = await _loadYamlFile(
      context,
      previewPath,
      onFileCheckStart: onFileCheckStart,
    );
    if (root == null) {
      return null;
    }

    final map = _asStringKeyMap(root);
    _validateKnownKeys(
      context,
      filePath: previewPath,
      path: r'$',
      map: map,
      allowedKeys: const {'preview'},
      enabled: failOnUnknownField,
    );

    final preview = _expectMap(
      context,
      value: map['preview'],
      filePath: previewPath,
      path: 'preview',
    );
    if (preview == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: previewPath,
      path: 'preview',
      map: preview,
      allowedKeys: const {'title', 'foundations'},
      enabled: failOnUnknownField,
    );

    final foundations = _expectMap(
      context,
      value: preview['foundations'],
      filePath: previewPath,
      path: 'preview.foundations',
    );
    if (foundations == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: previewPath,
      path: 'preview.foundations',
      map: foundations,
      allowedKeys: const {'title', 'description'},
      enabled: failOnUnknownField,
    );

    return PreviewConfig(
      title:
          _expectString(
            context,
            value: preview['title'],
            filePath: previewPath,
            path: 'preview.title',
          ) ??
          'Design System Preview',
      foundationsTitle:
          _expectString(
            context,
            value: foundations['title'],
            filePath: previewPath,
            path: 'preview.foundations.title',
          ) ??
          'Foundations',
      foundationsDescription:
          _expectString(
            context,
            value: foundations['description'],
            filePath: previewPath,
            path: 'preview.foundations.description',
          ) ??
          'Generated preview of colors, typography, spacing, radii and shadows.',
    );
  }

  void _mergeTokenImport(
    _LoadContext context, {
    required Map<String, Object?> tokenGraph,
    required Map<String, _SourceLocation> pathSources,
    required String importPath,
    required YamlMap root,
    required bool failOnUnknownField,
  }) {
    final plainRoot = _asStringKeyMap(root);
    if (plainRoot.length != 1) {
      context.addIssue(
        importPath,
        r'$',
        'each token file must expose exactly one root namespace',
      );
      return;
    }

    final namespace = plainRoot.keys.single;
    if (tokenGraph.containsKey(namespace)) {
      context.addIssue(
        importPath,
        namespace,
        'duplicate token namespace "$namespace" across imports',
      );
      return;
    }

    switch (namespace) {
      case 'colors':
        _validateColorTokenShape(
          context,
          importPath: importPath,
          root: plainRoot[namespace],
          failOnUnknownField: failOnUnknownField,
        );
        break;
      case 'typography':
        _validateTypographyTokenShape(
          context,
          importPath: importPath,
          root: plainRoot[namespace],
          failOnUnknownField: failOnUnknownField,
        );
        break;
      case 'spacing':
      case 'radii':
      case 'sizes':
      case 'durations':
      case 'breakpoints':
        _validateNumericScaleShape(
          context,
          importPath: importPath,
          namespace: namespace,
          root: plainRoot[namespace],
          failOnUnknownField: failOnUnknownField,
        );
        break;
      case 'shadows':
        _validateShadowScaleShape(
          context,
          importPath: importPath,
          root: plainRoot[namespace],
          failOnUnknownField: failOnUnknownField,
        );
        break;
      default:
        context.addIssue(
          importPath,
          namespace,
          'unsupported token namespace "$namespace"',
        );
        break;
    }

    tokenGraph[namespace] = plainRoot[namespace];
    _indexSourcePaths(
      value: plainRoot[namespace],
      path: namespace,
      filePath: importPath,
      pathSources: pathSources,
    );
  }

  void _validateColorTokenShape(
    _LoadContext context, {
    required String importPath,
    required Object? root,
    required bool failOnUnknownField,
  }) {
    final colors = _expectMap(
      context,
      value: root,
      filePath: importPath,
      path: 'colors',
    );
    if (colors == null) {
      return;
    }

    _validateKnownKeys(
      context,
      filePath: importPath,
      path: 'colors',
      map: colors,
      allowedKeys: const {'palette', 'semantic'},
      enabled: failOnUnknownField,
    );

    final palette = _expectMap(
      context,
      value: colors['palette'],
      filePath: importPath,
      path: 'colors.palette',
    );
    final semantic = _expectMap(
      context,
      value: colors['semantic'],
      filePath: importPath,
      path: 'colors.semantic',
    );

    if (palette != null) {
      _validateColorMap(
        context,
        filePath: importPath,
        path: 'colors.palette',
        map: palette,
      );
    }
    if (semantic != null) {
      for (final entry in semantic.entries) {
        if (entry.key.isEmpty) {
          continue;
        }
        if (!_isScalarOrReference(entry.value)) {
          context.addIssue(
            importPath,
            'colors.semantic.${entry.key}',
            'semantic color must be a color string or a token reference',
          );
        }
      }
    }
  }

  void _validateColorMap(
    _LoadContext context, {
    required String filePath,
    required String path,
    required Map<String, Object?> map,
  }) {
    for (final entry in map.entries) {
      final childPath = '$path.${entry.key}';
      final value = entry.value;
      if (value is Map<String, Object?>) {
        _validateColorMap(
          context,
          filePath: filePath,
          path: childPath,
          map: value,
        );
      } else if (!_isScalarOrReference(value)) {
        context.addIssue(
          filePath,
          childPath,
          'color token must be a color string or a token reference',
        );
      }
    }
  }

  void _validateTypographyTokenShape(
    _LoadContext context, {
    required String importPath,
    required Object? root,
    required bool failOnUnknownField,
  }) {
    final typography = _expectMap(
      context,
      value: root,
      filePath: importPath,
      path: 'typography',
    );
    if (typography == null) {
      return;
    }

    _validateKnownKeys(
      context,
      filePath: importPath,
      path: 'typography',
      map: typography,
      allowedKeys: const {'font_families', 'weights', 'styles'},
      enabled: failOnUnknownField,
    );

    final fontFamilies = _expectMap(
      context,
      value: typography['font_families'],
      filePath: importPath,
      path: 'typography.font_families',
    );
    final weights = _expectMap(
      context,
      value: typography['weights'],
      filePath: importPath,
      path: 'typography.weights',
    );
    final styles = _expectMap(
      context,
      value: typography['styles'],
      filePath: importPath,
      path: 'typography.styles',
    );

    if (fontFamilies != null) {
      for (final entry in fontFamilies.entries) {
        if (!_isScalarOrReference(entry.value)) {
          context.addIssue(
            importPath,
            'typography.font_families.${entry.key}',
            'font family must be a string or a token reference',
          );
        }
      }
    }
    if (weights != null) {
      for (final entry in weights.entries) {
        if (!_isScalarOrReference(entry.value)) {
          context.addIssue(
            importPath,
            'typography.weights.${entry.key}',
            'font weight must be an integer or a token reference',
          );
        }
      }
    }
    if (styles != null) {
      for (final entry in styles.entries) {
        final stylePath = 'typography.styles.${entry.key}';
        final style = _expectMap(
          context,
          value: entry.value,
          filePath: importPath,
          path: stylePath,
        );
        if (style == null) {
          continue;
        }
        _validateKnownKeys(
          context,
          filePath: importPath,
          path: stylePath,
          map: style,
          allowedKeys: const {
            'font_family',
            'font_size',
            'line_height',
            'font_weight',
          },
          enabled: failOnUnknownField,
        );
      }
    }
  }

  void _validateNumericScaleShape(
    _LoadContext context, {
    required String importPath,
    required String namespace,
    required Object? root,
    required bool failOnUnknownField,
  }) {
    final map = _expectMap(
      context,
      value: root,
      filePath: importPath,
      path: namespace,
    );
    if (map == null) {
      return;
    }

    _validateKnownKeys(
      context,
      filePath: importPath,
      path: namespace,
      map: map,
      allowedKeys: const {'scale'},
      enabled: failOnUnknownField,
    );
  }

  void _validateShadowScaleShape(
    _LoadContext context, {
    required String importPath,
    required Object? root,
    required bool failOnUnknownField,
  }) {
    final shadows = _expectMap(
      context,
      value: root,
      filePath: importPath,
      path: 'shadows',
    );
    if (shadows == null) {
      return;
    }

    _validateKnownKeys(
      context,
      filePath: importPath,
      path: 'shadows',
      map: shadows,
      allowedKeys: const {'scale'},
      enabled: failOnUnknownField,
    );

    final scale = _expectMap(
      context,
      value: shadows['scale'],
      filePath: importPath,
      path: 'shadows.scale',
    );
    if (scale == null) {
      return;
    }

    for (final entry in scale.entries) {
      final shadowPath = 'shadows.scale.${entry.key}';
      final shadow = _expectMap(
        context,
        value: entry.value,
        filePath: importPath,
        path: shadowPath,
      );
      if (shadow == null) {
        continue;
      }
      _validateKnownKeys(
        context,
        filePath: importPath,
        path: shadowPath,
        map: shadow,
        allowedKeys: const {'color', 'offset_x', 'offset_y', 'blur'},
        enabled: failOnUnknownField,
      );
    }
  }

  Map<String, String> _parsePaletteColors(
    _LoadContext context,
    _ReferenceResolver resolver,
    Map<String, Object?> tokenGraph, {
    required bool failOnUnknownField,
  }) {
    final colors = _expectMap(
      context,
      value: tokenGraph['colors'],
      filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
      path: 'colors',
    );
    final palette = colors == null
        ? null
        : _expectMap(
            context,
            value: colors['palette'],
            filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
            path: 'colors.palette',
          );
    final result = <String, String>{};
    if (palette == null) {
      return result;
    }

    _collectResolvedColors(
      context,
      resolver,
      filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
      path: 'colors.palette',
      map: palette,
      output: result,
    );
    return result;
  }

  Map<String, String> _parseSemanticColors(
    _LoadContext context,
    _ReferenceResolver resolver,
    Map<String, Object?> tokenGraph, {
    required bool failOnUnknownField,
  }) {
    final colors = _expectMap(
      context,
      value: tokenGraph['colors'],
      filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
      path: 'colors',
    );
    final semantic = colors == null
        ? null
        : _expectMap(
            context,
            value: colors['semantic'],
            filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
            path: 'colors.semantic',
          );
    final result = <String, String>{};
    if (semantic == null) {
      return result;
    }

    for (final entry in semantic.entries) {
      final color = _resolveColorString(
        context,
        resolver,
        value: entry.value,
        filePath: _namespaceFilePath(resolver.pathSources, 'colors'),
        path: 'colors.semantic.${entry.key}',
      );
      if (color != null) {
        result[entry.key] = color;
      }
    }
    return result;
  }

  void _collectResolvedColors(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required String filePath,
    required String path,
    required Map<String, Object?> map,
    required Map<String, String> output,
  }) {
    for (final entry in map.entries) {
      final childPath = '$path.${entry.key}';
      final value = entry.value;
      if (value is Map<String, Object?>) {
        _collectResolvedColors(
          context,
          resolver,
          filePath: filePath,
          path: childPath,
          map: value,
          output: output,
        );
        continue;
      }
      final color = _resolveColorString(
        context,
        resolver,
        value: value,
        filePath: filePath,
        path: childPath,
      );
      if (color != null) {
        output[childPath.replaceFirst('colors.palette.', '')] = color;
      }
    }
  }

  Map<String, TextStyleToken> _parseTypographyStyles(
    _LoadContext context,
    _ReferenceResolver resolver,
    Map<String, Object?> tokenGraph, {
    required bool failOnUnknownField,
  }) {
    final typography = _expectMap(
      context,
      value: tokenGraph['typography'],
      filePath: _namespaceFilePath(resolver.pathSources, 'typography'),
      path: 'typography',
    );
    if (typography == null) {
      return const {};
    }

    _validateKnownKeys(
      context,
      filePath: _namespaceFilePath(resolver.pathSources, 'typography'),
      path: 'typography',
      map: typography,
      allowedKeys: const {'font_families', 'weights', 'styles'},
      enabled: failOnUnknownField,
    );

    final styles = _expectMap(
      context,
      value: typography['styles'],
      filePath: _namespaceFilePath(resolver.pathSources, 'typography'),
      path: 'typography.styles',
    );
    final result = <String, TextStyleToken>{};
    if (styles == null) {
      return result;
    }

    for (final entry in styles.entries) {
      final style = _resolveTextStyleToken(
        context,
        resolver,
        value: entry.value,
        filePath: _namespaceFilePath(resolver.pathSources, 'typography'),
        path: 'typography.styles.${entry.key}',
      );
      if (style != null) {
        result[entry.key] = style;
      }
    }
    return result;
  }

  Map<String, double> _parseScaleMap(
    _LoadContext context,
    _ReferenceResolver resolver,
    Map<String, Object?> tokenGraph, {
    required String rootKey,
    required String mapKey,
    required String expectedPath,
    required String filePath,
    required bool failOnUnknownField,
  }) {
    final root = _expectMap(
      context,
      value: tokenGraph[rootKey],
      filePath: filePath,
      path: rootKey,
    );
    final scale = root == null
        ? null
        : _expectMap(
            context,
            value: root[mapKey],
            filePath: filePath,
            path: expectedPath,
          );
    final result = <String, double>{};
    if (scale == null) {
      return result;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: rootKey,
      map: root!,
      allowedKeys: const {'scale'},
      enabled: failOnUnknownField,
    );

    for (final entry in scale.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: '$expectedPath.${entry.key}',
      );
      if (value != null) {
        result[entry.key] = value;
      }
    }
    return result;
  }

  Map<String, ShadowToken> _parseShadowScale(
    _LoadContext context,
    _ReferenceResolver resolver,
    Map<String, Object?> tokenGraph, {
    required bool failOnUnknownField,
  }) {
    final filePath = _namespaceFilePath(resolver.pathSources, 'shadows');
    final shadows = _expectMap(
      context,
      value: tokenGraph['shadows'],
      filePath: filePath,
      path: 'shadows',
    );
    final scale = shadows == null
        ? null
        : _expectMap(
            context,
            value: shadows['scale'],
            filePath: filePath,
            path: 'shadows.scale',
          );
    final result = <String, ShadowToken>{};
    if (scale == null) {
      return result;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'shadows',
      map: shadows!,
      allowedKeys: const {'scale'},
      enabled: failOnUnknownField,
    );

    for (final entry in scale.entries) {
      final shadow = _resolveShadowToken(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'shadows.scale.${entry.key}',
      );
      if (shadow != null) {
        result[entry.key] = shadow;
      }
    }
    return result;
  }

  Future<AppComponentThemesDefinition?> _loadComponentThemes(
    _LoadContext context, {
    required DesignSystemManifest manifest,
    required _ReferenceResolver resolver,
    required void Function(String relativePath)? onFileCheckStart,
    required bool failOnUnknownField,
  }) async {
    if (!manifest.capabilities.components) {
      return null;
    }

    ButtonThemeDefinition? button;

    for (final componentPath in manifest.imports.components) {
      final resolvedComponentPath = _workspaceImportPath(componentPath);
      final root = await _loadYamlFile(
        context,
        resolvedComponentPath,
        onFileCheckStart: onFileCheckStart,
      );
      if (root == null) {
        continue;
      }

      final map = _asStringKeyMap(root);
      _validateKnownKeys(
        context,
        filePath: resolvedComponentPath,
        path: r'$',
        map: map,
        allowedKeys: const {'button'},
        enabled: failOnUnknownField,
      );

      if (map.containsKey('button')) {
        if (button != null) {
          context.addIssue(
            resolvedComponentPath,
            'button',
            'duplicate button component theme import',
          );
          continue;
        }
        button = _parseButtonTheme(
          context,
          resolver,
          map['button'],
          filePath: resolvedComponentPath,
          failOnUnknownField: failOnUnknownField,
        );
      }
    }

    if (button == null) {
      context.addIssue(
        _manifestPath,
        'imports.components',
        'button component theme is required when components are enabled',
      );
      return null;
    }

    return AppComponentThemesDefinition(button: button);
  }

  ButtonThemeDefinition? _parseButtonTheme(
    _LoadContext context,
    _ReferenceResolver resolver,
    Object? root, {
    required String filePath,
    required bool failOnUnknownField,
  }) {
    final button = _expectMap(
      context,
      value: root,
      filePath: filePath,
      path: 'button',
    );
    if (button == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'button',
      map: button,
      allowedKeys: const {'default_variant', 'variants'},
      enabled: failOnUnknownField,
    );

    final defaultVariant = _expectString(
      context,
      value: button['default_variant'],
      filePath: filePath,
      path: 'button.default_variant',
    );
    final variants = _expectMap(
      context,
      value: button['variants'],
      filePath: filePath,
      path: 'button.variants',
    );
    if (defaultVariant == null || variants == null) {
      return null;
    }

    if (!variants.containsKey(defaultVariant)) {
      context.addIssue(
        filePath,
        'button.default_variant',
        'default variant "$defaultVariant" is not defined in button.variants',
      );
    }

    final resolvedVariants = <String, ButtonVariantStyleDefinition>{};
    for (final entry in variants.entries) {
      final variant = _parseButtonVariant(
        context,
        resolver,
        entry.value,
        filePath: filePath,
        path: 'button.variants.${entry.key}',
        failOnUnknownField: failOnUnknownField,
      );
      if (variant != null) {
        resolvedVariants[entry.key] = variant;
      }
    }

    return ButtonThemeDefinition(
      defaultVariant: defaultVariant,
      variants: resolvedVariants,
    );
  }

  ButtonVariantStyleDefinition? _parseButtonVariant(
    _LoadContext context,
    _ReferenceResolver resolver,
    Object? value, {
    required String filePath,
    required String path,
    required bool failOnUnknownField,
  }) {
    final variant = _expectMap(
      context,
      value: value,
      filePath: filePath,
      path: path,
    );
    if (variant == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: path,
      map: variant,
      allowedKeys: const {
        'text_style',
        'radius',
        'padding_x',
        'padding_y',
        'min_height',
        'states',
      },
      enabled: failOnUnknownField,
    );

    final textStyle = _resolveTextStyleToken(
      context,
      resolver,
      value: variant['text_style'],
      filePath: filePath,
      path: '$path.text_style',
    );
    final radius = _resolveDouble(
      context,
      resolver,
      value: variant['radius'],
      filePath: filePath,
      path: '$path.radius',
    );
    final paddingX = _resolveDouble(
      context,
      resolver,
      value: variant['padding_x'],
      filePath: filePath,
      path: '$path.padding_x',
    );
    final paddingY = _resolveDouble(
      context,
      resolver,
      value: variant['padding_y'],
      filePath: filePath,
      path: '$path.padding_y',
    );
    final minHeight = _resolveDouble(
      context,
      resolver,
      value: variant['min_height'],
      filePath: filePath,
      path: '$path.min_height',
    );
    final states = _parseButtonStates(
      context,
      resolver,
      variant['states'],
      filePath: filePath,
      path: '$path.states',
      failOnUnknownField: failOnUnknownField,
    );

    if (textStyle == null ||
        radius == null ||
        paddingX == null ||
        paddingY == null ||
        minHeight == null ||
        states == null) {
      return null;
    }

    return ButtonVariantStyleDefinition(
      textStyle: textStyle,
      radius: radius,
      paddingX: paddingX,
      paddingY: paddingY,
      minHeight: minHeight,
      states: states,
    );
  }

  Map<String, ButtonStateStyleDefinition>? _parseButtonStates(
    _LoadContext context,
    _ReferenceResolver resolver,
    Object? value, {
    required String filePath,
    required String path,
    required bool failOnUnknownField,
  }) {
    const allowedStates = <String>{
      'default',
      'hover',
      'pressed',
      'focused',
      'disabled',
      'loading',
      'error',
      'success',
      'selected',
    };

    final states = _expectMap(
      context,
      value: value,
      filePath: filePath,
      path: path,
    );
    if (states == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: path,
      map: states,
      allowedKeys: allowedStates,
      enabled: failOnUnknownField,
    );

    if (!states.containsKey('default')) {
      context.addIssue(filePath, path, 'button states must include default');
    }

    final resolvedStates = <String, ButtonStateStyleDefinition>{};
    for (final entry in states.entries) {
      if (!allowedStates.contains(entry.key)) {
        continue;
      }
      final state = _parseButtonState(
        context,
        resolver,
        entry.value,
        filePath: filePath,
        path: '$path.${entry.key}',
        failOnUnknownField: failOnUnknownField,
      );
      if (state != null) {
        resolvedStates[entry.key] = state;
      }
    }

    return resolvedStates;
  }

  ButtonStateStyleDefinition? _parseButtonState(
    _LoadContext context,
    _ReferenceResolver resolver,
    Object? value, {
    required String filePath,
    required String path,
    required bool failOnUnknownField,
  }) {
    final state = _expectMap(
      context,
      value: value,
      filePath: filePath,
      path: path,
    );
    if (state == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: path,
      map: state,
      allowedKeys: const {'background', 'foreground'},
      enabled: failOnUnknownField,
    );

    final background = _resolveColorString(
      context,
      resolver,
      value: state['background'],
      filePath: filePath,
      path: '$path.background',
    );
    final foreground = _resolveColorString(
      context,
      resolver,
      value: state['foreground'],
      filePath: filePath,
      path: '$path.foreground',
    );

    if (background == null || foreground == null) {
      return null;
    }

    return ButtonStateStyleDefinition(
      background: background,
      foreground: foreground,
    );
  }

  ResolvedThemeDefinition? _parseTheme(
    _LoadContext context,
    _ReferenceResolver resolver,
    YamlMap root, {
    required String filePath,
    required bool failOnUnknownField,
  }) {
    final map = _asStringKeyMap(root);
    _validateKnownKeys(
      context,
      filePath: filePath,
      path: r'$',
      map: map,
      allowedKeys: const {'theme'},
      enabled: failOnUnknownField,
    );

    final theme = _expectMap(
      context,
      value: map['theme'],
      filePath: filePath,
      path: 'theme',
    );
    if (theme == null) {
      return null;
    }

    _validateKnownKeys(
      context,
      filePath: filePath,
      path: 'theme',
      map: theme,
      allowedKeys: const {
        'id',
        'brightness',
        'colors',
        'typography',
        'spacing',
        'radii',
        'sizes',
        'durations',
        'breakpoints',
        'shadows',
      },
      enabled: failOnUnknownField,
    );

    final colors = _expectMap(
      context,
      value: theme['colors'],
      filePath: filePath,
      path: 'theme.colors',
    );
    final typography = _expectMap(
      context,
      value: theme['typography'],
      filePath: filePath,
      path: 'theme.typography',
    );

    final spacing = _resolveMapReference(
      context,
      resolver,
      value: theme['spacing'],
      filePath: filePath,
      path: 'theme.spacing',
    );
    final radii = _resolveMapReference(
      context,
      resolver,
      value: theme['radii'],
      filePath: filePath,
      path: 'theme.radii',
    );
    final sizes = _resolveMapReference(
      context,
      resolver,
      value: theme['sizes'],
      filePath: filePath,
      path: 'theme.sizes',
    );
    final durations = _resolveMapReference(
      context,
      resolver,
      value: theme['durations'],
      filePath: filePath,
      path: 'theme.durations',
    );
    final breakpoints = _resolveMapReference(
      context,
      resolver,
      value: theme['breakpoints'],
      filePath: filePath,
      path: 'theme.breakpoints',
    );
    final shadows = _resolveMapReference(
      context,
      resolver,
      value: theme['shadows'],
      filePath: filePath,
      path: 'theme.shadows',
    );

    if (colors == null ||
        typography == null ||
        spacing == null ||
        radii == null ||
        sizes == null ||
        durations == null ||
        breakpoints == null ||
        shadows == null) {
      return null;
    }

    final resolvedColors = <String, String>{};
    for (final entry in colors.entries) {
      final color = _resolveColorString(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.colors.${entry.key}',
      );
      if (color != null) {
        resolvedColors[entry.key] = color;
      }
    }

    final resolvedTypography = <String, TextStyleToken>{};
    for (final entry in typography.entries) {
      final style = _resolveTextStyleToken(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.typography.${entry.key}',
      );
      if (style != null) {
        resolvedTypography[entry.key] = style;
      }
    }

    final resolvedSpacing = <String, double>{};
    for (final entry in spacing.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.spacing.${entry.key}',
      );
      if (value != null) {
        resolvedSpacing[entry.key] = value;
      }
    }

    final resolvedRadii = <String, double>{};
    for (final entry in radii.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.radii.${entry.key}',
      );
      if (value != null) {
        resolvedRadii[entry.key] = value;
      }
    }

    final resolvedSizes = <String, double>{};
    for (final entry in sizes.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.sizes.${entry.key}',
      );
      if (value != null) {
        resolvedSizes[entry.key] = value;
      }
    }

    final resolvedDurations = <String, double>{};
    for (final entry in durations.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.durations.${entry.key}',
      );
      if (value != null) {
        resolvedDurations[entry.key] = value;
      }
    }

    final resolvedBreakpoints = <String, double>{};
    for (final entry in breakpoints.entries) {
      final value = _resolveDouble(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.breakpoints.${entry.key}',
      );
      if (value != null) {
        resolvedBreakpoints[entry.key] = value;
      }
    }

    final resolvedShadows = <String, ShadowToken>{};
    for (final entry in shadows.entries) {
      final shadow = _resolveShadowToken(
        context,
        resolver,
        value: entry.value,
        filePath: filePath,
        path: 'theme.shadows.${entry.key}',
      );
      if (shadow != null) {
        resolvedShadows[entry.key] = shadow;
      }
    }

    final brightness = _expectString(
      context,
      value: theme['brightness'],
      filePath: filePath,
      path: 'theme.brightness',
    );
    if (brightness != null && brightness != 'light' && brightness != 'dark') {
      context.addIssue(
        filePath,
        'theme.brightness',
        'must be either "light" or "dark"',
      );
    }

    return ResolvedThemeDefinition(
      id:
          _expectString(
            context,
            value: theme['id'],
            filePath: filePath,
            path: 'theme.id',
          ) ??
          '',
      brightness: brightness ?? '',
      colors: resolvedColors,
      typography: resolvedTypography,
      spacing: resolvedSpacing,
      radii: resolvedRadii,
      sizes: resolvedSizes,
      durations: resolvedDurations,
      breakpoints: resolvedBreakpoints,
      shadows: resolvedShadows,
    );
  }

  void _validateThemeParity(
    _LoadContext context,
    List<ResolvedThemeDefinition> themes,
  ) {
    if (themes.length < 2) {
      return;
    }

    final first = themes.first;
    for (final theme in themes.skip(1)) {
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.colors',
        actualLabel: '${theme.id}.colors',
        expectedKeys: first.colors.keys,
        actualKeys: theme.colors.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.typography',
        actualLabel: '${theme.id}.typography',
        expectedKeys: first.typography.keys,
        actualKeys: theme.typography.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.spacing',
        actualLabel: '${theme.id}.spacing',
        expectedKeys: first.spacing.keys,
        actualKeys: theme.spacing.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.radii',
        actualLabel: '${theme.id}.radii',
        expectedKeys: first.radii.keys,
        actualKeys: theme.radii.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.sizes',
        actualLabel: '${theme.id}.sizes',
        expectedKeys: first.sizes.keys,
        actualKeys: theme.sizes.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.durations',
        actualLabel: '${theme.id}.durations',
        expectedKeys: first.durations.keys,
        actualKeys: theme.durations.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.breakpoints',
        actualLabel: '${theme.id}.breakpoints',
        expectedKeys: first.breakpoints.keys,
        actualKeys: theme.breakpoints.keys,
      );
      _validateKeyParity(
        context,
        filePath: _manifestPath,
        path: 'imports.themes',
        expectedLabel: '${first.id}.shadows',
        actualLabel: '${theme.id}.shadows',
        expectedKeys: first.shadows.keys,
        actualKeys: theme.shadows.keys,
      );
    }
  }

  void _validateKeyParity(
    _LoadContext context, {
    required String filePath,
    required String path,
    required String expectedLabel,
    required String actualLabel,
    required Iterable<String> expectedKeys,
    required Iterable<String> actualKeys,
  }) {
    final expectedSet = expectedKeys.toSet();
    final actualSet = actualKeys.toSet();
    if (expectedSet.length == actualSet.length &&
        expectedSet.containsAll(actualSet)) {
      return;
    }

    final missing = expectedSet.difference(actualSet).toList()..sort();
    final extra = actualSet.difference(expectedSet).toList()..sort();
    final details = <String>[
      if (missing.isNotEmpty) 'missing: ${missing.join(', ')}',
      if (extra.isNotEmpty) 'extra: ${extra.join(', ')}',
    ].join('; ');

    context.addIssue(
      filePath,
      path,
      'theme key mismatch between $expectedLabel and $actualLabel ($details)',
    );
  }

  String _namespaceFilePath(
    Map<String, _SourceLocation> pathSources,
    String namespace,
  ) {
    return pathSources[namespace]?.filePath ?? _manifestPath;
  }

  String _workspaceImportPath(String relativePath) {
    if (relativePath.startsWith('workspace/')) {
      return relativePath;
    }
    return 'workspace/$relativePath';
  }

  TextStyleToken? _resolveTextStyleToken(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    final style = _expectMap(
      context,
      value: resolved,
      filePath: filePath,
      path: path,
    );
    if (style == null) {
      return null;
    }

    final fontFamily = _resolveString(
      context,
      resolver,
      value: style['font_family'],
      filePath: filePath,
      path: '$path.font_family',
    );
    final fontSize = _resolveDouble(
      context,
      resolver,
      value: style['font_size'],
      filePath: filePath,
      path: '$path.font_size',
    );
    final lineHeight = _resolveDouble(
      context,
      resolver,
      value: style['line_height'],
      filePath: filePath,
      path: '$path.line_height',
    );
    final fontWeight = _resolveInt(
      context,
      resolver,
      value: style['font_weight'],
      filePath: filePath,
      path: '$path.font_weight',
    );

    if (fontFamily == null ||
        fontSize == null ||
        lineHeight == null ||
        fontWeight == null) {
      return null;
    }

    return TextStyleToken(
      fontFamily: fontFamily,
      fontSize: fontSize,
      lineHeight: lineHeight,
      fontWeight: fontWeight,
    );
  }

  ShadowToken? _resolveShadowToken(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    final map = _expectMap(
      context,
      value: resolved,
      filePath: filePath,
      path: path,
    );
    if (map == null) {
      return null;
    }

    final color = _resolveColorString(
      context,
      resolver,
      value: map['color'],
      filePath: filePath,
      path: '$path.color',
    );
    final offsetX = _resolveDouble(
      context,
      resolver,
      value: map['offset_x'],
      filePath: filePath,
      path: '$path.offset_x',
    );
    final offsetY = _resolveDouble(
      context,
      resolver,
      value: map['offset_y'],
      filePath: filePath,
      path: '$path.offset_y',
    );
    final blur = _resolveDouble(
      context,
      resolver,
      value: map['blur'],
      filePath: filePath,
      path: '$path.blur',
    );

    if (color == null || offsetX == null || offsetY == null || blur == null) {
      return null;
    }

    return ShadowToken(
      color: color,
      offsetX: offsetX,
      offsetY: offsetY,
      blur: blur,
    );
  }

  String? _resolveColorString(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final stringValue = _resolveString(
      context,
      resolver,
      value: value,
      filePath: filePath,
      path: path,
    );
    if (stringValue == null) {
      return null;
    }
    if (!_isHexColor(stringValue)) {
      context.addIssue(
        filePath,
        path,
        'expected a color in #RRGGBB or #RRGGBBAA format',
      );
      return null;
    }
    return stringValue;
  }

  String? _resolveString(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    if (resolved is String) {
      return resolved;
    }
    context.addIssue(filePath, path, 'expected a string');
    return null;
  }

  int? _resolveInt(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    if (resolved is int) {
      return resolved;
    }
    if (resolved is num && resolved == resolved.roundToDouble()) {
      return resolved.toInt();
    }
    context.addIssue(filePath, path, 'expected an integer');
    return null;
  }

  double? _resolveDouble(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    if (resolved is num) {
      return resolved.toDouble();
    }
    context.addIssue(filePath, path, 'expected a number');
    return null;
  }

  Map<String, Object?>? _resolveMapReference(
    _LoadContext context,
    _ReferenceResolver resolver, {
    required Object? value,
    required String filePath,
    required String path,
  }) {
    final resolved = resolver.resolveValue(
      value,
      consumerFilePath: filePath,
      consumerPath: path,
    );
    return _expectMap(context, value: resolved, filePath: filePath, path: path);
  }
}

class _LoadContext {
  _LoadContext(this.projectRootPath);

  final String projectRootPath;
  final List<ValidationIssue> issues = <ValidationIssue>[];

  String resolve(String relativePath) {
    return '$projectRootPath/$relativePath';
  }

  void addIssue(String filePath, String path, String message) {
    issues.add(
      ValidationIssue(filePath: filePath, path: path, message: message),
    );
  }
}

class _ReferenceResolver {
  _ReferenceResolver({
    required this.graph,
    required this.pathSources,
    required this.context,
    required this.failOnMissingToken,
  }) {
    _indexGraph(value: graph, path: '');
  }

  final Map<String, Object?> graph;
  final Map<String, _SourceLocation> pathSources;
  final _LoadContext context;
  final bool failOnMissingToken;

  final Map<String, Object?> _flatGraph = <String, Object?>{};
  final Map<String, Object?> _resolvedCache = <String, Object?>{};
  final List<String> _resolutionStack = <String>[];

  Object? resolveValue(
    Object? value, {
    required String consumerFilePath,
    required String consumerPath,
  }) {
    if (value is String && _isReference(value)) {
      final path = _extractReferencePath(value);
      return _resolvePath(
        path,
        consumerFilePath: consumerFilePath,
        consumerPath: consumerPath,
      );
    }
    if (value is Map<String, Object?>) {
      return {
        for (final entry in value.entries)
          entry.key: resolveValue(
            entry.value,
            consumerFilePath: consumerFilePath,
            consumerPath: '$consumerPath.${entry.key}',
          ),
      };
    }
    if (value is List<Object?>) {
      return [
        for (var index = 0; index < value.length; index += 1)
          resolveValue(
            value[index],
            consumerFilePath: consumerFilePath,
            consumerPath: '$consumerPath[$index]',
          ),
      ];
    }
    return value;
  }

  Object? _resolvePath(
    String path, {
    required String consumerFilePath,
    required String consumerPath,
  }) {
    if (!_flatGraph.containsKey(path)) {
      if (failOnMissingToken) {
        context.addIssue(
          consumerFilePath,
          consumerPath,
          'token reference {$path} was not found',
        );
      }
      return null;
    }

    if (_resolvedCache.containsKey(path)) {
      return _resolvedCache[path];
    }

    if (_resolutionStack.contains(path)) {
      final cycle = [..._resolutionStack, path].join(' -> ');
      final source = pathSources[path];
      context.addIssue(
        source?.filePath ?? consumerFilePath,
        source?.path ?? consumerPath,
        'cyclic token reference detected: $cycle',
      );
      return null;
    }

    _resolutionStack.add(path);
    final rawValue = _flatGraph[path];
    final resolved = resolveValue(
      rawValue,
      consumerFilePath: pathSources[path]?.filePath ?? consumerFilePath,
      consumerPath: pathSources[path]?.path ?? consumerPath,
    );
    _resolutionStack.removeLast();
    _resolvedCache[path] = resolved;
    return resolved;
  }

  void _indexGraph({required Object? value, required String path}) {
    if (path.isNotEmpty) {
      _flatGraph[path] = value;
    }
    if (value is! Map<String, Object?>) {
      return;
    }
    for (final entry in value.entries) {
      final childPath = path.isEmpty ? entry.key : '$path.${entry.key}';
      _indexGraph(value: entry.value, path: childPath);
    }
  }
}

class _SourceLocation {
  const _SourceLocation({required this.filePath, required this.path});

  final String filePath;
  final String path;
}

void _indexSourcePaths({
  required Object? value,
  required String path,
  required String filePath,
  required Map<String, _SourceLocation> pathSources,
}) {
  pathSources[path] = _SourceLocation(filePath: filePath, path: path);
  if (value is! Map<String, Object?>) {
    return;
  }
  for (final entry in value.entries) {
    _indexSourcePaths(
      value: entry.value,
      path: '$path.${entry.key}',
      filePath: filePath,
      pathSources: pathSources,
    );
  }
}

Map<String, Object?> _asStringKeyMap(Object? value) {
  if (value is YamlMap) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _toPlainObject(entry.value),
    };
  }
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _toPlainObject(entry.value),
    };
  }
  return const {};
}

Object? _toPlainObject(Object? value) {
  if (value is YamlMap) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _toPlainObject(entry.value),
    };
  }
  if (value is YamlList) {
    return value.map(_toPlainObject).toList();
  }
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _toPlainObject(entry.value),
    };
  }
  if (value is List) {
    return value.map(_toPlainObject).toList();
  }
  return value;
}

Map<String, Object?>? _expectMap(
  _LoadContext context, {
  required Object? value,
  required String filePath,
  required String path,
}) {
  if (value is Map<String, Object?>) {
    return value;
  }
  context.addIssue(filePath, path, 'expected a map');
  return null;
}

String? _expectString(
  _LoadContext context, {
  required Object? value,
  required String filePath,
  required String path,
}) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  context.addIssue(filePath, path, 'expected a non-empty string');
  return null;
}

bool? _expectBool(
  _LoadContext context, {
  required Object? value,
  required String filePath,
  required String path,
}) {
  if (value is bool) {
    return value;
  }
  context.addIssue(filePath, path, 'expected a boolean');
  return null;
}

int? _expectInt(
  _LoadContext context, {
  required Object? value,
  required String filePath,
  required String path,
}) {
  if (value is int) {
    return value;
  }
  if (value is num && value == value.roundToDouble()) {
    return value.toInt();
  }
  context.addIssue(filePath, path, 'expected an integer');
  return null;
}

List<String> _expectStringList(
  _LoadContext context, {
  required Object? value,
  required String filePath,
  required String path,
  bool allowEmpty = false,
}) {
  if (value is List<Object?>) {
    final items = <String>[];
    for (var index = 0; index < value.length; index += 1) {
      final item = value[index];
      if (item is String && item.isNotEmpty) {
        items.add(item);
      } else {
        context.addIssue(
          filePath,
          '$path[$index]',
          'expected a non-empty string',
        );
      }
    }
    if (!allowEmpty && items.isEmpty) {
      context.addIssue(filePath, path, 'expected a non-empty list');
    }
    return items;
  }
  context.addIssue(filePath, path, 'expected a list');
  return const [];
}

void _validateKnownKeys(
  _LoadContext context, {
  required String filePath,
  required String path,
  required Map<String, Object?> map,
  required Set<String> allowedKeys,
  required bool enabled,
}) {
  if (!enabled) {
    return;
  }

  for (final key in map.keys) {
    if (!allowedKeys.contains(key)) {
      final keyPath = path == r'$' ? key : '$path.$key';
      context.addIssue(filePath, keyPath, 'unknown field');
    }
  }
}

bool _isScalarOrReference(Object? value) {
  return value is String || value is num || value is bool;
}

bool _isReference(Object value) {
  return value is String &&
      value.length > 2 &&
      value.startsWith('{') &&
      value.endsWith('}');
}

String _extractReferencePath(String value) {
  return value.substring(1, value.length - 1);
}

bool _isHexColor(String value) {
  final input = value.trim();
  if (!input.startsWith('#')) {
    return false;
  }
  final hex = input.substring(1);
  if (hex.length != 6 && hex.length != 8) {
    return false;
  }
  return RegExp(r'^[0-9A-Fa-f]+$').hasMatch(hex);
}
