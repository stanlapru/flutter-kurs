class Zadacha {
  const Zadacha({required this.title, this.done = false});

  final String title;
  final bool done;

  Zadacha sNovymStatusom(bool value) => Zadacha(title: title, done: value);

  factory Zadacha.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final done = json['done'];
    if (title is! String || done is! bool) {
      throw const FormatException('Неверные данные задачи');
    }
    return Zadacha(title: title, done: done);
  }

  Map<String, dynamic> toJson() => {'title': title, 'done': done};
}

class DannyePrilozheniya {
  const DannyePrilozheniya({required this.tasks, required this.darkTheme});

  final List<Zadacha> tasks;
  final bool darkTheme;

  factory DannyePrilozheniya.fromJson(Map<String, dynamic> json) {
    final tasks = json['tasks'];
    final darkTheme = json['darkTheme'];
    if (tasks is! List || darkTheme is! bool) {
      throw const FormatException('Неверные данные приложения');
    }
    return DannyePrilozheniya(
      tasks: tasks.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Неверный формат задачи');
        }
        return Zadacha.fromJson(item);
      }).toList(),
      darkTheme: darkTheme,
    );
  }

  Map<String, dynamic> toJson() => {
    'tasks': tasks.map((task) => task.toJson()).toList(),
    'darkTheme': darkTheme,
  };
}
