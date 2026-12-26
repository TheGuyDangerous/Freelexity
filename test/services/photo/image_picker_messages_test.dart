import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_picker_service.dart';

import '../../helpers/photo/fake_image_picker.dart';
import '../../helpers/l10n/l10n.dart';

import 'package:freelexity/services/photo/picked_image.dart';

Future<String> messageFor(String code, ImagePickSource source) async {
  final picker = FakeImagePicker(error: PlatformException(code: code));
  try {
    await PluginImagePickerService(picker: picker).pick(source);
  } on ImagePickException catch (e) {
    return e.message;
  }
  fail('no ImagePickException');
}

void main() {
  test('turns a denied camera into a message for the user', () async {
    expect(
      await messageFor('camera_access_denied', ImagePickSource.camera),
      contains('allowed to use the camera'),
    );
  });

  test('reports other picker errors by source', () async {
    expect(
      await messageFor('boom', ImagePickSource.gallery),
      'Could not open your photos.',
    );
  });

  test('explains a denied camera in Spanish', () async {
    useLocale('es');

    expect(
      await messageFor('camera_access_denied', ImagePickSource.camera),
      'Freelexity no tiene permiso para usar la cámara. Permítelo en los ajustes del teléfono e inténtalo de nuevo.',
    );
  });

  test('explains a missing camera in French', () async {
    useLocale('fr');

    expect(
      await messageFor('no_available_camera', ImagePickSource.camera),
      "Cet appareil n'a pas d'appareil photo utilisable par Freelexity.",
    );
  });

  test('says the photos could not be opened in Hindi', () async {
    useLocale('hi');

    expect(
      await messageFor('boom', ImagePickSource.gallery),
      'आपकी फ़ोटो नहीं खुल सकीं।',
    );
  });
}
