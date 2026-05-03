import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart'
    show Card, Divider, Icons, VerticalDivider;
import 'package:flutter/widgets.dart';

class BasicWidgetsPreviewPage extends StatelessWidget {
  const BasicWidgetsPreviewPage({super.key});

  static final Uint8List _pixelImage = Uint8List.fromList(const <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0xF8,
    0xCF,
    0xC0,
    0xF0,
    0x1F,
    0x00,
    0x05,
    0x00,
    0x01,
    0xFF,
    0x89,
    0x99,
    0x3D,
    0x1D,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Widgets',
          style: theme.typography.h1.copyWith(color: theme.colors.textPrimary),
        ),
        SizedBox(height: theme.spacing.lg),
        Wrap(
          spacing: theme.spacing.md,
          runSpacing: theme.spacing.md,
          children: [
            _PreviewTile(label: 'Text', child: const Text('Text')),
            _PreviewTile(
              label: 'RichText',
              child: RichText(
                text: TextSpan(
                  style: theme.typography.body.copyWith(
                    color: theme.colors.textPrimary,
                  ),
                  children: [
                    const TextSpan(text: 'Rich'),
                    TextSpan(
                      text: 'Text',
                      style: TextStyle(color: theme.colors.primary),
                    ),
                  ],
                ),
              ),
            ),
            _PreviewTile(
              label: 'Icon',
              child: Icon(Icons.widgets, color: theme.colors.primary),
            ),
            _PreviewTile(
              label: 'Image',
              child: Image.memory(
                _pixelImage,
                width: theme.sizes.controlLg,
                height: theme.sizes.controlLg,
                fit: BoxFit.cover,
              ),
            ),
            _PreviewTile(
              label: 'RawImage',
              child: SizedBox(
                width: theme.sizes.controlLg,
                height: theme.sizes.controlLg,
                child: const RawImage(),
              ),
            ),
            const _PreviewTile(label: 'FlutterLogo', child: FlutterLogo()),
            _PreviewTile(
              label: 'Placeholder',
              child: SizedBox(
                width: theme.sizes.controlLg,
                height: theme.sizes.controlLg,
                child: Placeholder(color: theme.colors.primary),
              ),
            ),
            _PreviewTile(
              label: 'Container',
              child: Container(
                width: theme.sizes.controlLg,
                height: theme.sizes.controlLg,
                color: theme.colors.primary,
              ),
            ),
            _PreviewTile(
              label: 'SizedBox',
              child: ColoredBox(
                color: theme.colors.primary,
                child: SizedBox(
                  width: theme.sizes.controlLg,
                  height: theme.sizes.controlSm,
                ),
              ),
            ),
            _PreviewTile(
              label: 'ColoredBox',
              child: ColoredBox(
                color: theme.colors.primary,
                child: SizedBox.square(dimension: theme.sizes.controlLg),
              ),
            ),
            _PreviewTile(
              label: 'DecoratedBox',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.primary,
                  borderRadius: BorderRadius.circular(theme.radii.md),
                ),
                child: SizedBox.square(dimension: theme.sizes.controlLg),
              ),
            ),
            _PreviewTile(
              label: 'Card',
              child: Card(
                color: theme.colors.background,
                child: SizedBox.square(dimension: theme.sizes.controlLg),
              ),
            ),
            _PreviewTile(
              label: 'Divider',
              child: SizedBox(
                width: theme.sizes.controlLg,
                child: Divider(color: theme.colors.primary),
              ),
            ),
            _PreviewTile(
              label: 'VerticalDivider',
              child: SizedBox(
                height: theme.sizes.controlLg,
                child: VerticalDivider(color: theme.colors.primary),
              ),
            ),
            _PreviewTile(
              label: 'ClipRRect',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radii.lg),
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
            _PreviewTile(
              label: 'ClipOval',
              child: ClipOval(
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
            _PreviewTile(
              label: 'ClipPath',
              child: ClipPath(
                clipper: _TriangleClipper(),
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
            _PreviewTile(
              label: 'Opacity',
              child: Opacity(
                opacity: 0.45,
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
            _PreviewTile(
              label: 'Visibility',
              child: Visibility(
                visible: true,
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
            _PreviewTile(
              label: 'Offstage',
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ColoredBox(
                    color: theme.colors.primary,
                    child: SizedBox.square(dimension: theme.sizes.controlLg),
                  ),
                  const Offstage(offstage: true, child: Text('Offstage')),
                ],
              ),
            ),
            _PreviewTile(
              label: 'RepaintBoundary',
              child: RepaintBoundary(
                child: ColoredBox(
                  color: theme.colors.primary,
                  child: SizedBox.square(dimension: theme.sizes.controlLg),
                ),
              ),
            ),
          ],
        ),
      ],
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
        width: 156,
        height: 132,
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.typography.body.copyWith(
                  color: theme.colors.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.md),
              Expanded(child: Center(child: child)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
