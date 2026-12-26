const int megabyte = 1000 * 1000;

class CuratedModel {
  final String id;
  final String name;
  final String description;
  final String repo;
  final String revision;
  final String fileName;
  final int sizeBytes;
  final String sha256;
  final String parameters;
  final String quantization;
  final int ramBytes;
  final String license;
  final bool recommended;

  const CuratedModel({
    required this.id,
    required this.name,
    required this.description,
    required this.repo,
    required this.revision,
    required this.fileName,
    required this.sizeBytes,
    required this.sha256,
    required this.parameters,
    required this.quantization,
    required this.ramBytes,
    required this.license,
    this.recommended = false,
  });

  Uri get downloadUrl =>
      Uri.https('huggingface.co', '/$repo/resolve/$revision/$fileName');
}
