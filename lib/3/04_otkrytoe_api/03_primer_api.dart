import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '01_post.dart';
import '02_api_service.dart';

void main() => runApp(const MaterialApp(home: EkranApi()));

class EkranApi extends StatefulWidget {
  const EkranApi({super.key});
  @override
  State<EkranApi> createState() => _EkranApiState();
}

class _EkranApiState extends State<EkranApi> {
  final client = http.Client();
  Post? post;
  String? error;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ApiService(client).loadPost();
      // Экран могли закрыть, пока запрос выполнялся.
      if (!mounted) return;
      setState(() => post = result);
    } on TimeoutException {
      if (mounted) {
        setState(() => error = 'Время ожидания истекло. Попробуйте ещё раз.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Не удалось получить данные. Проверьте сеть и попробуйте ещё раз.',
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Пример открытого API')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JSONPlaceholder возвращает учебную публикацию. Текст публикации предоставляется сервисом на английском языке.',
              ),
              const SizedBox(height: 24),
              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              else if (post != null) ...[
                Text(
                  'Публикация № ${post!.id}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  post!.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(post!.body),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: loading ? null : load,
                icon: const Icon(Icons.refresh),
                label: const Text('Загрузить снова'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
