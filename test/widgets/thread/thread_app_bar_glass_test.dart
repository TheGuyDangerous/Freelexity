import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_controller.dart';
import 'package:freelexity/services/history/thread_saver.dart';
import 'package:freelexity/widgets/thread/thread_app_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/themed_app.dart';
import '../../helpers/glass/fake_glass.dart';

void main() {
  testWidgets('close and save are glass buttons', (tester) async {
    final glass = FakeGlass();
    final controller = ThreadController();
    addTearDown(controller.dispose);
    var closed = 0;
    await tester.pumpWidget(
      themedApp(
        ThreadAppBar(
          controller: controller,
          onClose: () => closed++,
          saver: ThreadSaver(controller.sections),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(IconButton), findsNothing);
    expect(glass.look('button')['label'], 'Close');
    expect(glass.look('button', 1)['label'], 'Save');
    expect(glass.look('button', 1)['isEnabled'], isFalse);
    await glass.change('button', null);
    expect(closed, 1);
  });
}
