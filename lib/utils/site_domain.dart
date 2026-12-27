const Map<String, String> _domains = {
  'youtube': 'youtube.com',
  'youtube shorts': 'youtube.com',
  'facebook': 'facebook.com',
  'instagram': 'instagram.com',
  'threads': 'threads.com',
  'whatsapp': 'whatsapp.com',
  'x': 'x.com',
  'twitter': 'x.com',
  'tiktok': 'tiktok.com',
  'reddit': 'reddit.com',
  'quora': 'quora.com',
  'linkedin': 'linkedin.com',
  'pinterest': 'pinterest.com',
  'medium': 'medium.com',
  'substack': 'substack.com',
  'vimeo': 'vimeo.com',
  'dailymotion': 'dailymotion.com',
  'spotify': 'spotify.com',
  'wikipedia': 'wikipedia.org',
  'britannica': 'britannica.com',
  'stack overflow': 'stackoverflow.com',
  'github': 'github.com',
  'amazon': 'amazon.com',
  'amazon.in': 'amazon.in',
  'flipkart': 'flipkart.com',
  'imdb': 'imdb.com',
  'google play': 'play.google.com',
  'app store': 'apps.apple.com',
  'apple': 'apple.com',
  'microsoft': 'microsoft.com',
};

String? domainOf(String site) {
  final name = site.trim().toLowerCase();
  return _domains[name] ?? (name.contains('.') ? name : null);
}
