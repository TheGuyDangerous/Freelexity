import 'curated_model.dart';
import 'large_models.dart';
import 'small_models.dart';

export 'curated_model.dart';

const List<CuratedModel> curatedModels = [...smallModels, ...largeModels];

int estimateRamBytes(int fileBytes) =>
    fileBytes + fileBytes ~/ 5 + 300 * megabyte;

CuratedModel? curatedModelForFile(String fileName) {
  for (final model in curatedModels) {
    if (model.fileName == fileName) return model;
  }
  return null;
}
