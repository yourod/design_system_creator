import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

class ListsPreviewPage extends StatefulWidget {
  const ListsPreviewPage({super.key});

  @override
  State<ListsPreviewPage> createState() => _ListsPreviewPageState();
}

class _ListsPreviewPageState extends State<ListsPreviewPage>
    with SingleTickerProviderStateMixin {
  late final material.TabController _tabController;

  bool _checked = true;
  int _radioValue = 1;
  bool _switchValue = true;
  final List<String> _reorderableItems = ['One', 'Two', 'Three'];

  @override
  void initState() {
    super.initState();
    _tabController = material.TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        DefaultWidgetsLocalizations.delegate,
        material.DefaultMaterialLocalizations.delegate,
      ],
      child: material.Theme(
        data: material.ThemeData(
          brightness: theme.brightness,
          colorScheme: material.ColorScheme.fromSeed(
            seedColor: theme.colors.primary,
            brightness: theme.brightness,
          ),
        ),
        child: material.Material(
          type: material.MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lists and Collections',
                style: theme.typography.h1.copyWith(
                  color: theme.colors.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.lg),
              Wrap(
                spacing: theme.spacing.md,
                runSpacing: theme.spacing.md,
                children: [
                  _PreviewTile(
                    label: 'ListView()',
                    child: ListView(
                      children: const [
                        _MiniListRow(label: 'One'),
                        _MiniListRow(label: 'Two'),
                        _MiniListRow(label: 'Three'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'ListView.builder()',
                    child: ListView.builder(
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return _MiniListRow(label: 'Item $index');
                      },
                    ),
                  ),
                  _PreviewTile(
                    label: 'ListView.separated()',
                    child: ListView.separated(
                      itemCount: 4,
                      separatorBuilder: (context, index) {
                        return material.Divider(
                          height: 1,
                          color: theme.colors.textSecondary,
                        );
                      },
                      itemBuilder: (context, index) {
                        return _MiniListRow(label: 'Item $index');
                      },
                    ),
                  ),
                  _PreviewTile(
                    label: 'ListView.custom()',
                    child: ListView.custom(
                      childrenDelegate: SliverChildListDelegate(const [
                        _MiniListRow(label: 'Custom 1'),
                        _MiniListRow(label: 'Custom 2'),
                        _MiniListRow(label: 'Custom 3'),
                      ]),
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView()',
                    child: GridView(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      children: const [
                        _MiniGridCell(label: 'A'),
                        _MiniGridCell(label: 'B'),
                        _MiniGridCell(label: 'C'),
                        _MiniGridCell(label: 'D'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView.builder()',
                    child: GridView.builder(
                      itemCount: 4,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemBuilder: (context, index) {
                        return _MiniGridCell(label: '$index');
                      },
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView.count()',
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      children: const [
                        _MiniGridCell(label: '1'),
                        _MiniGridCell(label: '2'),
                        _MiniGridCell(label: '3'),
                        _MiniGridCell(label: '4'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView.extent()',
                    child: GridView.extent(
                      maxCrossAxisExtent: 80,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      children: const [
                        _MiniGridCell(label: 'A'),
                        _MiniGridCell(label: 'B'),
                        _MiniGridCell(label: 'C'),
                        _MiniGridCell(label: 'D'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView.custom()',
                    child: GridView.custom(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      childrenDelegate: SliverChildListDelegate(const [
                        _MiniGridCell(label: 'C1'),
                        _MiniGridCell(label: 'C2'),
                        _MiniGridCell(label: 'C3'),
                        _MiniGridCell(label: 'C4'),
                      ]),
                    ),
                  ),
                  _PreviewTile(
                    label: 'ListTile',
                    child: const material.ListTile(
                      dense: true,
                      leading: material.Icon(material.Icons.list),
                      title: Text('ListTile'),
                    ),
                  ),
                  _PreviewTile(
                    label: 'CheckboxListTile',
                    child: material.CheckboxListTile(
                      dense: true,
                      title: const Text('Check'),
                      value: _checked,
                      onChanged: _setChecked,
                    ),
                  ),
                  _PreviewTile(
                    label: 'RadioListTile',
                    child: RadioGroup<int>(
                      groupValue: _radioValue,
                      onChanged: _setRadioValue,
                      child: const material.RadioListTile<int>(
                        dense: true,
                        title: Text('Radio'),
                        value: 1,
                      ),
                    ),
                  ),
                  _PreviewTile(
                    label: 'SwitchListTile',
                    child: material.SwitchListTile(
                      dense: true,
                      title: const Text('Switch'),
                      value: _switchValue,
                      onChanged: _setSwitchValue,
                    ),
                  ),
                  _PreviewTile(
                    label: 'ExpansionTile',
                    child: const material.ExpansionTile(
                      initiallyExpanded: true,
                      title: Text('More'),
                      children: [_MiniListRow(label: 'Child')],
                    ),
                  ),
                  _PreviewTile(
                    label: 'AboutListTile',
                    child: const material.AboutListTile(
                      dense: true,
                      icon: material.Icon(material.Icons.info),
                      child: Text('About'),
                    ),
                  ),
                  _PreviewTile(
                    label: 'ReorderableListView',
                    child: material.ReorderableListView(
                      onReorderItem: _reorderItems,
                      children: [
                        for (final item in _reorderableItems)
                          _MiniListRow(key: ValueKey(item), label: item),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'PageView',
                    child: PageView(
                      children: const [
                        _MiniPage(label: 'Page 1'),
                        _MiniPage(label: 'Page 2'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'TabBarView',
                    child: Column(
                      children: [
                        material.TabBar(
                          controller: _tabController,
                          tabs: const [
                            material.Tab(text: 'A'),
                            material.Tab(text: 'B'),
                          ],
                        ),
                        Expanded(
                          child: material.TabBarView(
                            controller: _tabController,
                            children: const [
                              _MiniPage(label: 'Tab A'),
                              _MiniPage(label: 'Tab B'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setChecked(bool? value) {
    setState(() {
      _checked = value ?? false;
    });
  }

  void _setRadioValue(int? value) {
    setState(() {
      _radioValue = value ?? _radioValue;
    });
  }

  void _setSwitchValue(bool value) {
    setState(() {
      _switchValue = value;
    });
  }

  void _reorderItems(int oldIndex, int newIndex) {
    setState(() {
      final item = _reorderableItems.removeAt(oldIndex);
      _reorderableItems.insert(newIndex, item);
    });
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        boxShadow: [theme.shadows.sm],
      ),
      child: SizedBox(
        width: 220,
        height: 188,
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.typography.body.copyWith(
                  color: theme.colors.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.md),
              Expanded(
                child: Center(
                  child: material.Material(
                    type: material.MaterialType.transparency,
                    child: SizedBox(width: 184, child: child),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniListRow extends StatelessWidget {
  const _MiniListRow({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return SizedBox(
      height: 32,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: theme.typography.body.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _MiniGridCell extends StatelessWidget {
  const _MiniGridCell({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.primary,
        borderRadius: BorderRadius.circular(theme.radii.md),
      ),
      child: Center(
        child: Text(
          label,
          style: theme.typography.body.copyWith(color: theme.colors.background),
        ),
      ),
    );
  }
}

class _MiniPage extends StatelessWidget {
  const _MiniPage({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.primary,
        borderRadius: BorderRadius.circular(theme.radii.md),
      ),
      child: Center(
        child: Text(
          label,
          style: theme.typography.body.copyWith(color: theme.colors.background),
        ),
      ),
    );
  }
}
