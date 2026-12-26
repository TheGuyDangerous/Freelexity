import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';

Uri localServerAddress(String endpoint) {
  final address = tryLocalServerAddress(endpoint);
  if (address != null) return address;
  throw SummarizationException(
    endpoint.trim().isEmpty
        ? L10n.current.localServerNoAddress
        : L10n.current.localServerBadAddress(endpoint),
  );
}

Uri? tryLocalServerAddress(String endpoint) {
  var text = endpoint.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) text = 'http://$text';

  final uri = Uri.tryParse(text);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: _withoutApiPath(uri.path),
  );
}

String _withoutApiPath(String path) {
  var base = path.replaceAll(RegExp(r'/+$'), '');
  for (final suffix in const [
    '/chat/completions',
    '/models',
    '/v1',
    '/api/tags',
    '/api',
  ]) {
    if (base.endsWith(suffix)) {
      base = base.substring(0, base.length - suffix.length);
    }
  }
  return base;
}
