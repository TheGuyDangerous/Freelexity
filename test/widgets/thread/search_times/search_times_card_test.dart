import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_controller.dart';
import 'package:freelexity/utils/search_times/search_step.dart';
import 'package:freelexity/utils/search_times/search_times.dart';
import 'package:freelexity/widgets/thread/search_times/search_times_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/themed_app.dart';

void main() {
  testWidgets('shows how long each step took', (tester) async {
    final controller = ThreadController()
      ..showSaved([
        {
          'query': 'jaguar',
          'summary': 'A large cat.',
          'searchResults': [
            {'title': 'Jaguar', 'url': 'https://cats.example'},
          ],
        },
      ]);
    final times = SearchTimes(isOn: true)..start();
    await tester.pumpWidget(
      themedApp(
        Scaffold(
          body: SearchTimesCard(controller: controller, times: times),
        ),
      ),
    );
    await tester.pump();

    expect(times.questions.single.keys, [
      SearchStep.source,
      SearchStep.word,
      SearchStep.answer,
    ]);
    expect(find.text('Whole answer'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(4));
    expect(find.textContaining('jaguar'), findsNothing);
    controller.dispose();
  });
}
