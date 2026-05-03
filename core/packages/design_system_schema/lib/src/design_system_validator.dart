import 'design_system_project.dart';

class DesignSystemValidator {
  Future<ValidationReport> validateProject(
    String projectRootPath, {
    void Function(String relativePath)? onFileCheckStart,
  }) async {
    final loader = DesignSystemProjectLoader();

    try {
      await loader.loadProject(
        projectRootPath,
        onFileCheckStart: onFileCheckStart,
      );
      return const ValidationReport(<ValidationIssue>[]);
    } on DesignSystemValidationException catch (error) {
      return error.report;
    }
  }
}
