/// What a tap on one of the home screen widgets asks the app to do.
enum QuickAction {
  /// Open the search screen with the search field focused.
  search,

  /// Start voice input on the search screen.
  voice,

  /// Take a photo and search for what it shows.
  camera,

  /// Pick an image from the gallery and search for what it shows.
  gallery,
}

/// Maps the `freelexity://` URIs the home screen widgets launch the app with
/// to [QuickAction]s and back.
///
/// The Android widgets (see `android/app/src/main/kotlin/.../widgets`) use the
/// same URIs, so keep both sides in step when adding an action.
class QuickActionRouter {
  const QuickActionRouter._();

  static const String scheme = 'freelexity';

  static final Map<QuickAction, Uri> _uris = {
    QuickAction.search: Uri.parse('$scheme://search?focus=1'),
    QuickAction.voice: Uri.parse('$scheme://voice'),
    QuickAction.camera: Uri.parse('$scheme://camera'),
    QuickAction.gallery: Uri.parse('$scheme://gallery'),
  };

  /// The URI a widget uses to launch [action].
  static Uri uriFor(QuickAction action) => _uris[action]!;

  /// The action [uri] asks for, or `null` when it is not a quick action URI.
  ///
  /// Only the scheme and the host matter: `freelexity://voice`,
  /// `FREELEXITY://Voice/` and `freelexity://voice?source=widget` are all
  /// [QuickAction.voice].
  static QuickAction? parse(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) return null;
    final host = uri.host.toLowerCase();
    for (final entry in _uris.entries) {
      if (entry.value.host == host) return entry.key;
    }
    return null;
  }
}
