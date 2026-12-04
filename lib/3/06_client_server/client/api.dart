import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.status});
  final String message;
  final int? status;
  @override
  String toString() => message;
}

// Адрес сервера задаётся без пути: http://localhost:8000.
String normalizeServer(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    throw const ApiException(
      'Введите адрес сервера, например http://localhost:8000',
    );
  }
  return uri.replace(path: '').toString();
}

class ApiClient {
  ApiClient(this.client);
  final http.Client client;

  Future<Map<String, dynamic>> request(
    String server,
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    try {
      final request = http.Request(
        method,
        Uri.parse('${normalizeServer(server)}$path'),
      );
      request.headers['Accept'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }
      final streamed = await client
          .send(request)
          .timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Ожидался JSON-объект');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          decoded['error'] is String
              ? decoded['error'] as String
              : 'Ошибка сервера',
          status: response.statusCode,
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Сервер не ответил вовремя. Проверьте адрес и соединение.',
      );
    } on FormatException {
      throw const ApiException('Сервер вернул данные в неожиданном формате.');
    } catch (_) {
      throw const ApiException(
        'Не удалось связаться с сервером. Проверьте адрес и соединение.',
      );
    }
  }

  UserData userFromResponse(Map<String, dynamic> response) {
    final data = response['user'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Не найден пользователь');
    }
    return UserData.fromJson(data);
  }

  Future<(SessionData, UserData)> authenticate(
    String server,
    String username,
    String password, {
    required bool register,
  }) async {
    final address = normalizeServer(server);
    final data = await request(
      address,
      'POST',
      register ? '/api/register' : '/api/login',
      body: {'username': username, 'password': password},
    );
    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Не найден токен');
    }
    return (SessionData(server: address, token: token), userFromResponse(data));
  }

  Future<UserData> getUser(SessionData session) async => userFromResponse(
    await request(session.server, 'GET', '/api/me', token: session.token),
  );
  Future<UserData> addTask(SessionData session, String title) async =>
      userFromResponse(
        await request(
          session.server,
          'POST',
          '/api/tasks',
          token: session.token,
          body: {'title': title},
        ),
      );
  Future<UserData> updateTask(
    SessionData session,
    TaskData task,
    bool done,
  ) async => userFromResponse(
    await request(
      session.server,
      'PATCH',
      '/api/tasks/${Uri.encodeComponent(task.id)}',
      token: session.token,
      body: {'done': done},
    ),
  );
  Future<UserData> deleteTask(SessionData session, TaskData task) async =>
      userFromResponse(
        await request(
          session.server,
          'DELETE',
          '/api/tasks/${Uri.encodeComponent(task.id)}',
          token: session.token,
        ),
      );
  Future<void> logout(SessionData session) async =>
      request(session.server, 'POST', '/api/logout', token: session.token);
}

// На клиенте сохраняются адрес и токен, но не введённый пароль.
class SessionStore {
  static const key = 'lesson3_server_session';
  Future<SessionData?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(key);
    if (text == null) return null;
    final data = jsonDecode(text);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Неверная сессия');
    }
    return SessionData.fromJson(data);
  }

  Future<void> save(SessionData session) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(key, jsonEncode(session.toJson()))) {
      throw Exception('Ошибка сохранения сессии');
    }
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(key)) {
      throw Exception('Ошибка удаления сессии');
    }
  }
}
