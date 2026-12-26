import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/assistant_answer_card.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n/rtl.dart';

import 'package:freelexity/models/voice_answer.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the search bar puts the field right and the buttons left', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      rtl(
        CustomSearchBar(
          controller: controller,
          isListening: false,
          useWhisperModel: false,
          onSubmitted: (_) {},
          onListenPressed: () {},
        ),
      ),
    );

    final field = tester.getCenter(find.byType(TextField));
    final mic = tester.getCenter(find.byType(IconButton).last);
    expect(mic.dx, lessThan(field.dx));
  });

  testWidgets('the main image comes first from the right', (tester) async {
    await tester.pumpWidget(
      rtl(
        ImageSection(
          images: [
            for (var i = 0; i < 5; i++)
              {'url': 'https://img.example/$i.jpg', 'websiteName': null},
          ],
        ),
      ),
    );
    await tester.pump();

    final width = tester.getSize(find.byType(Scaffold)).width;
    final images = find.byType(Image);
    final main = tester.getRect(images.first);
    expect(
      main.right,
      closeTo(width - 16, 0.5),
      reason: 'its 16 px outer margin is on the right',
    );
    for (final rect in tester.getRectsOf(images).skip(1)) {
      expect(rect.right, lessThanOrEqualTo(main.left));
    }
  });

  testWidgets('"Open in app" sits at the end of the answer card', (
    tester,
  ) async {
    await tester.pumpWidget(
      rtl(
        AssistantAnswerCard(
          answer: const VoiceAnswer(
            query: 'q',
            summary: 's',
            spokenText: 's',
            sources: [],
          ),
          onOpenInApp: () {},
        ),
      ),
    );

    final card = tester.getRect(find.byType(AssistantAnswerCard));
    final button = tester.getRect(
      find.byKey(const ValueKey('assistant-open-in-app')),
    );
    expect(button.left - card.left, lessThan(card.right - button.right));
  });
}

extension on WidgetTester {
  Iterable<Rect> getRectsOf(Finder finder) => finder.evaluate().map(
    (element) => getRect(find.byWidget(element.widget)),
  );
}
