import 'package:flutter/material.dart';

import '01_model.dart';
import '02_hranilische.dart';

void main() => runApp(const MoiZadachi());

class MoiZadachi extends StatefulWidget {
  const MoiZadachi({super.key});
  @override
  State<MoiZadachi> createState() => _MoiZadachiState();
}

class _MoiZadachiState extends State<MoiZadachi> {
  final storage = Hranilische();
  final controller = TextEditingController();
  List<Zadacha> tasks = [];
  bool darkTheme = false;
  bool loading = true;
  bool loadError = false;
  bool saveError = false;
  Future<void> saveQueue = Future.value();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      loadError = false;
    });
    try {
      final data = await storage.load();
      if (!mounted) return;
      setState(() {
        tasks = data.tasks;
        darkTheme = data.darkTheme;
      });
    } catch (_) {
      if (mounted) setState(() => loadError = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Сохраняем снимки последовательно: быстрая серия нажатий не перепутает порядок записей.
  void save() {
    final snapshot = DannyePrilozheniya(
      tasks: List.of(tasks),
      darkTheme: darkTheme,
    );
    saveQueue = saveQueue.then((_) async {
      try {
        await storage.save(snapshot);
        if (mounted) setState(() => saveError = false);
      } catch (_) {
        if (mounted) setState(() => saveError = true);
      }
    });
  }

  void addTask() {
    final title = controller.text.trim();
    if (title.isEmpty) return;
    setState(() => tasks = [...tasks, Zadacha(title: title)]);
    controller.clear();
    save();
  }

  void changeTheme(bool value) {
    setState(() => darkTheme = value);
    save();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Мои задачи',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.dark,
      ),
    ),
    themeMode: darkTheme ? ThemeMode.dark : ThemeMode.light,
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Мои задачи'),
          actions: [
            IconButton(
              tooltip: 'Настройки',
              onPressed: loading || loadError
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EkranNastroek(
                          initialDarkTheme: darkTheme,
                          onChanged: changeTheme,
                        ),
                      ),
                    ),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : loadError
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Не удалось прочитать сохранённые данные.'),
                    TextButton(
                      onPressed: load,
                      child: const Text('Попробовать снова'),
                    ),
                  ],
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Column(
                    children: [
                      if (saveError)
                        MaterialBanner(
                          content: const Text(
                            'Не удалось сохранить изменения.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: save,
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                onSubmitted: (_) => addTask(),
                                decoration: const InputDecoration(
                                  labelText: 'Новая задача',
                                  hintText: 'Например, изучить JSON',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              onPressed: addTask,
                              tooltip: 'Добавить задачу',
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Выполнено: ${tasks.where((task) => task.done).length} из ${tasks.length}',
                          ),
                        ),
                      ),
                      Expanded(
                        child: tasks.isEmpty
                            ? const Center(
                                child: Text('Задач пока нет. Добавьте первую!'),
                              )
                            : ListView.builder(
                                itemCount: tasks.length,
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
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
                                    onChanged: (value) {
                                      setState(
                                        () => tasks[index] = task
                                            .sNovymStatusom(value ?? false),
                                      );
                                      save();
                                    },
                                    secondary: IconButton(
                                      tooltip: 'Удалить задачу',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () {
                                        setState(() => tasks.removeAt(index));
                                        save();
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}

class EkranNastroek extends StatefulWidget {
  const EkranNastroek({
    super.key,
    required this.initialDarkTheme,
    required this.onChanged,
  });
  final bool initialDarkTheme;
  final ValueChanged<bool> onChanged;

  @override
  State<EkranNastroek> createState() => _EkranNastroekState();
}

class _EkranNastroekState extends State<EkranNastroek> {
  late bool darkTheme = widget.initialDarkTheme;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Настройки')),
    body: SwitchListTile(
      title: const Text('Тёмная тема'),
      subtitle: const Text('Настройка сохраняется на устройстве'),
      value: darkTheme,
      onChanged: (value) {
        setState(() => darkTheme = value);
        widget.onChanged(value);
      },
    ),
  );
}
