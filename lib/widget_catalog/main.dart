import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/basics.dart';
import 'screens/controls.dart';
import 'screens/interaction.dart';

void main() => runApp(const WidgetCatalogApp());

class WidgetCatalogApp extends StatefulWidget {
  const WidgetCatalogApp({super.key});

  @override
  State<WidgetCatalogApp> createState() => _WidgetCatalogAppState();
}

class _WidgetCatalogAppState extends State<WidgetCatalogApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff6750a4),
        brightness: brightness,
      ),
    );

    return MaterialApp(
      title: 'Атлас виджетов Flutter',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: _mode,
      home: CatalogHome(
        mode: _mode,
        onThemeChanged: (mode) => setState(() => _mode = mode),
      ),
    );
  }
}

class CatalogEntry {
  const CatalogEntry(this.title, this.description, this.icon, this.builder);
  final String title;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;
}

final _entries = <CatalogEntry>[
  CatalogEntry(
    'Текст и оформление',
    'Шрифты, цвета, значки и изображения',
    Icons.palette_outlined,
    (_) => const AppearancePage(),
  ),
  CatalogEntry(
    'Компоновка',
    'Строки, столбцы, отступы и слои',
    Icons.dashboard_customize_outlined,
    (_) => const LayoutPage(),
  ),
  CatalogEntry(
    'Кнопки',
    'Варианты кнопок и действия',
    Icons.touch_app_outlined,
    (_) => const ButtonsPage(),
  ),
  CatalogEntry(
    'Ввод и выбор',
    'Поля, переключатели, ползунки и формы',
    Icons.tune_outlined,
    (_) => const InputsPage(),
  ),
  CatalogEntry(
    'Списки и прокрутка',
    'Списки, сетки, раскрывающиеся блоки',
    Icons.view_list_outlined,
    (_) => const ListsPage(),
  ),
  CatalogEntry(
    'Навигация',
    'Вкладки, переходы и нижняя панель',
    Icons.explore_outlined,
    (_) => const NavigationPage(),
  ),
  CatalogEntry(
    'Сообщения и окна',
    'Диалоги, уведомления, выбор даты',
    Icons.chat_bubble_outline,
    (_) => const FeedbackPage(),
  ),
  CatalogEntry(
    'Анимация и жесты',
    'Движение, нажатия и перетаскивание',
    Icons.animation_outlined,
    (_) => const AnimationPage(),
  ),
  CatalogEntry(
    'Стиль iOS',
    'Виджеты семейства Cupertino',
    Icons.phone_iphone,
    (_) => const CupertinoPage(),
  ),
];

class CatalogHome extends StatefulWidget {
  const CatalogHome({
    super.key,
    required this.mode,
    required this.onThemeChanged,
  });
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<CatalogHome> createState() => _CatalogHomeState();
}

class _CatalogHomeState extends State<CatalogHome> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entries = _entries
        .where(
          (entry) => '${entry.title} ${entry.description}'
              .toLowerCase()
              .contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Атлас виджетов'),
        actions: [
          PopupMenuButton<ThemeMode>(
            tooltip: 'Тема приложения',
            initialValue: widget.mode,
            onSelected: widget.onThemeChanged,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('Как в системе'),
              ),
              PopupMenuItem(
                value: ThemeMode.light,
                child: Text('Светлая тема'),
              ),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Тёмная тема')),
            ],
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: colors.onPrimaryContainer,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Изучаем Flutter на примерах',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Открывайте разделы, нажимайте на элементы и меняйте настройки. Названия виджетов помогут найти их в исходном коде.',
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Поиск по разделам',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() => _query = value),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Разделы · ${entries.length}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              if (entries.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Ничего не найдено. Попробуйте другой запрос.',
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.crossAxisExtent >= 700
                          ? 2
                          : 1;
                      return SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final entry = entries[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: entry.builder),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                          colors.secondaryContainer,
                                      child: Icon(
                                        entry.icon,
                                        color: colors.onSecondaryContainer,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            entry.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }, childCount: entries.length),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisExtent: 140,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 8,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
