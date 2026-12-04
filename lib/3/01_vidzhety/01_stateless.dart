import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PrimerStateless()));

// Этот виджет получает данные извне и сам не хранит изменяемое состояние.
class Privetstvie extends StatelessWidget {
  const Privetstvie({super.key, required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) =>
      Text('Привет, $name!', style: Theme.of(context).textTheme.headlineMedium);
}

class PrimerStateless extends StatelessWidget {
  const PrimerStateless({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Privetstvie(name: 'начинающий разработчик')),
  );
}
