import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../demo_page.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});
  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Навигация',
    description: 'Разные способы перемещаться между разделами приложения.',
    children: [
      DemoSection(
        title: 'Navigator и MaterialPageRoute',
        description:
            'Новый экран помещается поверх текущего; стрелка возвращает назад.',
        child: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Новый экран')),
                body: const Center(child: Text('Вы перешли на новый экран!')),
              ),
            ),
          ),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Открыть экран'),
        ),
      ),
      DemoSection(
        title: 'TabBar и TabBarView',
        description: 'Вкладки переключаются нажатием или свайпом.',
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Первый'),
                  Tab(text: 'Второй'),
                  Tab(text: 'Третий'),
                ],
              ),
              SizedBox(
                height: 100,
                child: TabBarView(
                  children: [
                    for (final text in [
                      'Содержимое первой вкладки',
                      'Содержимое второй вкладки',
                      'Содержимое третьей вкладки',
                    ])
                      Center(child: Text(text)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      DemoSection(
        title: 'NavigationBar',
        description: 'Нижняя панель для основных разделов.',
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                ['Главная', 'Поиск', 'Профиль'][selected],
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (value) =>
                  setState(() => selected = value),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Главная',
                ),
                NavigationDestination(icon: Icon(Icons.search), label: 'Поиск'),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Профиль',
                ),
              ],
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Drawer',
        description: 'Выдвижное меню обычно располагается сбоку экрана.',
        child: OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (routeContext) => Scaffold(
                appBar: AppBar(title: const Text('Пример меню')),
                drawer: Drawer(
                  child: SafeArea(
                    child: Column(
                      children: [
                        const DrawerHeader(
                          child: Center(child: Text('Меню приложения')),
                        ),
                        ListTile(
                          leading: const Icon(Icons.home_outlined),
                          title: const Text('Главная'),
                          onTap: () => Navigator.pop(routeContext),
                        ),
                      ],
                    ),
                  ),
                ),
                body: const Center(child: Text('Откройте меню слева вверху.')),
              ),
            ),
          ),
          icon: const Icon(Icons.menu),
          label: const Text('Посмотреть меню'),
        ),
      ),
    ],
  );
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  String result = 'Пока ничего не выбрано';

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Сообщения и окна',
    description:
        'Показывайте пользователю результат действия и запрашивайте данные.',
    children: [
      DemoSection(
        title: 'SnackBar и MaterialBanner',
        description: 'Короткое сообщение снизу или баннер сверху.',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Изменения сохранены')),
                ),
              child: const Text('Показать сообщение'),
            ),
            OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentMaterialBanner()
                ..showMaterialBanner(
                  MaterialBanner(
                    content: const Text('Это пример баннера.'),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            ScaffoldMessenger.of(context)
                                .hideCurrentMaterialBanner(),
                        child: const Text('Закрыть'),
                      ),
                    ],
                  ),
                ),
              child: const Text('Показать баннер'),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'AlertDialog и BottomSheet',
        description: 'Диалоговое окно и панель, появляющаяся снизу.',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () async {
                final answer = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Продолжить?'),
                    content: const Text('Это пример диалогового окна.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Отмена'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Да'),
                      ),
                    ],
                  ),
                );
                if (mounted && answer != null) {
                  setState(
                    () => result = answer
                        ? 'Вы выбрали «Да»'
                        : 'Вы выбрали «Отмена»',
                  );
                }
              },
              child: const Text('Открыть диалог'),
            ),
            OutlinedButton(
              onPressed: () async {
                final answer = await showModalBottomSheet<String>(
                  context: context,
                  builder: (sheetContext) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ListTile(title: Text('Выберите действие')),
                        ListTile(
                          leading: const Icon(Icons.share),
                          title: const Text('Поделиться'),
                          onTap: () =>
                              Navigator.pop(sheetContext, 'Поделиться'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.bookmark_outline),
                          title: const Text('Сохранить'),
                          onTap: () => Navigator.pop(sheetContext, 'Сохранить'),
                        ),
                      ],
                    ),
                  ),
                );
                if (mounted && answer != null) {
                  setState(() => result = 'Выбрано: $answer');
                }
              },
              child: const Text('Открыть панель'),
            ),
            Text(result),
          ],
        ),
      ),
      DemoSection(
        title: 'Выбор даты и времени',
        description: 'Готовые системные диалоги локализованы на русский язык.',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (mounted && date != null) {
                  setState(
                    () =>
                        result = 'Дата: ${date.day}.${date.month}.${date.year}',
                  );
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: const Text('Выбрать дату'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (mounted && time != null) {
                  setState(() => result = 'Время: ${time.format(context)}');
                }
              },
              icon: const Icon(Icons.schedule),
              label: const Text('Выбрать время'),
            ),
            Text(result),
          ],
        ),
      ),
      const DemoSection(
        title: 'Индикаторы загрузки',
        description: 'Неопределённая загрузка и известный прогресс.',
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            LinearProgressIndicator(value: 0.65),
            SizedBox(height: 8),
            Text('Выполнено 65%'),
          ],
        ),
      ),
    ],
  );
}

class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});
  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage> {
  bool expanded = false;
  bool visible = true;
  int taps = 0;
  bool accepted = false;

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Анимация и жесты',
    description:
        'Flutter умеет плавно менять свойства и обрабатывать прикосновения.',
    children: [
      DemoSection(
        title: 'AnimatedContainer',
        description: 'Размер, цвет и скругление плавно меняются при нажатии.',
        child: Column(
          children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: expanded ? 220 : 100,
                height: expanded ? 100 : 70,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: expanded ? Colors.teal : Colors.deepPurple,
                  borderRadius: BorderRadius.circular(expanded ? 40 : 12),
                ),
                child: const Text(
                  'Привет!',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => setState(() => expanded = !expanded),
              child: const Text('Изменить форму'),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'AnimatedOpacity',
        description: 'Плавное появление и исчезновение.',
        child: Column(
          children: [
            AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 500),
              child: const FlutterLogo(size: 72),
            ),
            TextButton(
              onPressed: () => setState(() => visible = !visible),
              child: Text(visible ? 'Скрыть' : 'Показать'),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'GestureDetector и InkWell',
        description:
            'Нажатие и долгое нажатие; InkWell добавляет визуальный отклик.',
        child: Column(
          children: [
            GestureDetector(
              onTap: () => setState(() => taps++),
              onLongPress: () => setState(() => taps = 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Нажатий: $taps · удерживайте для сброса'),
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => taps++),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('Нажмите для эффекта волны')),
                ),
              ),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Draggable и DragTarget',
        description: 'Перетащите кружок на область справа.',
        child: Row(
          children: [
            Draggable<String>(
              data: 'звезда',
              feedback: const CircleAvatar(radius: 28, child: Icon(Icons.star)),
              childWhenDragging: const CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.star),
              ),
              child: const CircleAvatar(radius: 28, child: Icon(Icons.star)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DragTarget<String>(
                onAcceptWithDetails: (_) => setState(() => accepted = true),
                builder: (context, candidates, rejected) => Container(
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: candidates.isNotEmpty
                        ? Colors.teal.shade200
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(accepted ? 'Получено!' : 'Перетащите сюда'),
                ),
              ),
            ),
            if (accepted)
              IconButton(
                onPressed: () => setState(() => accepted = false),
                tooltip: 'Сбросить',
                icon: const Icon(Icons.restart_alt),
              ),
          ],
        ),
      ),
    ],
  );
}

class CupertinoPage extends StatefulWidget {
  const CupertinoPage({super.key});
  @override
  State<CupertinoPage> createState() => _CupertinoPageState();
}

class _CupertinoPageState extends State<CupertinoPage> {
  bool enabled = true;
  double value = 0.5;
  int selection = 0;

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Стиль iOS',
    description:
        'Cupertino-виджеты повторяют привычный внешний вид элементов iOS.',
    children: [
      DemoSection(
        title: 'CupertinoButton и CupertinoSwitch',
        description: 'Кнопка, переключатель и ползунок в стиле iOS.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CupertinoButton.filled(
              onPressed: () => showCupertinoDialog<void>(
                context: context,
                builder: (dialogContext) => CupertinoAlertDialog(
                  title: const Text('Привет!'),
                  content: const Text('Это диалог в стиле iOS.'),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Понятно'),
                    ),
                  ],
                ),
              ),
              child: const Text('Открыть диалог'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CupertinoSwitch(
                  value: enabled,
                  onChanged: (next) => setState(() => enabled = next),
                ),
                const SizedBox(width: 12),
                Text(enabled ? 'Включено' : 'Выключено'),
              ],
            ),
            CupertinoSlider(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'CupertinoTextField и сегменты',
        description: 'Поле ввода и переключатель разделов.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CupertinoTextField(
              placeholder: 'Введите текст',
              padding: EdgeInsets.all(12),
            ),
            const SizedBox(height: 16),
            CupertinoSlidingSegmentedControl<int>(
              groupValue: selection,
              children: const {0: Text('Первый'), 1: Text('Второй')},
              onValueChanged: (next) {
                if (next != null) setState(() => selection = next);
              },
            ),
            const SizedBox(height: 8),
            Text('Выбран раздел: ${selection + 1}'),
          ],
        ),
      ),
      DemoSection(
        title: 'CupertinoActivityIndicator',
        description: 'Индикатор выполнения в стиле iOS.',
        child: const CupertinoActivityIndicator(radius: 16),
      ),
    ],
  );
}
