class ImageResult {
  const ImageResult({
    required this.url,
    this.thumbnail,
    this.websiteName,
    this.favicon,
  });

  factory ImageResult.fromMap(Map<String, dynamic> map) => ImageResult(
    url: map['url'] as String,
    thumbnail: map['thumbnail'] as String?,
    websiteName: map['websiteName'] as String?,
    favicon: map['favicon'] as String?,
  );

  final String url;
  final String? thumbnail;
  final String? websiteName;
  final String? favicon;

  Map<String, String?> toMap() => {
    'url': url,
    'thumbnail': ?thumbnail,
    'websiteName': websiteName,
    'favicon': favicon,
  };

  @override
  String toString() => 'ImageResult($url, $websiteName)';
}
