import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class FakeImagePicker extends ImagePicker {
  FakeImagePicker({this.result, this.error});

  final XFile? result;
  final PlatformException? error;
  final calls = <Map<String, Object?>>[];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    calls.add({
      'source': source,
      'maxWidth': maxWidth,
      'maxHeight': maxHeight,
      'imageQuality': imageQuality,
      'requestFullMetadata': requestFullMetadata,
    });
    if (error != null) throw error!;
    return result;
  }

  LostDataResponse lost = LostDataResponse.empty();
  Exception? lostError;

  @override
  Future<LostDataResponse> retrieveLostData() async {
    if (lostError case final error?) throw error;
    return lost;
  }
}
