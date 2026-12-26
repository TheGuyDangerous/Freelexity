enum AssistantCircleSize {
  small('small', 96),
  medium('medium', 120),
  large('large', 148);

  final String storageValue;
  final double diameter;

  const AssistantCircleSize(this.storageValue, this.diameter);

  static AssistantCircleSize fromStorage(String? value) => values.firstWhere(
    (size) => size.storageValue == value,
    orElse: () => AssistantCircleSize.medium,
  );
}

enum AssistantAnimation {
  off('off', 0),
  calm('calm', 0.5),
  normal('normal', 1),
  lively('lively', 1.5);

  final String storageValue;
  final double intensity;

  const AssistantAnimation(this.storageValue, this.intensity);

  static AssistantAnimation fromStorage(String? value) => values.firstWhere(
    (animation) => animation.storageValue == value,
    orElse: () => AssistantAnimation.normal,
  );
}

enum AssistantVoiceEngine {
  system('system'),
  elevenLabs('elevenLabs');

  final String storageValue;

  const AssistantVoiceEngine(this.storageValue);

  static AssistantVoiceEngine fromStorage(String? value) => values.firstWhere(
    (engine) => engine.storageValue == value,
    orElse: () => AssistantVoiceEngine.system,
  );
}
