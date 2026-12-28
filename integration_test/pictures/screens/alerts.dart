import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_screen.dart';
import 'package:freelexity/widgets/common/glass/glass_icon_button.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:freelexity/widgets/settings/models/actions/delete_model_button.dart';
import 'package:freelexity/widgets/settings/models/actions/model_download_button.dart';
import 'package:freelexity/widgets/settings/sections/search_section.dart';
import 'package:freelexity/widgets/settings/settings_list.dart';

import '../../../test/helpers/llm/model_manager_fakes.dart';
import '../../../test/helpers/llm/model_manager_page.dart';
import '../../../test/helpers/llm/model_manager_setup.dart';
import '../stage.dart';

Future<void> _showAlert(
  Stage stage,
  Finder button,
  String name, {
  required int answer,
}) async {
  await stage.touch('tap', stage.tester.getCenter(button));
  await stage.rest();
  await stage.picture(name);
  await stage.answer(answer);
  await stage.rest();
}

Future<void> showInfo(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  await stage.tester.drag(find.byType(SettingsList), const Offset(0, 4000));
  await stage.rest();
  final info = find.descendant(
    of: find.byType(SearchSection),
    matching: find.byType(GlassIconButton),
  );
  await _showAlert(stage, info, 'info', answer: 0);
}

Future<void> showModelAlerts(Stage stage) async {
  final setup = ModelManagerSetup();
  await setup.modelsDir.create();
  await writeTempGguf(setup.modelsDir, 'my-model.gguf');
  final model = catalogModel('qwen2.5-0.5b');
  await writeTempGguf(setup.modelsDir, model.fileName);
  setup.fakes.network.change(mobile: true);
  final controller = setup.createController();
  await stage.open(ModelManagerScreen(controller: controller));

  final delete = find.byType(DeleteModelButton).first;
  await _showAlert(stage, delete, 'delete_model', answer: 1);
  await stage.picture('model_deleted');
  final download = find.byType(ModelDownloadButton).first;
  await _showAlert(stage, download, 'mobile_data', answer: 1);
  setup.fakes.progress(model, 0.4);
  await stage.rest();
  await stage.picture('downloading');
}
