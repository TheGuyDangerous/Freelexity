import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

import 'package:freelexity/services/photo/picked_image.dart';

class SearchBarPage {
  static final Finder stop = find.byIcon(Iconsax.stop_circle);
  static final Finder send = find.byIcon(Iconsax.send_1);
  static final Finder microphone = find.byIcon(Iconsax.microphone);

  final WidgetTester tester;
  final TextEditingController controller = TextEditingController();
  final List<String> submitted = [];
  final List<String> typed = [];
  int micPresses = 0;

  SearchBarPage(this.tester) {
    addTearDown(controller.dispose);
  }

  Future<void> show({
    bool isListening = false,
    bool isProcessingVoice = false,
    bool useWhisperModel = false,
    double width = 400,
    Locale locale = const Locale('en'),
    ValueChanged<ImagePickSource>? onPhotoSearch,
  }) => tester.pumpWidget(
    localizedApp(
      locale: locale,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: CustomSearchBar(
              controller: controller,
              isListening: isListening,
              isProcessingVoice: isProcessingVoice,
              useWhisperModel: useWhisperModel,
              onSubmitted: submitted.add,
              onListenPressed: () => micPresses++,
              onChanged: typed.add,
              onPhotoSearch: onPhotoSearch,
            ),
          ),
        ),
      ),
    ),
  );
}
