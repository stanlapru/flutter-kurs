import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const MaterialApp(home: Schetchik()));

// StatefulWidget описывает виджет, а State хранит данные между перестроениями.
class Schetchik extends StatefulWidget {
  const Schetchik({super.key});

  @override
  State<Schetchik> createState() => _SchetchikState();
}

class _SchetchikState extends State<Schetchik> {
  int count = 0;

  void increment() {
    // setState сообщает Flutter, что интерфейс нужно построить заново.
    setState(() => count++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Счётчик')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Количество нажатий:'),
          Text('$count', style: GoogleFonts.lato()),
          const SizedBox(height: 16),
          FilledButton(onPressed: increment, child: Text('Увеличить', style: GoogleFonts.oswald())),
        ],
      ),
    ),
  );
}
