enum QuickAction { search, voice, camera, gallery }

class QuickActionRouter {
  const QuickActionRouter._();

  static const String scheme = 'freelexity';

  static final Map<QuickAction, Uri> _uris = {
    QuickAction.search: Uri.parse('$scheme://search?focus=1'),
    QuickAction.voice: Uri.parse('$scheme://voice'),
    QuickAction.camera: Uri.parse('$scheme://camera'),
    QuickAction.gallery: Uri.parse('$scheme://gallery'),
  };

  static Uri uriFor(QuickAction action) => _uris[action]!;

  static QuickAction? parse(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme) return null;
    final host = uri.host.toLowerCase();
    for (final entry in _uris.entries) {
      if (entry.value.host == host) return entry.key;
    }
    return null;
  }
}
