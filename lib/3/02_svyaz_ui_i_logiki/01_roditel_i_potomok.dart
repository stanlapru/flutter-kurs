import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: EkranNastroeniya()));

// Родитель владеет состоянием и передаёт его вниз через конструктор.
class EkranNastroeniya extends StatefulWidget {
  const EkranNastroeniya({super.key});
  @override
  State<EkranNastroeniya> createState() => _EkranNastroeniyaState();
}

class _EkranNastroeniyaState extends State<EkranNastroeniya> {
  int level = 0;

  void changeLevel(int difference) {
    setState(() => level = (level + difference).clamp(0, 10));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Состояние и обратные вызовы')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Данные идут вниз, обработчики действий — тоже через параметры.
          KartochkaNastroeniya(level: level),
          const SizedBox(height: 16),
          KnopkiNastroeniya(
            onDecrease: () => changeLevel(-1),
            onIncrease: () => changeLevel(1),
          ),
        ],
      ),
    ),
  );
}

// Stateless-потомки могут меняться, когда родитель передаёт новые параметры.
class KartochkaNastroeniya extends StatelessWidget {
  const KartochkaNastroeniya({super.key, required this.level});
  final int level;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        'Уровень настроения: $level',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );
}

class KnopkiNastroeniya extends StatelessWidget {
  const KnopkiNastroeniya({
    super.key,
    required this.onDecrease,
    required this.onIncrease,
  });
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    children: [
      OutlinedButton(onPressed: onDecrease, child: const Text('Уменьшить')),
      FilledButton(onPressed: onIncrease, child: const Text('Увеличить')),
    ],
  );
}
