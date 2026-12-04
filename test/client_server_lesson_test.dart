import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/3/06_client_server/client/api.dart';
import 'package:flutter_application_1/3/06_client_server/client/main.dart';

void main() {
  testWidgets('Недействительная сессия удаляется после ответа 401', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SessionStore.key: jsonEncode({
        'server': 'http://localhost:8000',
        'token': 'invalid',
      }),
    });
    final client = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(jsonEncode({'error': 'Войдите снова'})),
        401,
      ),
    );
    await tester.pumpWidget(ServerLessonApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('Сессия истекла. Войдите снова.'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString(SessionStore.key),
      isNull,
    );
  });

  testWidgets('Вход, задача и восстановление после отключения сервера', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var online = true;
    final tasks = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      if (!online) throw http.ClientException('Нет соединения');
      Map<String, dynamic> result;
      final path = request.url.path;
      final user = {'id': '1', 'username': 'Анна', 'tasks': tasks};
      if (path == '/api/register') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['username'], 'Анна');
        result = {'token': 'test_token', 'user': user};
      } else if (path == '/api/me') {
        expect(request.headers['authorization'], 'Bearer test_token');
        result = {'user': user};
      } else if (path == '/api/tasks') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        tasks.add({'id': 'task1', 'title': body['title'], 'done': false});
        result = {'user': user};
      } else if (path == '/api/logout') {
        result = {'message': 'Выход выполнен'};
      } else {
        return http.Response('{}', 404);
      }
      return http.Response.bytes(utf8.encode(jsonEncode(result)), 200);
    });

    await tester.pumpWidget(ServerLessonApp(client: client));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Имя пользователя'),
      'Анна',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Пароль (от 4 символов)'),
      '1234',
    );
    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.text('Пользователь: Анна'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Новая задача'),
      'Изучить сервер',
    );
    await tester.tap(find.byTooltip('Добавить задачу'));
    await tester.pumpAndSettle();
    expect(find.text('Изучить сервер'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SessionStore.key), isNotNull);
    expect(prefs.getString(SessionStore.key), isNot(contains('1234')));
    online = false;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(ServerLessonApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось восстановить вход'), findsOneWidget);
    expect(prefs.getString(SessionStore.key), isNotNull);

    online = true;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Изучить сервер'), findsOneWidget);
    await tester.tap(find.byTooltip('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Вход или регистрация'), findsOneWidget);
    expect(prefs.getString(SessionStore.key), isNull);
  });
}
