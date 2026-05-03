import 'package:design_system/design_system.dart';
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

class ScrollingPreviewPage extends StatelessWidget {
  const ScrollingPreviewPage({super.key});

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scrolling Widgets',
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
                    label: 'SingleChildScrollView',
                    child: SingleChildScrollView(
                      child: Column(
                        children: const [
                          _MiniListRow(label: 'One'),
                          _MiniListRow(label: 'Two'),
                          _MiniListRow(label: 'Three'),
                          _MiniListRow(label: 'Four'),
                        ],
                      ),
                    ),
                  ),
                  _PreviewTile(
                    label: 'ListView',
                    child: ListView(
                      children: const [
                        _MiniListRow(label: 'One'),
                        _MiniListRow(label: 'Two'),
                        _MiniListRow(label: 'Three'),
                        _MiniListRow(label: 'Four'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'GridView',
                    child: GridView.count(
                      crossAxisCount: 2,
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
                    label: 'PageView',
                    child: PageView(
                      children: const [
                        _MiniPage(label: 'Page 1'),
                        _MiniPage(label: 'Page 2'),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'CustomScrollView',
                    child: CustomScrollView(
                      slivers: const [
                        SliverToBoxAdapter(child: _MiniHeader(label: 'Header')),
                        SliverList(
                          delegate: SliverChildListDelegate.fixed([
                            _MiniListRow(label: 'One'),
                            _MiniListRow(label: 'Two'),
                            _MiniListRow(label: 'Three'),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'NestedScrollView',
                    child: NestedScrollView(
                      headerSliverBuilder: (context, innerBoxIsScrolled) {
                        return const [
                          SliverToBoxAdapter(
                            child: _MiniHeader(label: 'Nested'),
                          ),
                        ];
                      },
                      body: ListView(
                        padding: EdgeInsets.zero,
                        children: const [
                          _MiniListRow(label: 'Body 1'),
                          _MiniListRow(label: 'Body 2'),
                          _MiniListRow(label: 'Body 3'),
                        ],
                      ),
                    ),
                  ),
                  _PreviewTile(
                    label: 'Scrollbar',
                    child: _MaterialScrollbarPreview(),
                  ),
                  _PreviewTile(
                    label: 'CupertinoScrollbar',
                    child: _CupertinoScrollbarPreview(),
                  ),
                  _PreviewTile(
                    label: 'RefreshIndicator',
                    child: material.RefreshIndicator(
                      onRefresh: () async {},
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          _MiniListRow(label: 'Pull'),
                          _MiniListRow(label: 'Refresh'),
                          _MiniListRow(label: 'List'),
                        ],
                      ),
                    ),
                  ),
                  _PreviewTile(
                    label: 'DraggableScrollableSheet',
                    child: Stack(
                      children: [
                        const _MiniPage(label: 'Base'),
                        DraggableScrollableSheet(
                          initialChildSize: 0.55,
                          minChildSize: 0.35,
                          maxChildSize: 0.9,
                          builder: (context, controller) {
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.colors.background,
                                borderRadius: BorderRadius.circular(
                                  theme.radii.md,
                                ),
                              ),
                              child: ListView(
                                controller: controller,
                                padding: EdgeInsets.zero,
                                children: const [
                                  _MiniListRow(label: 'Sheet'),
                                  _MiniListRow(label: 'Drag'),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'ScrollConfiguration',
                    child: ScrollConfiguration(
                      behavior: const ScrollBehavior(),
                      child: ListView(
                        children: const [
                          _MiniListRow(label: 'Config'),
                          _MiniListRow(label: 'One'),
                          _MiniListRow(label: 'Two'),
                        ],
                      ),
                    ),
                  ),
                  _PreviewTile(
                    label: 'Scrollable',
                    child: Scrollable(
                      viewportBuilder: (context, position) {
                        return Viewport(
                          offset: position,
                          slivers: const [
                            SliverToBoxAdapter(
                              child: Column(
                                children: [
                                  _MiniListRow(label: 'Raw'),
                                  _MiniListRow(label: 'Scrollable'),
                                  _MiniListRow(label: 'Viewport'),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverAppBar',
                    child: CustomScrollView(
                      slivers: [
                        material.SliverAppBar(
                          pinned: true,
                          expandedHeight: 48,
                          title: const Text('Sliver'),
                          backgroundColor: theme.colors.primary,
                        ),
                        const SliverToBoxAdapter(
                          child: _MiniListRow(label: 'Body'),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverList',
                    child: CustomScrollView(
                      slivers: const [
                        SliverList(
                          delegate: SliverChildListDelegate.fixed([
                            _MiniListRow(label: 'One'),
                            _MiniListRow(label: 'Two'),
                            _MiniListRow(label: 'Three'),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverGrid',
                    child: CustomScrollView(
                      slivers: const [
                        SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                              ),
                          delegate: SliverChildListDelegate.fixed([
                            _MiniGridCell(label: 'A'),
                            _MiniGridCell(label: 'B'),
                            _MiniGridCell(label: 'C'),
                            _MiniGridCell(label: 'D'),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverPadding',
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.all(theme.spacing.md),
                          sliver: const SliverToBoxAdapter(
                            child: _MiniPage(label: 'Padding'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverFillRemaining',
                    child: CustomScrollView(
                      slivers: const [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _MiniPage(label: 'Fill'),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverToBoxAdapter',
                    child: CustomScrollView(
                      slivers: const [
                        SliverToBoxAdapter(child: _MiniPage(label: 'Box')),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverPersistentHeader',
                    child: CustomScrollView(
                      slivers: [
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _MiniPersistentHeaderDelegate(
                            minExtent: 42,
                            maxExtent: 42,
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: _MiniListRow(label: 'Content'),
                        ),
                      ],
                    ),
                  ),
                  _PreviewTile(
                    label: 'SliverFixedExtentList',
                    child: CustomScrollView(
                      slivers: const [
                        SliverFixedExtentList(
                          itemExtent: 32,
                          delegate: SliverChildListDelegate.fixed([
                            _MiniListRow(label: 'One'),
                            _MiniListRow(label: 'Two'),
                            _MiniListRow(label: 'Three'),
                          ]),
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
}

class _MaterialScrollbarPreview extends StatefulWidget {
  const _MaterialScrollbarPreview();

  @override
  State<_MaterialScrollbarPreview> createState() =>
      _MaterialScrollbarPreviewState();
}

class _MaterialScrollbarPreviewState extends State<_MaterialScrollbarPreview> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return material.Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: ListView(
        controller: _controller,
        children: const [
          _MiniListRow(label: 'One'),
          _MiniListRow(label: 'Two'),
          _MiniListRow(label: 'Three'),
          _MiniListRow(label: 'Four'),
        ],
      ),
    );
  }
}

class _CupertinoScrollbarPreview extends StatefulWidget {
  const _CupertinoScrollbarPreview();

  @override
  State<_CupertinoScrollbarPreview> createState() =>
      _CupertinoScrollbarPreviewState();
}

class _CupertinoScrollbarPreviewState
    extends State<_CupertinoScrollbarPreview> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return cupertino.CupertinoScrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: ListView(
        controller: _controller,
        children: const [
          _MiniListRow(label: 'One'),
          _MiniListRow(label: 'Two'),
          _MiniListRow(label: 'Three'),
          _MiniListRow(label: 'Four'),
        ],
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

class _MiniListRow extends StatelessWidget {
  const _MiniListRow({required this.label});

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

class _MiniHeader extends StatelessWidget {
  const _MiniHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.primary,
        borderRadius: BorderRadius.circular(theme.radii.md),
      ),
      child: SizedBox(
        height: 42,
        child: Center(
          child: Text(
            label,
            style: theme.typography.body.copyWith(
              color: theme.colors.background,
            ),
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

class _MiniPersistentHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _MiniPersistentHeaderDelegate({
    required this.minExtent,
    required this.maxExtent,
  });

  @override
  final double minExtent;

  @override
  final double maxExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return const _MiniHeader(label: 'Header');
  }

  @override
  bool shouldRebuild(covariant _MiniPersistentHeaderDelegate oldDelegate) {
    return minExtent != oldDelegate.minExtent ||
        maxExtent != oldDelegate.maxExtent;
  }
}
