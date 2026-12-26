import '../../../utils/search_language.dart';

final RegExp _googleHost = RegExp(
  r'^(.+\.)?google\.(com|[a-z]{2}|com?\.[a-z]{2})$',
);

final Uri googleStartPage = Uri.https('www.google.com');

bool isGoogleAddress(Uri address) =>
    address.scheme == 'https' && _googleHost.hasMatch(address.host);

bool isGoogleCheck(Uri address) =>
    isGoogleAddress(address) &&
    (address.host.startsWith('consent.') || address.path.startsWith('/sorry'));

Uri googleSearchUrl(String query, {bool forImages = false}) => Uri.https(
  'www.google.com',
  '/search',
  {'q': query, 'hl': SearchLanguage.code(), if (forImages) 'udm': '2'},
);
