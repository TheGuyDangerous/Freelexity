/// What opened the assistant overlay.
enum AssistantTrigger {
  /// The system assist gesture (long-press home, corner swipe, power button)
  /// with Freelexity as the default digital assistant app.
  assist,

  /// A voice command button, for example on a headset.
  voiceCommand,

  unknown,
}

/// How the overlay was launched, read from the initial route that
/// `AssistantActivity` (Android) builds from its intent, for example
/// `/assistant?source=assist&input=keyboard`.
class AssistantLaunch {
  const AssistantLaunch({
    this.trigger = AssistantTrigger.unknown,
    this.autoListen = true,
  });

  static const String path = '/assistant';

  final AssistantTrigger trigger;

  /// False when the system says the user prefers typing
  /// (`EXTRA_ASSIST_INPUT_HINT_KEYBOARD`); then the overlay waits for a tap
  /// instead of opening the microphone straight away.
  final bool autoListen;

  static bool isAssistantRoute(String? route) {
    if (route == null) return false;
    final uri = Uri.tryParse(route);
    return uri != null && uri.path == path;
  }

  /// Reads a route; anything unexpected falls back to a plain voice launch.
  factory AssistantLaunch.fromRoute(String? route) {
    final uri = route == null ? null : Uri.tryParse(route);
    if (uri == null || uri.path != path) return const AssistantLaunch();
    final params = uri.queryParameters;
    final trigger = switch (params['source']) {
      'assist' => AssistantTrigger.assist,
      'voice_command' => AssistantTrigger.voiceCommand,
      _ => AssistantTrigger.unknown,
    };
    return AssistantLaunch(
      trigger: trigger,
      autoListen: params['input'] != 'keyboard',
    );
  }

  String toRoute() {
    final source = switch (trigger) {
      AssistantTrigger.assist => 'assist',
      AssistantTrigger.voiceCommand => 'voice_command',
      AssistantTrigger.unknown => 'unknown',
    };
    return Uri(
      path: path,
      queryParameters: {'source': source, if (!autoListen) 'input': 'keyboard'},
    ).toString();
  }

  @override
  bool operator ==(Object other) =>
      other is AssistantLaunch &&
      other.trigger == trigger &&
      other.autoListen == autoListen;

  @override
  int get hashCode => Object.hash(trigger, autoListen);

  @override
  String toString() => 'AssistantLaunch(${toRoute()})';
}
