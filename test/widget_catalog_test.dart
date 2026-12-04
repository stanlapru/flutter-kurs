import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/widget_catalog/main.dart';

void main() {
  testWidgets('Поиск открывает раздел и форма проверяет ввод', (tester) async {
    await tester.pumpWidget(const WidgetCatalogApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ввод');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ввод и выбор'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Поздороваться'));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Анна');
    await tester.tap(find.text('Поздороваться'));
    await tester.pump();
    expect(find.text('Привет, Анна!'), findsOneWidget);
  });

  testWidgets('Диалог даты локализован на русский язык', (tester) async {
    await tester.pumpWidget(const WidgetCatalogApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'сообщения');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сообщения и окна'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Выбрать дату'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Отмена'), findsOneWidget);
    expect(find.text('ОК'), findsOneWidget);
  });
}
