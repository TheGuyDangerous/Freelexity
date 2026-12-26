import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController();
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  test('writes its messages in the app language', () async {
    useLocale('es');
    final model = fakeCuratedModel();

    await setup.fakes.complete(model);
    await controller.refresh();
    expect(controller.takeMessage(), '${model.name} está listo.');

    final stored = controller.storedFor(model)!;
    await controller.load(stored);
    expect(controller.takeMessage(), '${stored.displayName} está cargado.');
    await controller.unload();
    expect(
      controller.takeMessage(),
      'Modelo liberado; su memoria vuelve a estar disponible.',
    );
  });
}
