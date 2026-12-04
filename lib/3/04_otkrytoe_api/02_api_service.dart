import 'dart:convert';

import 'package:http/http.dart' as http;

import '01_post.dart';

// Клиент передаётся снаружи: так сервис удобно проверять без реальной сети.
class ApiService {
  ApiService(this.client);
  final http.Client client;

  Future<Post> loadPost() async {
    final uri = Uri.https('jsonplaceholder.typicode.com', '/posts/1');
    final response = await client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Сервер ответил с кодом ${response.statusCode}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Ожидался JSON-объект');
    }
    return Post.fromJson(data);
  }
}
