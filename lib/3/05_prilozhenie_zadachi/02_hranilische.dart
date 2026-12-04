import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '01_model.dart';

// Для простоты урока используем классический API SharedPreferences.
class Hranilische {
  static const key = 'lesson3_tasks_and_settings';

  Future<DannyePrilozheniya> load() async {
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(key);
    if (text == null) {
      return const DannyePrilozheniya(tasks: [], darkTheme: false);
    }
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Ожидался JSON-объект');
    }
    return DannyePrilozheniya.fromJson(decoded);
  }

  Future<void> save(DannyePrilozheniya data) async {
    final text = jsonEncode(data.toJson());
    final preferences = await SharedPreferences.getInstance();
    final success = await preferences.setString(key, text);
    if (!success) throw Exception('Не удалось сохранить данные');
  }
}
