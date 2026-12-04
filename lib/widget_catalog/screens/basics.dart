import 'package:flutter/material.dart';

import '../demo_page.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Текст и оформление',
    description:
        'Внешний вид задаётся свойствами виджетов и общей темой приложения.',
    children: [
      DemoSection(
        title: 'Text и TextStyle',
        description:
            'Размер, насыщенность, цвет, интервал и оформление текста.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Крупный заголовок',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text(
              'Жирный цветной текст',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const Text(
              'Курсив и подчёркивание',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 8),
            const Text.rich(
              TextSpan(
                text: 'Один текст — ',
                children: [
                  TextSpan(
                    text: 'разные стили',
                    style: TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: ' с помощью TextSpan.'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const SelectableText('Этот текст можно выделить и скопировать.'),
          ],
        ),
      ),
      DemoSection(
        title: 'Icon и CircleAvatar',
        description: 'Встроенные значки Material и круглые аватары.',
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.favorite, color: Colors.pink, size: 36),
            const Icon(Icons.star, color: Colors.amber, size: 44),
            const Icon(Icons.home_outlined, size: 32),
            const CircleAvatar(child: Text('АБ')),
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
              child: const Icon(Icons.person),
            ),
            const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_outlined, size: 32),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Container и BoxDecoration',
        description: 'Цвет, градиент, рамка, скругление и тень.',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            Container(
              width: 120,
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Скругление',
                style: TextStyle(color: Colors.white),
              ),
            ),
            Container(
              width: 120,
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.deepPurple, Colors.pink],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 2,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Text(
                'Градиент',
                style: TextStyle(color: Colors.white),
              ),
            ),
            Container(
              width: 120,
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text('Рамка'),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Image и FlutterLogo',
        description: 'Изображение загружается из сети;',
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const FlutterLogo(size: 80),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                'https://picsum.photos/240/160',
                width: 120,
                height: 80,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const SizedBox(
                        width: 120,
                        height: 80,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                errorBuilder: (context, error, stack) => Container(
                  width: 120,
                  height: 80,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: const Text('Нет сети'),
                ),
              ),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Card, Chip и Divider',
        description: 'Готовые поверхности, метки и разделители.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Wrap(
              spacing: 8,
              children: [
                Chip(avatar: Icon(Icons.tag), label: Text('Метка')),
                Chip(label: Text('Flutter')),
              ],
            ),
            const Divider(),
            Card.filled(
              child: const ListTile(
                leading: Icon(Icons.lightbulb_outline),
                title: Text('Карточка'),
                subtitle: Text('Карточки.'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class LayoutPage extends StatelessWidget {
  const LayoutPage({super.key});

  Widget block(String text, Color color, {double? width}) => Container(
    width: width,
    padding: const EdgeInsets.all(12),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text, style: const TextStyle(color: Colors.white)),
  );

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Компоновка',
    description:
        'Виджеты компоновки определяют размеры и расположение своих потомков.',
    children: [
      DemoSection(
        title: 'Row, Column и Expanded',
        description: 'Строка и столбец располагают элементы по осям; Expanded делит свободное место.',
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: block('1 часть', Colors.indigo)),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: block('2 части', Colors.teal)),
              ],
            ),
            const SizedBox(height: 8),
            block('Следующая строка', Colors.blueGrey),
          ],
        ),
      ),
      DemoSection(
        title: 'Wrap',
        description:
            'Элементы автоматически переносятся, когда им не хватает ширины.',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final label in [
              'Дизайн',
              'Разработка',
              'Анимация',
              'Виджеты',
              'Flutter',
            ])
              Chip(label: Text(label)),
          ],
        ),
      ),
      DemoSection(
        title: 'Stack, Positioned и Align',
        description: 'Stack накладывает элементы друг на друга.',
        child: SizedBox(
          height: 140,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.center,
                child: Text(
                  'По центру',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
              const Positioned(
                top: 12,
                right: 12,
                child: CircleAvatar(child: Icon(Icons.star)),
              ),
              const Positioned(
                bottom: 12,
                left: 12,
                child: Text(
                  'Снизу слева',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
      DemoSection(
        title: 'Padding, Center и SizedBox',
        description: 'Отступ, выравнивание и заданный размер.',
        child: Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: SizedBox(
                width: 160,
                child: block('Отступ 24', Colors.deepPurple),
              ),
            ),
          ),
        ),
      ),
      DemoSection(
        title: 'AspectRatio и FittedBox',
        description: 'Фиксированное соотношение сторон и подгонка содержимого.',
        child: Row(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: Colors.teal.shade100,
                  alignment: Alignment.center,
                  child: const Text(
                    '16 : 9',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(child: FittedBox(child: Text('Текст по ширине'))),
          ],
        ),
      ),
    ],
  );
}
