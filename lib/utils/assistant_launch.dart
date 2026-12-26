enum AssistantTrigger { assist, voiceCommand, unknown }

class AssistantLaunch {
  const AssistantLaunch({
    this.trigger = AssistantTrigger.unknown,
    this.autoListen = true,
  });

  static const String path = '/assistant';

  final AssistantTrigger trigger;

  final bool autoListen;

  static bool isAssistantRoute(String? route) {
    if (route == null) return false;
    final uri = Uri.tryParse(route);
    return uri != null && uri.path == path;
  }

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
