class TaskData {
  const TaskData({required this.id, required this.title, required this.done});
  final String id;
  final String title;
  final bool done;

  factory TaskData.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final done = json['done'];
    if (id is! String || title is! String || done is! bool) {
      throw const FormatException('Неверные данные задачи');
    }
    return TaskData(id: id, title: title, done: done);
  }
}

class UserData {
  const UserData({
    required this.id,
    required this.username,
    required this.tasks,
  });
  final String id;
  final String username;
  final List<TaskData> tasks;

  factory UserData.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final username = json['username'];
    final tasks = json['tasks'];
    if (id is! String || username is! String || tasks is! List) {
      throw const FormatException('Неверные данные пользователя');
    }
    return UserData(
      id: id,
      username: username,
      tasks: tasks.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Неверные данные задачи');
        }
        return TaskData.fromJson(item);
      }).toList(),
    );
  }
}

class SessionData {
  const SessionData({required this.server, required this.token});
  final String server;
  final String token;

  Map<String, dynamic> toJson() => {'server': server, 'token': token};

  factory SessionData.fromJson(Map<String, dynamic> json) {
    final server = json['server'];
    final token = json['token'];
    if (server is! String || token is! String || token.isEmpty) {
      throw const FormatException('Неверные данные сессии');
    }
    return SessionData(server: server, token: token);
  }
}
