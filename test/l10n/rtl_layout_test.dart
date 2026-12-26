// Layouts mirror in right-to-left languages (#7): none of the app's
// languages is RTL yet, but adding Arabic, Hebrew or Urdu must not leave
// paddings, alignments and offsets pointing the wrong way.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/assistant/assistant_answer_card.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:freelexity/widgets/thread/image_section.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layout code that does not follow the text direction, as `line: code`.
List<String> nonDirectionalLayout(String source) {
  final found = <String>[];
  void check(RegExp pattern, {bool Function(String match)? allow}) {
    for (final match in pattern.allMatches(source)) {
      final code = match.group(0)!;
      if (allow != null && allow(code)) continue;
      final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
      found.add('$line: ${code.replaceAll(RegExp(r'\s+'), ' ')}');
    }
  }

  check(RegExp(r'EdgeInsets\.only\([^)]*\b(left|right)\s*:[^)]*\)'));
  check(RegExp(r'EdgeInsets\.fromLTRB\('));
  check(
    RegExp(
      r'\bAlignment\.(centerLeft|centerRight|topLeft|topRight|'
      r'bottomLeft|bottomRight)\b',
    ),
  );
  check(RegExp(r'TextAlign\.(left|right)\b'));
  // A full-width Positioned (left: 0, right: 0) is the same either way.
  check(
    RegExp(r'\bPositioned\([^)]*\b(left|right)\s*:[^)]*\)'),
    allow: (code) =>
        RegExp(r'\bleft\s*:\s*0\s*,').hasMatch(code) &&
        RegExp(r'\bright\s*:\s*0\s*,').hasMatch(code),
  );
  return found;
}

Widget rtl(Widget child) => ChangeNotifierProvider(
  create: (_) => ThemeProvider(),
  child: MaterialApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('finds layout code that ignores the text direction', () {
    expect(
      nonDirectionalLayout('EdgeInsets.only(left: 4, bottom: 16)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.only(\n  right: 8,\n)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.fromLTRB(1, 2, 3, 4)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('alignment: Alignment.centerRight'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('Positioned(right: 30, child: x)'),
      hasLength(1),
    );
    expect(
      nonDirectionalLayout('EdgeInsets.only(top: 4, bottom: 16)'),
      isEmpty,
    );
    expect(
      nonDirectionalLayout('EdgeInsetsDirectional.only(start: 4)'),
      isEmpty,
    );
    expect(nonDirectionalLayout('Alignment.center'), isEmpty);
    expect(
      nonDirectionalLayout('Positioned(left: 0, right: 0, bottom: 4,'),
      isEmpty,
    );
  });

  test('lib/ uses directional paddings, alignments and offsets', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.contains('app_localizations')) continue;
      for (final hit in nonDirectionalLayout(file.readAsStringSync())) {
        found.add('${file.path}:$hit');
      }
    }

    expect(
      found,
      isEmpty,
      reason:
          'Use EdgeInsetsDirectional, AlignmentDirectional and '
          'PositionedDirectional so the layout mirrors in RTL languages.',
    );
  });

  group('right to left', () {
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
  });
}

extension on WidgetTester {
  Iterable<Rect> getRectsOf(Finder finder) => finder.evaluate().map(
    (element) => getRect(find.byWidget(element.widget)),
  );
}
