

// Консольный пример: dart run lib/3/03_json/01_json_v_dart.dart
import 'dart:convert';

void main() {
  // JSON — текст. Ключи и строки в нём заключаются в двойные кавычки.
  const jsonText = '''
  {
    "name": "Анна", 
    "age": 20, 
    "isStudent": true,
    "skills":
      [
        "Dart", 
        "Flutter"
      ], 
    "city": null
  }
  ''';

  // Десериализация: текст JSON -> значения Dart (Map, List и т. д.).
  final data = jsonDecode(jsonText) as Map<String, dynamic>;
  print('Имя: ${data['name']}');
  print('Навыки: ${(data['skills'] as List<String>).join(', ')}'); // Навыки: Dart, Flutter

  // Сериализация: значения Dart -> строка JSON.
  final updated = {...data, 'age': 21};
  final result = jsonEncode(updated);
  print('Обновлённый JSON: $result');

  try {
    jsonDecode('{неверный JSON}');
  } on FormatException {
    print('Ошибка: строка не соответствует синтаксису JSON.');
  }
}
