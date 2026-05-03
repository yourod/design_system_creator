import 'dart:io';

import 'package:design_system_schema/design_system_schema.dart';
import 'package:design_system_cli/src/design_system_generator.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == 'help' || args.first == '--help') {
    _printUsage();
    exitCode = 64;
    return;
  }

  switch (args.first) {
    case 'validate':
      final projectRoot = args.length > 1
          ? Directory(args[1]).absolute.path
          : _detectProjectRoot(Directory.current);

      if (projectRoot == null) {
        stderr.writeln(
          'Could not detect project root. Pass it explicitly: '
          'design_system validate /path/to/project',
        );
        exitCode = 64;
        return;
      }

      final validator = DesignSystemValidator();
      stdout.writeln('Validating project at: $projectRoot');
      final report = await validator.validateProject(
        projectRoot,
        onFileCheckStart: (relativePath) {
          stdout.writeln('Checking: $relativePath');
        },
      );
      stdout.writeln(report.format());
      exitCode = report.isSuccess ? 0 : 1;
      return;
    case 'generate':
      final projectRoot = args.length > 1
          ? Directory(args[1]).absolute.path
          : _detectProjectRoot(Directory.current);

      if (projectRoot == null) {
        stderr.writeln(
          'Could not detect project root. Pass it explicitly: '
          'design_system generate /path/to/project',
        );
        exitCode = 64;
        return;
      }

      final generator = DesignSystemGenerator();
      stdout.writeln('Generating design system for: $projectRoot');

      try {
        final result = await generator.generateProject(
          projectRoot,
          onValidationFileCheckStart: (relativePath) {
            stdout.writeln('Validating input: $relativePath');
          },
          onFileGenerated: (relativePath) {
            stdout.writeln('Writing: $relativePath');
          },
          onFormatStart: (outputDirectory) {
            stdout.writeln('Formatting: $outputDirectory');
          },
        );
        stdout.writeln(
          'Generation completed. Wrote ${result.generatedFiles.length} file(s).',
        );
        exitCode = 0;
      } on GenerationException catch (error) {
        stderr.writeln(error.message);
        exitCode = 1;
      }
      return;
    default:
      stderr.writeln('Unknown command: ${args.first}');
      _printUsage();
      exitCode = 64;
  }
}

String? _detectProjectRoot(Directory start) {
  Directory? current = start.absolute;

  while (current != null) {
    final manifest = File('${current.path}/workspace/ds.yaml');
    final generator = File('${current.path}/workspace/generator.yaml');

    if (manifest.existsSync() && generator.existsSync()) {
      return current.path;
    }

    final parent = current.parent;
    if (parent.path == current.path) {
      return null;
    }
    current = parent;
  }

  return null;
}

void _printUsage() {
  stdout.writeln('Usage: design_system <command> [project_root]');
  stdout.writeln('');
  stdout.writeln('Commands:');
  stdout.writeln(
    '  validate   Validate workspace/ds.yaml, imports and workspace/generator.yaml.',
  );
  stdout.writeln(
    '  generate   Generate Dart package files and preview app from YAML.',
  );
}
