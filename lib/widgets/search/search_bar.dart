import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import '../../l10n/l10n.dart';
import '../../services/image_picker_service.dart';

class CustomSearchBar extends StatefulWidget {
  final TextEditingController controller;

  /// Whether the microphone is on. The stop button shows for as long as it is.
  final bool isListening;

  /// Whether spoken words are still being turned into text.
  final bool isProcessingVoice;
  final bool useWhisperModel;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onListenPressed;
  final FocusNode? focusNode;

  /// Called when the user types, not when the text is set from code.
  final ValueChanged<String>? onChanged;

  /// Search with a photo from the camera or the gallery. Without it there
  /// is no photo button.
  final ValueChanged<ImagePickSource>? onPhotoSearch;

  const CustomSearchBar({
    super.key,
    required this.controller,
    required this.isListening,
    required this.useWhisperModel,
    required this.onSubmitted,
    required this.onListenPressed,
    this.focusNode,
    this.isProcessingVoice = false,
    this.onChanged,
    this.onPhotoSearch,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    // Check initial text state
    _hasText = widget.controller.text.isNotEmpty;
    // Add listener to track text changes
    widget.controller.addListener(_updateTextState);
  }

  void _updateTextState() {
    final hasText = widget.controller.text.isNotEmpty;
    if (_hasText != hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateTextState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              style: TextStyle(color: theme.colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                isDense: true,
              ),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 1,
              maxLines: 4,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
            ),
          ),
          // Photo search, for an empty field like the microphone.
          if (widget.onPhotoSearch case final onPhotoSearch?
              when !_hasText &&
                  !widget.isListening &&
                  !widget.isProcessingVoice)
            PopupMenuButton<ImagePickSource>(
              key: const Key('photo-search'),
              tooltip: context.l10n.photoSearchGallery,
              icon: Icon(Iconsax.camera, color: theme.colorScheme.onSurface),
              onSelected: onPhotoSearch,
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const Key('photo-search-camera'),
                  value: ImagePickSource.camera,
                  child: ListTile(
                    leading: const Icon(Iconsax.camera),
                    title: Text(context.l10n.photoSearchCamera),
                  ),
                ),
                PopupMenuItem(
                  key: const Key('photo-search-gallery'),
                  value: ImagePickSource.gallery,
                  child: ListTile(
                    leading: const Icon(Iconsax.gallery),
                    title: Text(context.l10n.photoSearchGallery),
                  ),
                ),
              ],
            ),
          if (widget.isListening)
            IconButton(
              tooltip: context.l10n.searchStopListening,
              icon: Icon(
                Iconsax.stop_circle,
                color: theme.colorScheme.error,
              ),
              onPressed: widget.onListenPressed,
            )
          else if (widget.isProcessingVoice)
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: context.l10n.searchTranscribing,
                ),
              ),
            ),
          // Next to the stop button, never instead of it.
          if (_hasText)
            IconButton(
              tooltip: context.l10n.searchSend,
              icon: Icon(
                Iconsax.send_1,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => widget.onSubmitted(widget.controller.text),
            )
          else if (!widget.isListening && !widget.isProcessingVoice)
            IconButton(
              tooltip: context.l10n.searchByVoice,
              icon: Icon(
                widget.useWhisperModel
                    ? Iconsax.microphone_2
                    : Iconsax.microphone,
                color: theme.colorScheme.onSurface,
              ),
              onPressed: widget.onListenPressed,
            ),
        ],
      ),
    );
  }
}
