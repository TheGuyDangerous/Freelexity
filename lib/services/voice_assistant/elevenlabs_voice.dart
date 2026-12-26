import 'package:flutter/foundation.dart';

@immutable
class ElevenLabsVoice {
  final String id;
  final String name;

  const ElevenLabsVoice({required this.id, required this.name});

  @override
  bool operator ==(Object other) =>
      other is ElevenLabsVoice && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
