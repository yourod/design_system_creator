import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

import 'basic_widgets.dart';
import 'buttons.dart';
import 'inputs.dart';
import 'lists.dart';
import 'navigation.dart';
import 'scrolling.dart';

class PreviewContent extends StatefulWidget {
  const PreviewContent({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;

  @override
  State<PreviewContent> createState() => _PreviewContentState();
}

class _PreviewContentState extends State<PreviewContent> {
  int _selectedPageIndex = 0;

  void _setPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final page = _previewPages[_selectedPageIndex];

    return ColoredBox(
      color: theme.colors.background,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(theme.spacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: theme.sizes.contentMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ThemeModeSwitcher(
                          themeMode: widget.themeMode,
                          onChanged: widget.onThemeModeChanged,
                        ),
                        SizedBox(height: theme.spacing.xl),
                        page.child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _PreviewBottomNavigation(
              pages: _previewPages,
              selectedIndex: _selectedPageIndex,
              onSelected: _setPage,
            ),
          ],
        ),
      ),
    );
  }
}

const _previewPages = <_PreviewPage>[
  _PreviewPage(label: 'Basic', child: BasicWidgetsPreviewPage()),
  _PreviewPage(label: 'Buttons', child: ButtonsPreviewBlock()),
  _PreviewPage(label: 'Inputs', child: InputWidgetsPreviewPage()),
  _PreviewPage(label: 'Lists', child: ListsPreviewPage()),
  _PreviewPage(label: 'Scrolling', child: ScrollingPreviewPage()),
  _PreviewPage(label: 'Navigation', child: NavigationWidgetsPreviewPage()),
];

class _PreviewPage {
  const _PreviewPage({required this.label, required this.child});

  final String label;
  final Widget child;
}

class _PreviewBottomNavigation extends StatelessWidget {
  const _PreviewBottomNavigation({
    required this.pages,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_PreviewPage> pages;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        boxShadow: [theme.shadows.sm],
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sm),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < pages.length; index += 1) ...[
                _PreviewNavigationItem(
                  label: pages[index].label,
                  selected: index == selectedIndex,
                  onPressed: () => onSelected(index),
                ),
                if (index != pages.length - 1)
                  SizedBox(width: theme.spacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewNavigationItem extends StatelessWidget {
  const _PreviewNavigationItem({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final foreground = selected
        ? theme.colors.background
        : theme.colors.textPrimary;
    final background = selected ? theme.colors.primary : theme.colors.surface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(theme.radii.md),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.lg,
              vertical: theme.spacing.md,
            ),
            child: Text(
              label,
              style: theme.typography.body.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeModeSwitcher extends StatelessWidget {
  const _ThemeModeSwitcher({required this.themeMode, required this.onChanged});

  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        boxShadow: [theme.shadows.sm],
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ThemeModeOption(
              label: 'Light',
              selected: themeMode == AppThemeMode.light,
              onPressed: () => onChanged(AppThemeMode.light),
            ),
            SizedBox(width: theme.spacing.sm),
            _ThemeModeOption(
              label: 'Dark',
              selected: themeMode == AppThemeMode.dark,
              onPressed: () => onChanged(AppThemeMode.dark),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeOption extends StatelessWidget {
  const _ThemeModeOption({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final foreground = selected
        ? theme.colors.background
        : theme.colors.textPrimary;
    final background = selected ? theme.colors.primary : theme.colors.surface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(theme.radii.md),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.lg,
              vertical: theme.spacing.md,
            ),
            child: Text(
              label,
              style: theme.typography.body.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
