import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    vm = setup.createViewModel();
  });

  tearDown(() {
    vm.dispose();
    setup.deleteFiles();
  });

  test('writes its messages in the app language', () async {
    useLocale('es');
    final model = fakeCuratedModel();

    await vm.download(model);
    expect(vm.takeMessage(), '${model.name} está listo.');

    final stored = vm.storedFor(model)!;
    await vm.load(stored);
    expect(vm.takeMessage(), '${stored.displayName} está cargado.');
    await vm.unload();
    expect(
      vm.takeMessage(),
      'Modelo liberado; su memoria vuelve a estar disponible.',
    );
  });
}
