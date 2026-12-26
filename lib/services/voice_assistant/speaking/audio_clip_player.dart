import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract interface class AudioClipPlayer {
  Future<void> play(Uint8List bytes);

  Future<void> stop();
}

class AudioplayersClipPlayer implements AudioClipPlayer {
  AudioPlayer? _player;
  Completer<void>? _playing;
  StreamSubscription<void>? _completion;

  AudioplayersClipPlayer({this._player});

  @override
  Future<void> play(Uint8List bytes) async {
    await stop();
    final player = _player ??= AudioPlayer();
    final file = File(
      p.join(
        (await getTemporaryDirectory()).path,
        'freelexity_answer_${DateTime.now().microsecondsSinceEpoch}.mp3',
      ),
    );
    await file.writeAsBytes(bytes, flush: true);
    final playing = _playing = Completer<void>();
    await _completion?.cancel();
    _completion = player.onPlayerComplete.listen((_) => _finish());
    try {
      await player.play(DeviceFileSource(file.path, mimeType: 'audio/mpeg'));
      await playing.future;
    } finally {
      await _completion?.cancel();
      _completion = null;
      unawaited(file.delete().then((_) {}, onError: (Object _) {}));
    }
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
    _finish();
  }

  void _finish() {
    final playing = _playing;
    if (playing != null && !playing.isCompleted) playing.complete();
  }
}
