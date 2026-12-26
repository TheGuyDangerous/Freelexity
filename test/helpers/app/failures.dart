import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_errors.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

Matcher failsWith(Object message) => throwsA(
  isA<SummarizationException>().having((e) => e.message, 'message', message),
);

Matcher downloadFailsWith(Object message) => throwsA(
  isA<ModelDownloadException>().having((e) => e.message, 'message', message),
);
