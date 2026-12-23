import '../../domain/dto/entities/secret_file_entity.dart';
import 'isolate_datasource.dart';
import 'secret_candidates_datasource.dart';
import 'secret_files_datasource.dart';

class SecretsCheckDatasource {
  const SecretsCheckDatasource(
    this.filesDatasource,
    this.candidatesDatasource,
    this.isolateDatasource,
  );

  final SecretFilesDatasource filesDatasource;
  final SecretCandidatesDatasource candidatesDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<SecretFileEntity>> statusesOf(String projectPath) {
    final files = filesDatasource;

    return isolateDatasource.run(() => files.statusesOf(projectPath));
  }

  Future<List<String>> findUnsaved(String projectPath) {
    final files = filesDatasource;
    final candidates = candidatesDatasource;

    return isolateDatasource.run(() async {
      final savedPaths = (await files.listPaths(projectPath)).toSet();

      final candidatePaths = await candidates.find(projectPath);

      return candidatePaths
          .where((path) => savedPaths.contains(path) == false)
          .toList();
    });
  }
}
