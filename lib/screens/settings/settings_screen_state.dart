import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';

import '../license/license_screen.dart';
import 'assistant_settings_screen.dart';
import '../../l10n/l10n.dart';
import '../../widgets/settings/api_key_input.dart';
import '../../widgets/settings/search_provider_settings.dart';
import '../../models/search_result.dart';
import '../../services/search_provider_preference.dart';
import '../../widgets/settings/language_settings_tile.dart';
import '../../widgets/settings/summarization_settings_tile.dart';
import '../../services/llm/llm_settings.dart';

import 'package:provider/provider.dart';

import '../../theme/theme_provider.dart';
import '../../services/search_service.dart';
import '../../services/groq_api_service.dart';
import '../../utils/number_formatter.dart';
import '../../utils/constants.dart';
import 'settings_screen.dart';

class SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _braveApiController = TextEditingController();
  final TextEditingController _groqApiController = TextEditingController();
  bool _isIncognitoMode = false;
  bool _useWhisperModel = false;
  SearchProviderType _searchProvider = SearchProviderType.brave;
  bool get _useGoogleSearch => _searchProvider == SearchProviderType.google;
  bool _enableAmbiguityDetection = true;
  bool _enableImageSearch = true;
  double _ambiguityThreshold = 0.6;
  bool _isBraveApiKeyValid = false;
  bool _isGroqApiKeyValid = false;
  bool _isValidating = false;
  bool _hasUnsavedChanges = false;

  late final SearchService _searchService =
      widget.searchService ?? SearchService();
  late final GroqApiService _groqApiService =
      widget.groqApiService ?? GroqApiService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _braveApiController.text = prefs.getString('braveApiKey') ?? '';
      _groqApiController.text = prefs.getString('groqApiKey') ?? '';
      _isIncognitoMode = prefs.getBool('incognitoMode') ?? false;
      _useWhisperModel = prefs.getBool('useWhisperModel') ?? false;
      _searchProvider = SearchProviderPreference.read(prefs);
      _enableAmbiguityDetection =
          prefs.getBool('enableAmbiguityDetection') ?? true;
      _enableImageSearch = prefs.getBool('enableImageSearch') ?? true;
      _ambiguityThreshold = prefs.getDouble('ambiguityThreshold') ?? 0.6;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('braveApiKey', _braveApiController.text);
    await prefs.setString('groqApiKey', _groqApiController.text);
    await prefs.setBool('incognitoMode', _isIncognitoMode);
    await prefs.setBool('useWhisperModel', _useWhisperModel);
    await SearchProviderPreference.write(prefs, _searchProvider);
    await prefs.setBool('enableAmbiguityDetection', _enableAmbiguityDetection);
    await prefs.setBool('enableImageSearch', _enableImageSearch);
    await prefs.setDouble('ambiguityThreshold', _ambiguityThreshold);
  }

  void _showWhisperInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(context.l10n.settingsWhisperDialogTitle),
          content: Text(context.l10n.settingsWhisperDialogBody),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.dialogClose),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showImageSearchInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(context.l10n.settingsImageSearchDialogTitle),
          content: Text(context.l10n.settingsImageSearchDialogBody),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.dialogClose),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  /// In a snack bar, because on iOS a toast is hidden by the keyboard and
  /// gone after a second.
  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: color,
        ),
      );
  }

  Future<void> _validateApiKeys() async {
    final l10n = context.l10n;
    // Copied keys often bring a space along.
    for (final key in [_braveApiController, _groqApiController]) {
      if (key.text != key.text.trim()) key.text = key.text.trim();
    }
    setState(() {
      _isValidating = true;
      _isBraveApiKeyValid = false;
      _isGroqApiKeyValid = false;
    });

    try {
      if (!_useGoogleSearch && _braveApiController.text.isNotEmpty) {
        final isBraveValid = await _searchService.validateBraveApiKey(
          _braveApiController.text,
        );
        setState(() => _isBraveApiKeyValid = isBraveValid);
      } else {
        setState(() => _isBraveApiKeyValid = true);
      }

      if (_groqApiController.text.isNotEmpty) {
        final isGroqValid = await _groqApiService.validateApiKey(
          _groqApiController.text,
        );
        setState(() => _isGroqApiKeyValid = isGroqValid);
      } else if (!(await LlmSettingsStore().load()).requiresGroqKey) {
        // A local summarization provider works without a Groq key.
        setState(() => _isGroqApiKeyValid = true);
      }

      final validationPassed = _useGoogleSearch
          ? _isGroqApiKeyValid // Only check Groq API when using Google Search
          : _isBraveApiKeyValid && _isGroqApiKeyValid;

      if (validationPassed) {
        await _saveSettings();
        setState(() => _hasUnsavedChanges = false);
        if (mounted) {
          _showMessage(l10n.settingsSaved, Colors.green);
        }
      } else {
        if (mounted) {
          final message = _useGoogleSearch
              ? l10n.settingsGroqKeyInvalid
              : l10n.settingsApiKeysInvalid;
          _showMessage(message, Colors.red);
        }
      }
    } catch (e) {
      if (mounted) {
        _showMessage(l10n.settingsValidationError('$e'), Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isValidating = false);
      }
    }
  }

  void _toggleIncognitoMode(bool value) {
    setState(() {
      _isIncognitoMode = value;
      _hasUnsavedChanges = true;
    });
  }

  void _toggleWhisperModel(bool value) {
    setState(() {
      _useWhisperModel = value;
      _hasUnsavedChanges = true;
    });
  }

  void _selectSearchProvider(SearchProviderType provider) {
    setState(() {
      _searchProvider = provider;
      _hasUnsavedChanges = true;
    });
  }

  void _toggleAmbiguityDetection(bool value) {
    setState(() {
      _enableAmbiguityDetection = value;
      _hasUnsavedChanges = true;
    });
  }

  void _toggleImageSearch(bool value) {
    setState(() {
      _enableImageSearch = value;
      _hasUnsavedChanges = true;
    });
  }

  void _updateAmbiguityThreshold(double value) {
    setState(() {
      _ambiguityThreshold = value;
      _hasUnsavedChanges = true;
    });
  }

  void _showAmbiguityInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(context.l10n.settingsAmbiguityDialogTitle),
          content: Text(
            context.l10n.settingsAmbiguityDialogBody(
              formatNumber(1.0, context.l10n, decimalDigits: 1),
              formatNumber(0.0, context.l10n, decimalDigits: 1),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.dialogClose),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.settingsSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsApiKeysSection,
                const Icon(Iconsax.key, size: 20),
                [
                  if (!_useGoogleSearch)
                    ApiKeyInput(
                      label: l10n.settingsBraveApiKey,
                      controller: _braveApiController,
                      icon: Iconsax.search_normal,
                      onChanged: () =>
                          setState(() => _hasUnsavedChanges = true),
                    ),
                  ApiKeyInput(
                    label: l10n.settingsGroqApiKey,
                    controller: _groqApiController,
                    icon: Iconsax.code,
                    onChanged: () => setState(() => _hasUnsavedChanges = true),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsSearchSection,
                const Icon(Iconsax.search_normal, size: 20),
                [
                  SearchProviderSettings(
                    provider: _searchProvider,
                    hasBraveApiKey: _braveApiController.text.trim().isNotEmpty,
                    onChanged: _selectSearchProvider,
                  ),
                  const SizedBox(height: 16),
                  _buildSettingItem(
                    context,
                    l10n.settingsImageSearch,
                    l10n.settingsImageSearchDescription,
                    Iconsax.image,
                    _enableImageSearch,
                    _toggleImageSearch,
                    onInfoPressed: _showImageSearchInfoDialog,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsPrivacySection,
                const Icon(Iconsax.shield, size: 20),
                [
                  _buildSettingItem(
                    context,
                    l10n.settingsIncognito,
                    l10n.settingsIncognitoDescription,
                    Iconsax.user_minus,
                    _isIncognitoMode,
                    _toggleIncognitoMode,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsSummarizationSection,
                const Icon(Iconsax.cpu, size: 20),
                [const SummarizationSettingsTile()],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsSpeechSection,
                const Icon(Iconsax.microphone, size: 20),
                [
                  _buildSettingItem(
                    context,
                    l10n.settingsWhisper,
                    l10n.settingsWhisperDescription,
                    Iconsax.voice_square,
                    _useWhisperModel,
                    _toggleWhisperModel,
                    onInfoPressed: _showWhisperInfoDialog,
                  ),
                ],
              ),
              // The system assistant overlay only exists on Android.
              if (defaultTargetPlatform == TargetPlatform.android) ...[
                const SizedBox(height: 32),
                _buildSection(
                  context,
                  l10n.settingsAssistantSection,
                  const Icon(Iconsax.voice_cricle, size: 20),
                  [
                    _buildInfoButton(
                      context,
                      l10n.settingsAssistantTile(AppConstants.appName),
                      l10n.settingsAssistantTileDescription,
                      Iconsax.magic_star,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const AssistantSettingsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsThemeSection,
                const Icon(Iconsax.brush_2, size: 20),
                [
                  _buildSettingItem(
                    context,
                    l10n.settingsDarkMode,
                    l10n.settingsDarkModeDescription,
                    Iconsax.moon,
                    themeProvider.isDarkMode,
                    (value) => themeProvider.toggleTheme(),
                  ),
                  const SizedBox(height: 16),
                  _buildColorPickerItem(context),
                ],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsLanguageSection,
                const Icon(Iconsax.language_square, size: 20),
                [const LanguageSettingsTile()],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsDisambiguationSection,
                const Icon(Iconsax.message_question, size: 20),
                [
                  _buildSettingItem(
                    context,
                    l10n.settingsAmbiguityDetection,
                    l10n.settingsAmbiguityDetectionDescription,
                    Iconsax.information,
                    _enableAmbiguityDetection,
                    _toggleAmbiguityDetection,
                  ),
                  if (_enableAmbiguityDetection) ...[
                    const SizedBox(height: 16),
                    _buildThresholdSlider(context),
                  ],
                ],
              ),
              const SizedBox(height: 32),
              _buildSection(
                context,
                l10n.settingsAboutSection,
                const Icon(Iconsax.info_circle, size: 20),
                [
                  _buildInfoButton(
                    context,
                    l10n.settingsAboutApp(AppConstants.appName),
                    l10n.settingsAboutAppDescription,
                    Iconsax.info_circle,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const LicenseScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _hasUnsavedChanges
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsUnsavedChanges,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _validateApiKeys,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: _isValidating
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : Text(l10n.settingsSaveAndValidate),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    Icon icon,
    List<Widget> children,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 16),
          child: Row(
            children: [
              IconTheme(
                data: IconThemeData(color: theme.colorScheme.primary),
                child: icon,
              ),
              const SizedBox(width: 8),
              // Long section names wrap instead of running off the screen.
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSettingItem(
    BuildContext context,
    String title,
    String subtitle,
    IconData iconData,
    bool value,
    ValueChanged<bool> onChanged, {
    VoidCallback? onInfoPressed,
  }) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        value: value,
        onChanged: onChanged,
        secondary: onInfoPressed != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      iconData,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Iconsax.info_circle,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    onPressed: onInfoPressed,
                  ),
                ],
              )
            : Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  iconData,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
      ),
    );
  }

  Widget _buildInfoButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData iconData,
    VoidCallback onPressed,
  ) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: ListTile(
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(iconData, color: theme.colorScheme.primary, size: 20),
        ),
        trailing: Icon(
          Iconsax.arrow_right_3,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        onTap: onPressed,
      ),
    );
  }

  Widget _buildThresholdSlider(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Iconsax.slider,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        context.l10n.settingsAmbiguityThreshold,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _showAmbiguityInfoDialog,
                child: Icon(
                  Iconsax.info_circle,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                context.l10n.settingsThresholdLow,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              Expanded(
                child: Slider(
                  value: _ambiguityThreshold,
                  onChanged: _updateAmbiguityThreshold,
                  min: 0.1,
                  max: 0.9,
                  divisions: 8,
                  label: formatNumber(
                    _ambiguityThreshold,
                    context.l10n,
                    decimalDigits: 1,
                  ),
                  activeColor: theme.colorScheme.primary,
                ),
              ),
              Text(
                context.l10n.settingsThresholdHigh,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorPickerItem(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: ListTile(
        title: Text(
          context.l10n.settingsAccentColor,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          context.l10n.settingsAccentColorDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Iconsax.colorfilter,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
        trailing: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: themeProvider.seedColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: themeProvider.seedColor.withValues(alpha: 0.3),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        onTap: () => _showColorPicker(context),
      ),
    );
  }

  void _showColorPicker(BuildContext context) {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
      Colors.lime,
      Colors.brown,
      Colors.grey,
      Colors.blueGrey,
      Colors.deepOrange,
      Colors.deepPurple,
      Colors.indigo,
      Colors.pink,
    ];

    showDialog<void>(
      context: context,
      builder: (context) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        return AlertDialog(
          title: Text(context.l10n.settingsAccentColorDialogTitle),
          content: SizedBox(
            width: 300,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: colors.map((color) {
                return InkWell(
                  onTap: () {
                    themeProvider.updateSeedColor(color);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: themeProvider.seedColor == color
                            ? Colors.white
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _braveApiController.dispose();
    _groqApiController.dispose();
    super.dispose();
  }
}
