import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/storage/model_fingerprint.dart';

void main() {
  test('names the model file so each model has its own cache', () {
    expect(onDeviceModelId(null, null), 'device:none');
    expect(onDeviceModelId('/models/a.gguf', null), 'device:a.gguf');
    expect(onDeviceModelId('/models/a.gguf', '4-1'), 'device:a.gguf@4-1');
  });
}
