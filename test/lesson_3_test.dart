import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/3/04_otkrytoe_api/02_api_service.dart';
import 'package:flutter_application_1/3/05_prilozhenie_zadachi/00_prostoe_sohranenie.dart';
import 'package:flutter_application_1/3/05_prilozhenie_zadachi/03_prilozhenie.dart';

void main() {
  testWidgets('Пример сохранения восстанавливает имя', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: PrimerSohraneniya()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Анна');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MaterialApp(home: PrimerSohraneniya()));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Анна',
    );
  });

  test('API разбирает UTF-8 и проверяет ошибки ответа', () async {
    final service = ApiService(
      MockClient((request) async {
        expect(
          request.url.toString(),
          'https://jsonplaceholder.typicode.com/posts/1',
        );
        return http.Response.bytes(
          utf8.encode('{"id":1,"title":"Привет","body":"Текст"}'),
          200,
        );
      }),
    );
    final post = await service.loadPost();
    expect(post.title, 'Привет');
    expect(post.body, 'Текст');

    final serverError = ApiService(
      MockClient((_) async => http.Response('', 500)),
    );
    await expectLater(serverError.loadPost(), throwsException);

    final badData = ApiService(
      MockClient(
        (_) async => http.Response.bytes(utf8.encode('{"id":"не число"}'), 200),
      ),
    );
    await expectLater(badData.loadPost(), throwsFormatException);
  });

  testWidgets('Задачи, отметка и тема восстанавливаются после перезапуска', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MoiZadachi());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Изучить JSON');
    await tester.tap(find.byTooltip('Добавить задачу'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Удаляем дерево и запускаем приложение заново, оставив хранилище нетронутым.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MoiZadachi());
    await tester.pumpAndSettle();
    expect(find.text('Изучить JSON'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.text('Выполнено: 1 из 1'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('Повреждённые данные не заменяются пустым списком', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'lesson3_tasks_and_settings': 'не JSON',
    });
    await tester.pumpWidget(const MoiZadachi());
    await tester.pumpAndSettle();
    expect(
      find.text('Не удалось прочитать сохранённые данные.'),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('lesson3_tasks_and_settings'), 'не JSON');
  });
}
