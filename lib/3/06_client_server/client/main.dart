import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api.dart';
import 'models.dart';

void main() => runApp(const ServerLessonApp());

class ServerLessonApp extends StatelessWidget {
  const ServerLessonApp({super.key, this.client});
  final http.Client? client;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Задачи с сервером',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    ),
    home: ServerHome(client: client),
  );
}

enum Screen { loading, login, offline, tasks }

class ServerHome extends StatefulWidget {
  const ServerHome({super.key, this.client});
  final http.Client? client;
  @override
  State<ServerHome> createState() => _ServerHomeState();
}

class _ServerHomeState extends State<ServerHome> {
  late final http.Client httpClient = widget.client ?? http.Client();
  final store = SessionStore();
  late final api = ApiClient(httpClient);
  late final serverController = TextEditingController(
    text: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://localhost:8000',
  );
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final taskController = TextEditingController();
  Screen screen = Screen.loading;
  SessionData? session;
  UserData? user;
  String? message;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    restore();
  }

  // Пароль не сохраняется: при старте читаем токен и проверяем его на сервере.
  Future<void> restore() async {
    setState(() {
      screen = Screen.loading;
      message = null;
    });
    try {
      session = await store.load();
      if (!mounted) return;
      if (session == null) {
        setState(() => screen = Screen.login);
        return;
      }
      serverController.text = session!.server;
      final loadedUser = await api.getUser(session!);
      if (!mounted) return;
      setState(() {
        user = loadedUser;
        screen = Screen.tasks;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.status == 401) {
        await forgetSession('Сессия истекла. Войдите снова.');
      } else {
        setState(() {
          message = error.message;
          screen = Screen.offline;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          message = 'Не удалось прочитать сессию или данные сервера.';
          screen = Screen.offline;
        });
      }
    }
  }

  // В офлайне можно удалить только локальный токен, не обращаясь к серверу.
  Future<void> forgetSession([String? notice]) async {
    try {
      await store.clear();
      if (!mounted) return;
      setState(() {
        session = null;
        user = null;
        message = notice;
        screen = Screen.login;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          message = 'Не удалось удалить локальную сессию.';
          screen = Screen.offline;
        });
      }
    }
  }

  Future<void> authenticate({required bool register}) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final result = await api.authenticate(
        serverController.text,
        usernameController.text.trim(),
        passwordController.text,
        register: register,
      );
      await store.save(result.$1);
      if (!mounted) return;
      passwordController.clear();
      setState(() {
        session = result.$1;
        user = result.$2;
        screen = Screen.tasks;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => message = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => message = 'Не удалось обработать ответ или сохранить сессию.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // Один обработчик для загрузки, создания, изменения и удаления задачи.
  Future<void> changeUser(
    Future<UserData> Function(SessionData) action, {
    bool clearInput = false,
  }) async {
    if (busy || session == null) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final updated = await action(session!);
      if (!mounted) return;
      if (clearInput) taskController.clear();
      setState(() => user = updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.status == 401) {
        await forgetSession('Сессия больше не действует. Войдите снова.');
      } else {
        setState(() => message = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Не удалось обработать ответ сервера.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    if (busy || session == null) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await api.logout(session!);
      if (!mounted) return;
      await forgetSession('Вы вышли из аккаунта.');
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.status == 401) {
        await forgetSession('Сессия больше не действует.');
      } else {
        setState(() => message = error.message);
      }
    } catch (_) {
      if (mounted) setState(() => message = 'Не удалось выйти из аккаунта.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    if (widget.client == null) httpClient.close();
    serverController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Задачи с сервером'),
      actions: [
        if (screen == Screen.tasks) ...[
          IconButton(
            tooltip: 'Обновить',
            onPressed: busy ? null : () => changeUser(api.getUser),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Выйти',
            onPressed: busy ? null : logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: switch (screen) {
          Screen.loading => const Center(child: CircularProgressIndicator()),
          Screen.login => loginView(),
          Screen.offline => offlineView(),
          Screen.tasks => tasksView(),
        },
      ),
    ),
  );

  Widget messageView() => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            message!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );

  Widget loginView() => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Вход или регистрация',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Сначала запустите учебный Python-сервер. Для регистрации придумайте имя и пароль.',
        ),
        const SizedBox(height: 20),
        messageView(),
        TextField(
          controller: serverController,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Адрес сервера',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: usernameController,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Имя пользователя',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: passwordController,
          obscureText: true,
          maxLength: 128,
          decoration: const InputDecoration(
            labelText: 'Пароль (от 4 символов)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: busy ? null : () => authenticate(register: false),
              child: const Text('Войти'),
            ),
            OutlinedButton(
              onPressed: busy ? null : () => authenticate(register: true),
              child: const Text('Зарегистрироваться'),
            ),
            if (busy) const CircularProgressIndicator(),
          ],
        ),
      ],
    ),
  );

  Widget offlineView() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Не удалось восстановить вход',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        messageView(),
        const Text(
          'Сохранённый вход не удалён. Проверьте сервер и повторите попытку.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(onPressed: restore, child: const Text('Повторить')),
            OutlinedButton(
              onPressed: () => forgetSession('Локальные данные входа удалены.'),
              child: const Text('Удалить локальный вход'),
            ),
          ],
        ),
      ],
    ),
  );

  Widget tasksView() {
    final current = user!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Пользователь: ${current.username}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('Сервер: ${session!.server}'),
              const SizedBox(height: 8),
              Text(
                'Выполнено: ${current.tasks.where((task) => task.done).length} из ${current.tasks.length}',
              ),
              const SizedBox(height: 12),
              messageView(),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: taskController,
                      enabled: !busy,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        labelText: 'Новая задача',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Добавить задачу',
                    onPressed: busy
                        ? null
                        : () {
                            final title = taskController.text.trim();
                            if (title.isEmpty) {
                              setState(
                                () => message = 'Введите название задачи.',
                              );
                              return;
                            }
                            changeUser(
                              (session) => api.addTask(session, title),
                              clearInput: true,
                            );
                          },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (busy) const LinearProgressIndicator(),
            ],
          ),
        ),
        Expanded(
          child: current.tasks.isEmpty
              ? const Center(child: Text('Задач пока нет. Добавьте первую!'))
              : ListView.builder(
                  itemCount: current.tasks.length,
                  itemBuilder: (context, index) {
                    final task = current.tasks[index];
                    return CheckboxListTile(
                      value: task.done,
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      onChanged: busy
                          ? null
                          : (value) => changeUser(
                              (session) =>
                                  api.updateTask(session, task, value ?? false),
                            ),
                      secondary: IconButton(
                        tooltip: 'Удалить задачу',
                        onPressed: busy
                            ? null
                            : () => changeUser(
                                (session) => api.deleteTask(session, task),
                              ),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
