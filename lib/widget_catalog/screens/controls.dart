import 'package:flutter/material.dart';

import '../demo_page.dart';

class ButtonsPage extends StatefulWidget {
  const ButtonsPage({super.key});
  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  int count = 0;
  bool favorite = false;

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Кнопки',
    description:
        'Нажмите на разные кнопки и посмотрите, как меняется состояние экрана.',
    children: [
      DemoSection(
        title: 'Кнопки Material',
        description:
            'FilledButton, ElevatedButton, OutlinedButton и TextButton.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Нажатий: $count',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => setState(() => count++),
                  child: const Text('Заливка'),
                ),
                FilledButton.tonal(
                  onPressed: () => setState(() => count++),
                  child: const Text('Мягкая заливка'),
                ),
                ElevatedButton(
                  onPressed: () => setState(() => count++),
                  child: const Text('С тенью'),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => count++),
                  child: const Text('С рамкой'),
                ),
                TextButton(
                  onPressed: () => setState(() => count++),
                  child: const Text('Текстовая'),
                ),
                const FilledButton(onPressed: null, child: Text('Недоступна')),
              ],
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'IconButton и FloatingActionButton',
        description:
            'Компактные действия со значками; tooltip объясняет их назначение.',
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton.filledTonal(
              onPressed: () => setState(() => favorite = !favorite),
              tooltip: favorite ? 'Убрать из избранного' : 'В избранное',
              icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
            ),
            FloatingActionButton(
              heroTag: null,
              onPressed: () => setState(() => count++),
              tooltip: 'Добавить',
              child: const Icon(Icons.add),
            ),
            FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => setState(() => count = 0),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Сбросить'),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'ButtonStyle',
        description: 'Собственный цвет, форма и внутренние отступы.',
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => setState(() => count++),
          icon: const Icon(Icons.rocket_launch),
          label: const Text('Поехали!'),
        ),
      ),
    ],
  );
}

class InputsPage extends StatefulWidget {
  const InputsPage({super.key});
  @override
  State<InputsPage> createState() => _InputsPageState();
}

class _InputsPageState extends State<InputsPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  bool checked = true;
  bool switched = false;
  double volume = 40;
  RangeValues range = const RangeValues(20, 70);
  String choice = 'Кошка';
  String segment = 'День';
  bool chip = false;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Ввод и выбор',
    description: 'Изменения сразу отражаются на экране благодаря состоянию StatefulWidget.',
    children: [
      DemoSection(
        title: 'Form и TextFormField',
        description: 'Поле ввода с проверкой перед отправкой.',
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  hintText: 'Например, Анна',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введите имя'
                    : null,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Привет, ${nameController.text.trim()}!'),
                      ),
                    );
                  }
                },
                child: const Text('Поздороваться'),
              ),
            ],
          ),
        ),
      ),
      DemoSection(
        title: 'Checkbox и Switch',
        description: 'Флажок и переключатель для независимых настроек.',
        child: Column(
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Получать новости'),
              value: checked,
              onChanged: (value) => setState(() => checked = value ?? false),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Уведомления'),
              subtitle: Text(switched ? 'Включены' : 'Выключены'),
              value: switched,
              onChanged: (value) => setState(() => switched = value),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'Slider и RangeSlider',
        description: 'Выбор одного значения или диапазона.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Громкость: ${volume.round()}'),
            Slider(
              value: volume,
              min: 0,
              max: 100,
              divisions: 10,
              label: '${volume.round()}',
              onChanged: (value) => setState(() => volume = value),
            ),
            Text('Диапазон: ${range.start.round()}–${range.end.round()}'),
            RangeSlider(
              values: range,
              min: 0,
              max: 100,
              divisions: 10,
              labels: RangeLabels(
                '${range.start.round()}',
                '${range.end.round()}',
              ),
              onChanged: (value) => setState(() => range = value),
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'DropdownButton и SegmentedButton',
        description: 'Выбор одного варианта из списка или группы.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<String>(
              value: choice,
              isExpanded: true,
              items: const ['Кошка', 'Собака', 'Попугай']
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => choice = value!),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'День',
                  label: Text('День'),
                  icon: Icon(Icons.wb_sunny_outlined),
                ),
                ButtonSegment(
                  value: 'Ночь',
                  label: Text('Ночь'),
                  icon: Icon(Icons.nightlight_outlined),
                ),
              ],
              selected: {segment},
              onSelectionChanged: (value) =>
                  setState(() => segment = value.first),
            ),
            const SizedBox(height: 12),
            FilterChip(
              label: const Text('Только избранное'),
              selected: chip,
              onSelected: (value) => setState(() => chip = value),
            ),
          ],
        ),
      ),
    ],
  );
}

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Списки и прокрутка',
    description: 'Коллекции можно отображать списком, сеткой и раскрывающимися разделами.',
    children: [
      DemoSection(
        title: 'ListTile и ListView',
        description: 'Список с иконками, подписями и разделителями.',
        child: SizedBox(
          height: 220,
          child: ListView.separated(
            itemCount: 12,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text('Элемент ${index + 1}'),
              subtitle: const Text('Прокрутите список внутри карточки'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ),
      ),
      DemoSection(
        title: 'GridView',
        description: 'Сетка одинаковых элементов.',
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (context, index) => Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('Ячейка ${index + 1}'),
          ),
        ),
      ),
      DemoSection(
        title: 'ExpansionTile',
        description: 'Нажмите на заголовок, чтобы раскрыть содержимое.',
        child: const Column(
          children: [
            ExpansionTile(
              title: Text('Что такое виджет?'),
              children: [
                ListTile(
                  title: Text('Это строительный блок интерфейса Flutter.'),
                ),
              ],
            ),
            ExpansionTile(
              title: Text('Что такое состояние?'),
              children: [
                ListTile(
                  title: Text(
                    'Это данные, изменение которых может обновлять интерфейс.',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      DemoSection(
        title: 'DataTable',
        description: 'Таблица с заголовками и строками; на узком экране прокручивается горизонтально.',
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Виджет')),
              DataColumn(label: Text('Назначение')),
            ],
            rows: const [
              DataRow(cells: [DataCell(Text('Text')), DataCell(Text('Текст'))]),
              DataRow(cells: [DataCell(Text('Row')), DataCell(Text('Строка'))]),
              DataRow(
                cells: [DataCell(Text('Column')), DataCell(Text('Столбец'))],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
