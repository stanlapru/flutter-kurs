// Модель описывает данные приложения и их преобразование в JSON-совместимый Map.
class UchebnyProfil {
  const UchebnyProfil({required this.name, required this.completedLessons});

  final String name;
  final int completedLessons;

  factory UchebnyProfil.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final completedLessons = json['completedLessons'];
    if (name is! String || completedLessons is! int) {
      throw const FormatException('Неверные данные профиля');
    }
    return UchebnyProfil(name: name, completedLessons: completedLessons);
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'completedLessons': completedLessons,
  };
}
