import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/speed/model_speed_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = ModelSpeedStore();

  test('keeps the last speed of every model', () async {
    SharedPreferences.setMockInitialValues({});

    await store.record('a.gguf', 8.4);
    await store.record('b.gguf', 3);
    await store.record('a.gguf', 9.1);

    expect(await store.all(), {'a.gguf': 9.1, 'b.gguf': 3.0});
  });

  test('forgets a deleted model', () async {
    SharedPreferences.setMockInitialValues({});
    await store.record('a.gguf', 8.4);

    await store.remove('a.gguf');
    await store.remove('never-recorded.gguf');

    expect(await store.all(), isEmpty);
  });

  test('starts over from damaged data', () async {
    SharedPreferences.setMockInitialValues({
      ModelSpeedStore.prefsKey: '{"a.gguf": "fast", "b.gguf": 2',
    });

    expect(await store.all(), isEmpty);

    SharedPreferences.setMockInitialValues({
      ModelSpeedStore.prefsKey: '{"a.gguf": "fast", "b.gguf": 2}',
    });
    expect(await store.all(), {'b.gguf': 2.0});
  });
}
