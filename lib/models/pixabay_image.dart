/// Imagem retornada pela Pixabay API.
class PixabayImage {
  final int id;
  final String previewUrl;
  final String webformatUrl;
  final String pageUrl;
  final String user;
  final String tags;

  const PixabayImage({
    required this.id,
    required this.previewUrl,
    required this.webformatUrl,
    required this.pageUrl,
    required this.user,
    required this.tags,
  });

  factory PixabayImage.fromJson(Map<String, dynamic> json) => PixabayImage(
    id: json['id'] as int,
    previewUrl: json['previewURL'] as String? ?? '',
    webformatUrl: json['webformatURL'] as String? ?? '',
    pageUrl: json['pageURL'] as String? ?? '',
    user: json['user'] as String? ?? '',
    tags: json['tags'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'previewURL': previewUrl,
    'webformatURL': webformatUrl,
    'pageURL': pageUrl,
    'user': user,
    'tags': tags,
  };
}
