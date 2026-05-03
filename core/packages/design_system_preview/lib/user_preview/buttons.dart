import 'package:design_system/design_system.dart';
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

class ButtonsPreviewBlock extends StatefulWidget {
  const ButtonsPreviewBlock({super.key});

  @override
  State<ButtonsPreviewBlock> createState() => _ButtonsPreviewBlockState();
}

class _ButtonsPreviewBlockState extends State<ButtonsPreviewBlock> {
  int _primaryPresses = 0;
  bool _mouseRegionHovered = false;
  bool _listenerPressed = false;

  void _handlePrimaryPressed() {
    setState(() {
      _primaryPresses += 1;
    });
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
                  'Buttons',
                  style: theme.typography.h1.copyWith(
                    color: theme.colors.textPrimary,
                  ),
                ),
                SizedBox(height: theme.spacing.sm),
                Text(
                  'Primary presses: $_primaryPresses',
                  style: theme.typography.body.copyWith(
                    color: theme.colors.textSecondary,
                  ),
                ),
                SizedBox(height: theme.spacing.lg),
                Wrap(
                  spacing: theme.spacing.md,
                  runSpacing: theme.spacing.md,
                  children: [
                    _PreviewTile(
                      label: 'ElevatedButton',
                      child: material.ElevatedButton(
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'FilledButton',
                      child: material.FilledButton(
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'FilledButton.tonal',
                      child: material.FilledButton.tonal(
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'OutlinedButton',
                      child: material.OutlinedButton(
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'TextButton',
                      child: material.TextButton(
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'IconButton',
                      child: material.IconButton(
                        onPressed: _handlePrimaryPressed,
                        icon: const material.Icon(material.Icons.widgets),
                      ),
                    ),
                    _PreviewTile(
                      label: 'FloatingActionButton',
                      child: material.FloatingActionButton.small(
                        onPressed: _handlePrimaryPressed,
                        child: const material.Icon(material.Icons.add),
                      ),
                    ),
                    _PreviewTile(
                      label: 'BackButton',
                      child: material.BackButton(
                        onPressed: _handlePrimaryPressed,
                      ),
                    ),
                    _PreviewTile(
                      label: 'CloseButton',
                      child: material.CloseButton(
                        onPressed: _handlePrimaryPressed,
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
                      label: 'SegmentedButton',
                      child: material.SegmentedButton<int>(
                        segments: const [
                          material.ButtonSegment<int>(
                            value: 0,
                            label: Text('A'),
                          ),
                          material.ButtonSegment<int>(
                            value: 1,
                            label: Text('B'),
                          ),
                        ],
                        selected: const <int>{0},
                        onSelectionChanged: (_) {},
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoButton',
                      child: cupertino.CupertinoButton.filled(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacing.md,
                          vertical: theme.spacing.sm,
                        ),
                        onPressed: _handlePrimaryPressed,
                        child: const Text('Button'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoNavigationBarBackButton',
                      child: cupertino.CupertinoNavigationBarBackButton(
                        onPressed: _handlePrimaryPressed,
                      ),
                    ),
                    _PreviewTile(
                      label: 'GestureDetector',
                      child: GestureDetector(
                        onTap: _handlePrimaryPressed,
                        child: _ActionBox(label: 'Tap'),
                      ),
                    ),
                    _PreviewTile(
                      label: 'InkWell',
                      child: material.Material(
                        color: material.Colors.transparent,
                        child: material.InkWell(
                          onTap: _handlePrimaryPressed,
                          child: _ActionBox(label: 'InkWell'),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'InkResponse',
                      child: material.Material(
                        color: material.Colors.transparent,
                        child: material.InkResponse(
                          onTap: _handlePrimaryPressed,
                          child: _ActionBox(label: 'Ink'),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'Listener',
                      child: Listener(
                        onPointerDown: (_) {
                          setState(() {
                            _listenerPressed = true;
                          });
                        },
                        onPointerUp: (_) {
                          setState(() {
                            _listenerPressed = false;
                          });
                        },
                        child: _ActionBox(
                          label: _listenerPressed ? 'Down' : 'Listen',
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'MouseRegion',
                      child: MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            _mouseRegionHovered = true;
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            _mouseRegionHovered = false;
                          });
                        },
                        child: _ActionBox(
                          label: _mouseRegionHovered ? 'Hover' : 'Mouse',
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'AppButton',
                      child: AppButton(
                        label: 'Default',
                        onPressed: _handlePrimaryPressed,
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
        width: 204,
        height: 180,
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
                  child: FittedBox(fit: BoxFit.scaleDown, child: child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBox extends StatelessWidget {
  const _ActionBox({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.primary,
        borderRadius: BorderRadius.circular(theme.radii.md),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.md,
          vertical: theme.spacing.sm,
        ),
        child: Text(
          label,
          style: theme.typography.body.copyWith(color: theme.colors.background),
        ),
      ),
    );
  }
}
