import 'curated_model.dart';
import 'large_models.dart';
import 'small_models.dart';

const List<CuratedModel> curatedModels = [...smallModels, ...largeModels];

int estimateRamBytes(int fileBytes) =>
    fileBytes + fileBytes ~/ 5 + 300 * megabyte;

String modelFileName(String fileName) =>
    curatedModelForFile(fileName)?.name ?? fileName;

CuratedModel? curatedModelForFile(String fileName) {
  for (final model in curatedModels) {
    if (model.fileName == fileName) return model;
  }
  return null;
}
