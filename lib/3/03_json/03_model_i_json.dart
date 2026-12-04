import 'dart:convert';

import '02_model.dart';

// dart run lib/3/03_json/03_model_i_json.dart
void main() {
  const profile = UchebnyProfil(name: 'Анна', completedLessons: 2);
  final text = jsonEncode(profile.toJson());
  print('Объект -> JSON: $text');

  final decoded = jsonDecode(text) as Map<String, dynamic>;
  final restored = UchebnyProfil.fromJson(decoded);
  print(
    'JSON -> объект: ${restored.name}, занятий: ${restored.completedLessons}',
  );
}
