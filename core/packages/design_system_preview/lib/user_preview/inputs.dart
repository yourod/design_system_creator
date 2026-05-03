import 'package:design_system/design_system.dart';
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

class InputWidgetsPreviewPage extends StatefulWidget {
  const InputWidgetsPreviewPage({super.key});

  @override
  State<InputWidgetsPreviewPage> createState() =>
      _InputWidgetsPreviewPageState();
}

class _InputWidgetsPreviewPageState extends State<InputWidgetsPreviewPage> {
  final TextEditingController _textController = TextEditingController(
    text: 'Text',
  );
  final TextEditingController _editableController = TextEditingController(
    text: 'Edit',
  );
  final TextEditingController _cupertinoTextController = TextEditingController(
    text: 'Cupertino',
  );
  final FocusNode _editableFocusNode = FocusNode();

  bool _checked = true;
  int _radioValue = 1;
  bool _switchValue = true;
  double _sliderValue = 0.55;
  material.RangeValues _rangeValue = const material.RangeValues(0.25, 0.75);
  String _dropdownValue = 'one';

  @override
  void dispose() {
    _textController.dispose();
    _editableController.dispose();
    _cupertinoTextController.dispose();
    _editableFocusNode.dispose();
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
        cupertino.DefaultCupertinoLocalizations.delegate,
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
          child: cupertino.CupertinoTheme(
            data: cupertino.CupertinoThemeData(
              brightness: theme.brightness,
              primaryColor: theme.colors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Input Widgets',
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
                      label: 'TextField',
                      child: material.TextField(
                        controller: _textController,
                        decoration: const material.InputDecoration(
                          border: material.OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'TextFormField',
                      child: material.TextFormField(
                        initialValue: 'Form',
                        decoration: const material.InputDecoration(
                          border: material.OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'EditableText',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colors.primary),
                          borderRadius: BorderRadius.circular(theme.radii.md),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(theme.spacing.sm),
                          child: EditableText(
                            controller: _editableController,
                            focusNode: _editableFocusNode,
                            style: theme.typography.body.copyWith(
                              color: theme.colors.textPrimary,
                            ),
                            cursorColor: theme.colors.primary,
                            backgroundCursorColor: theme.colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoTextField',
                      child: cupertino.CupertinoTextField(
                        controller: _cupertinoTextController,
                      ),
                    ),
                    _PreviewTile(
                      label: 'SearchBar',
                      child: material.SearchBar(
                        hintText: 'Search',
                        onChanged: (_) {},
                      ),
                    ),
                    _PreviewTile(
                      label: 'Form',
                      child: material.Form(
                        child: material.TextFormField(
                          initialValue: 'Form',
                          decoration: const material.InputDecoration(
                            border: material.OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'FormField',
                      child: material.FormField<bool>(
                        initialValue: _checked,
                        builder: (field) {
                          return material.Checkbox(
                            value: field.value,
                            onChanged: field.didChange,
                          );
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'Autocomplete',
                      child: material.Autocomplete<String>(
                        optionsBuilder: (value) {
                          return const ['Alpha', 'Beta', 'Gamma'];
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'Checkbox',
                      child: material.Checkbox(
                        value: _checked,
                        onChanged: _setChecked,
                      ),
                    ),
                    _PreviewTile(
                      label: 'CheckboxListTile',
                      child: material.Material(
                        type: material.MaterialType.transparency,
                        child: material.CheckboxListTile(
                          dense: true,
                          title: const Text('Check'),
                          value: _checked,
                          onChanged: _setChecked,
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'Radio',
                      child: RadioGroup<int>(
                        groupValue: _radioValue,
                        onChanged: _setRadioValue,
                        child: const material.Radio<int>(value: 1),
                      ),
                    ),
                    _PreviewTile(
                      label: 'RadioListTile',
                      child: material.Material(
                        type: material.MaterialType.transparency,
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
                    ),
                    _PreviewTile(
                      label: 'Switch',
                      child: material.Switch(
                        value: _switchValue,
                        onChanged: _setSwitchValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'SwitchListTile',
                      child: material.Material(
                        type: material.MaterialType.transparency,
                        child: material.SwitchListTile(
                          dense: true,
                          title: const Text('Switch'),
                          value: _switchValue,
                          onChanged: _setSwitchValue,
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoSwitch',
                      child: cupertino.CupertinoSwitch(
                        value: _switchValue,
                        onChanged: _setSwitchValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoCheckbox',
                      child: cupertino.CupertinoCheckbox(
                        value: _checked,
                        onChanged: _setChecked,
                      ),
                    ),
                    _PreviewTile(
                      label: 'Slider',
                      child: material.Slider(
                        value: _sliderValue,
                        onChanged: _setSliderValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'RangeSlider',
                      child: material.RangeSlider(
                        values: _rangeValue,
                        onChanged: _setRangeValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoSlider',
                      child: cupertino.CupertinoSlider(
                        value: _sliderValue,
                        onChanged: _setSliderValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'DropdownButton',
                      child: material.DropdownButton<String>(
                        value: _dropdownValue,
                        items: _dropdownItems,
                        onChanged: _setDropdownValue,
                      ),
                    ),
                    _PreviewTile(
                      label: 'DropdownButtonFormField',
                      child: material.DropdownButtonFormField<String>(
                        initialValue: _dropdownValue,
                        items: _dropdownItems,
                        onChanged: _setDropdownValue,
                        decoration: const material.InputDecoration(
                          isDense: true,
                          border: material.OutlineInputBorder(),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'DropdownMenu',
                      child: const material.DropdownMenu<String>(
                        initialSelection: 'one',
                        dropdownMenuEntries: [
                          material.DropdownMenuEntry<String>(
                            value: 'one',
                            label: 'One',
                          ),
                          material.DropdownMenuEntry<String>(
                            value: 'two',
                            label: 'Two',
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'PopupMenuButton',
                      child: material.PopupMenuButton<String>(
                        itemBuilder: (context) => const [
                          material.PopupMenuItem<String>(
                            value: 'one',
                            child: Text('One'),
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'MenuAnchor',
                      child: material.MenuAnchor(
                        menuChildren: const [
                          material.MenuItemButton(child: Text('One')),
                        ],
                        builder: (context, controller, child) {
                          return material.TextButton(
                            onPressed: controller.open,
                            child: const Text('Menu'),
                          );
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoPicker',
                      child: SizedBox(
                        width: 120,
                        height: 86,
                        child: cupertino.CupertinoPicker(
                          itemExtent: 32,
                          onSelectedItemChanged: (_) {},
                          children: const [
                            Center(child: Text('One')),
                            Center(child: Text('Two')),
                          ],
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CalendarDatePicker',
                      child: _ScaledPreview(
                        width: 340,
                        height: 360,
                        child: material.CalendarDatePicker(
                          initialDate: DateTime(2026, 5, 3),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          onDateChanged: (_) {},
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'DatePickerDialog',
                      child: material.TextButton(
                        onPressed: _showDatePickerDialog,
                        child: const Text('Open'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'TimePickerDialog',
                      child: material.TextButton(
                        onPressed: _showTimePickerDialog,
                        child: const Text('Open'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoDatePicker',
                      child: _ScaledPreview(
                        width: 320,
                        height: 180,
                        child: cupertino.CupertinoDatePicker(
                          initialDateTime: DateTime(2026, 5, 3),
                          onDateTimeChanged: (_) {},
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoTimerPicker',
                      child: _ScaledPreview(
                        width: 320,
                        height: 180,
                        child: cupertino.CupertinoTimerPicker(
                          onTimerDurationChanged: (_) {},
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<material.DropdownMenuItem<String>> get _dropdownItems {
    return const [
      material.DropdownMenuItem<String>(value: 'one', child: Text('One')),
      material.DropdownMenuItem<String>(value: 'two', child: Text('Two')),
    ];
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

  void _setSliderValue(double value) {
    setState(() {
      _sliderValue = value;
    });
  }

  void _setRangeValue(material.RangeValues value) {
    setState(() {
      _rangeValue = value;
    });
  }

  void _setDropdownValue(String? value) {
    setState(() {
      _dropdownValue = value ?? _dropdownValue;
    });
  }

  void _showDatePickerDialog() {
    material.showDialog<void>(
      context: context,
      builder: (context) {
        return material.DatePickerDialog(
          initialDate: DateTime(2026, 5, 3),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
      },
    );
  }

  void _showTimePickerDialog() {
    material.showDialog<void>(
      context: context,
      builder: (context) {
        return material.TimePickerDialog(
          initialTime: const material.TimeOfDay(hour: 12, minute: 0),
        );
      },
    );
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
                child: Center(child: SizedBox(width: 184, child: child)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaledPreview extends StatelessWidget {
  const _ScaledPreview({
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}
