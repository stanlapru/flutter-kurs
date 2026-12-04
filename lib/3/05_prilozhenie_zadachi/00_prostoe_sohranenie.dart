import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MaterialApp(home: PrimerSohraneniya()));

class PrimerSohraneniya extends StatefulWidget {
  const PrimerSohraneniya({super.key});

  @override
  State<PrimerSohraneniya> createState() => _PrimerSohraneniyaState();
}

class _PrimerSohraneniyaState extends State<PrimerSohraneniya> {
  final controller = TextEditingController();
  bool loading = true;
  bool saving = false;
  bool loadError = false;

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
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      // Если значение ещё не сохранено, используем пустую строку.
      controller.text = preferences.getString('lesson3_name') ?? '';
    } catch (_) {
      if (mounted) setState(() => loadError = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> save() async {
    final name = controller.text.trim();
    setState(() => saving = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      final success = await preferences.setString('lesson3_name', name);
      if (!success) throw Exception('Ошибка записи');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Имя сохранено')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Не удалось сохранить имя')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Простое сохранение')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: loading
              ? const CircularProgressIndicator()
              : loadError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Не удалось прочитать данные.'),
                    TextButton(
                      onPressed: load,
                      child: const Text('Попробовать снова'),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Ваше имя',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saving ? null : save,
                      child: const Text('Сохранить'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Остановите приложение и запустите снова, чтобы проверить сохранение.',
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}
