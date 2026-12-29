class Game {
  const Game({
    required this.id,
    required this.url,
    required this.title,
    required this.summary,
    required this.category,
    required this.age,
    required this.cover,
  });

  final String id;
  final Uri url;
  final String title;
  final String summary;
  final String category;
  final String age;
  final Uri cover;

  factory Game.fromJson(Map<String, dynamic> json, Uri base) => Game(
        id: json['id'] as String,
        url: Uri.parse(json['url'] as String),
        title: json['title'] as String,
        summary: json['summary'] as String,
        category: json['category'] as String,
        age: json['age'] as String,
        cover: base.resolve(json['cover'] as String),
      );

  /// 沒有封面的遊戲，伺服器會給共用的預設圖。
  bool get hasOwnCover => cover.path != '/covers/default.png';

  /// 只允許停留在遊戲自己的 https 網域。
  bool allows(Uri target) => target.scheme == 'https' && target.host == url.host;
}
