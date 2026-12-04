class Post {
  const Post({required this.id, required this.title, required this.body});

  final int id;
  final String title;
  final String body;

  factory Post.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    if (id is! int || title is! String || body is! String) {
      throw const FormatException('Ответ API имеет неожиданную структуру');
    }
    return Post(id: id, title: title, body: body);
  }
}
