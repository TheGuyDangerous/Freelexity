import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/llamadart_runtime.dart';

// Loading a model needs llama.cpp's native library and a GGUF file, which
// unit tests do not have; these cover the paths that do not reach native
// code.
void main() {
  test('generating before a load fails clearly', () {
    final runtime = LlamadartRuntime();

    expect(
      () => runtime.generate(
        system: 's',
        user: 'u',
        maxTokens: 8,
        temperature: 0.2,
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'No model is loaded.',
        ),
      ),
    );
  });

  test('the writing time leaves out reading the prompt', () {
    const second = Duration(seconds: 1);
    expect(
      LlamadartRuntime.generationTime(second * 10, second * 2),
      second * 8,
    );
    expect(LlamadartRuntime.generationTime(second * 10, null), second * 10);
    expect(LlamadartRuntime.generationTime(second, second * 2), second);
    expect(LlamadartRuntime.generationTime(null, second), isNull);
  });

  test('unloading with nothing loaded is safe', () async {
    await LlamadartRuntime().unload();
  });
}
