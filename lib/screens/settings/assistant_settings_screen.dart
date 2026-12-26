import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../services/voice_assistant/assistant_settings.dart';
import '../../services/voice_assistant/assistant_setup.dart';
import '../../services/voice_assistant/system_voices.dart';
import '../../utils/constants.dart';

/// The voice assistant page in Settings: how to make Freelexity the phone's
/// digital assistant, and how the overlay listens, looks and sounds.
///
/// Every change is saved straight away; the overlay reads the settings the
/// next time it opens.
class AssistantSettingsScreen extends StatefulWidget {
  const AssistantSettingsScreen({
    super.key,
    this.store = const AssistantSettingsStore(),
    this.setup,
    this.voices,
  });

  final AssistantSettingsStore store;

  /// Android's default assistant status and settings screen.
  final AssistantSetup? setup;

  /// The phone's text-to-speech voices.
  final SystemVoices? voices;

  @override
  State<AssistantSettingsScreen> createState() =>
      _AssistantSettingsScreenState();
}

class _AssistantSettingsScreenState extends State<AssistantSettingsScreen> {
  late final AssistantSetup _setup = widget.setup ?? AssistantSetup();
  late final SystemVoices _voiceList = widget.voices ?? SystemVoices();
  late final AppLifecycleListener _lifecycle;

  AssistantSettings? _settings;
  bool? _isDefault;
  List<SystemVoice> _voices = const [];
  String? _voicesLanguage;

  @override
  void initState() {
    super.initState();
    // Back from Android's settings: the user may have picked an assistant.
    _lifecycle = AppLifecycleListener(onResume: _loadStatus);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language != _voicesLanguage) {
      _voicesLanguage = language;
      _loadVoices(language);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final settings = await widget.store.load();
    if (!mounted) return;
    setState(() => _settings = settings);
    await _loadStatus();
  }

  Future<void> _loadStatus() async {
    final isDefault = await _setup.isDefaultAssistant();
    if (mounted) setState(() => _isDefault = isDefault);
  }

  Future<void> _loadVoices(String language) async {
    final voices = await _voiceList.forLanguage(language);
    if (mounted && language == _voicesLanguage) {
      setState(() => _voices = voices);
    }
  }

  /// Applies [change] to the current settings and saves the result.
  void _update(AssistantSettings Function(AssistantSettings) change) {
    final current = _settings;
    if (current == null) return;
    final settings = change(current);
    setState(() => _settings = settings);
    unawaited(widget.store.save(settings));
  }

  Future<void> _openSystemSettings() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.assistantSettingsOpenFailed;
    if (await _setup.openSystemSettings()) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = _settings;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.assistantSettingsTitle)),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  _buildSetupCard(context),
                  const SizedBox(height: 24),
                  _card(
                    context,
                    SwitchListTile(
                      key: const Key('assistant-listen-on-open'),
                      title: Text(l10n.assistantSettingsListenOnOpen),
                      subtitle:
                          Text(l10n.assistantSettingsListenOnOpenDescription),
                      secondary: const Icon(Iconsax.microphone),
                      value: settings.listenOnOpen,
                      onChanged: (value) =>
                          _update((s) => s.copyWith(listenOnOpen: value)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _card(
                    context,
                    SwitchListTile(
                      key: const Key('assistant-haptics'),
                      title: Text(l10n.assistantSettingsHaptics),
                      subtitle: Text(l10n.assistantSettingsHapticsDescription),
                      secondary: const Icon(Iconsax.mobile),
                      value: settings.hapticFeedback,
                      onChanged: (value) =>
                          _update((s) => s.copyWith(hapticFeedback: value)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _picker<AssistantCircleSize>(
                    context,
                    key: const Key('assistant-circle-size'),
                    title: l10n.assistantSettingsCircleSize,
                    icon: Iconsax.record_circle,
                    selected: settings.circleSize,
                    options: {
                      AssistantCircleSize.small:
                          l10n.assistantSettingsCircleSmall,
                      AssistantCircleSize.medium:
                          l10n.assistantSettingsCircleMedium,
                      AssistantCircleSize.large:
                          l10n.assistantSettingsCircleLarge,
                    },
                    onChanged: (size) =>
                        _update((s) => s.copyWith(circleSize: size)),
                  ),
                  const SizedBox(height: 12),
                  _picker<AssistantAnimation>(
                    context,
                    key: const Key('assistant-animation'),
                    title: l10n.assistantSettingsAnimation,
                    icon: Iconsax.magic_star,
                    selected: settings.animation,
                    options: {
                      AssistantAnimation.off:
                          l10n.assistantSettingsAnimationOff,
                      AssistantAnimation.calm:
                          l10n.assistantSettingsAnimationCalm,
                      AssistantAnimation.normal:
                          l10n.assistantSettingsAnimationNormal,
                      AssistantAnimation.lively:
                          l10n.assistantSettingsAnimationLively,
                    },
                    onChanged: (animation) =>
                        _update((s) => s.copyWith(animation: animation)),
                  ),
                  const SizedBox(height: 12),
                  _buildVoiceCard(context, settings),
                ],
              ),
            ),
    );
  }

  Widget _buildSetupCard(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    const appName = AppConstants.appName;
    final isDefault = _isDefault;
    return _card(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.assistantSettingsIntro(appName),
                style: theme.textTheme.bodyMedium),
            if (isDefault != null) ...[
              const SizedBox(height: 12),
              Row(
                key: const Key('assistant-default-status'),
                children: [
                  Icon(
                    isDefault ? Iconsax.tick_circle : Iconsax.info_circle,
                    color: isDefault
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isDefault
                          ? l10n.assistantSettingsIsDefault(appName)
                          : l10n.assistantSettingsNotDefault(appName),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              key: const Key('assistant-open-system-settings'),
              onPressed: _openSystemSettings,
              icon: const Icon(Iconsax.setting_2),
              label: Text(isDefault ?? false
                  ? l10n.assistantSettingsChangeDefault
                  : l10n.assistantSettingsSetDefault),
            ),
            if (!(isDefault ?? false)) ...[
              const SizedBox(height: 8),
              Text(l10n.assistantSettingsSetDefaultHint(appName),
                  style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Text(l10n.assistantSettingsLanguageNote,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceCard(BuildContext context, AssistantSettings settings) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final picked = settings.voiceName == null || settings.voiceLocale == null
        ? null
        : SystemVoice(name: settings.voiceName!, locale: settings.voiceLocale!);
    // A voice picked for another language is not offered any more.
    final current = _voices.contains(picked) ? picked : null;
    return _card(
      context,
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Iconsax.voice_square),
              title: Text(l10n.assistantSettingsVoice),
              subtitle: Text(l10n.assistantSettingsVoiceDescription),
            ),
            DropdownButton<SystemVoice?>(
              key: const Key('assistant-voice'),
              isExpanded: true,
              value: current,
              items: [
                DropdownMenuItem<SystemVoice?>(
                  value: null,
                  child: Text(l10n.assistantSettingsVoiceDefault),
                ),
                for (final voice in _voices)
                  DropdownMenuItem<SystemVoice?>(
                    value: voice,
                    child: Text('$voice', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (voice) => _update((s) => voice == null
                  ? s.copyWith(clearVoice: true)
                  : s.copyWith(
                      voiceName: voice.name, voiceLocale: voice.locale)),
            ),
            const SizedBox(height: 12),
            Text(l10n.assistantSettingsSpeechRate,
                style: theme.textTheme.titleSmall),
            Row(
              children: [
                Text(l10n.assistantSettingsSpeechRateSlower,
                    style: theme.textTheme.bodySmall),
                Expanded(
                  child: Slider(
                    key: const Key('assistant-speech-rate'),
                    value: settings.speechRate,
                    min: AssistantSettings.minSpeechRate,
                    max: AssistantSettings.maxSpeechRate,
                    divisions: 15,
                    // Saved when the thumb is let go.
                    onChanged: (rate) => setState(() =>
                        _settings = _settings?.copyWith(speechRate: rate)),
                    onChangeEnd: (rate) =>
                        _update((s) => s.copyWith(speechRate: rate)),
                  ),
                ),
                Text(l10n.assistantSettingsSpeechRateFaster,
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _picker<T extends Object>(
    BuildContext context, {
    required Key key,
    required String title,
    required IconData icon,
    required T selected,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) {
    final theme = Theme.of(context);
    return _card(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<T>(
                key: key,
                showSelectedIcon: false,
                segments: [
                  for (final option in options.entries)
                    ButtonSegment<T>(
                      value: option.key,
                      label: Text(option.value,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ],
                selected: {selected},
                onSelectionChanged: (values) => onChanged(values.single),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, Widget child) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side:
            BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
