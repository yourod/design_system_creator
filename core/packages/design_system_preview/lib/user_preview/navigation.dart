import 'package:design_system/design_system.dart';
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

class NavigationWidgetsPreviewPage extends StatelessWidget {
  const NavigationWidgetsPreviewPage({super.key});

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
          useMaterial3: true,
        ),
        child: cupertino.CupertinoTheme(
          data: cupertino.CupertinoThemeData(
            brightness: theme.brightness,
            primaryColor: theme.colors.primary,
          ),
          child: material.Material(
            type: material.MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Navigation Widgets',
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
                      label: 'Navigator',
                      child: _RoutePreview(
                        routeBuilder: (child) {
                          return material.MaterialPageRoute<void>(
                            builder: (context) => child,
                          );
                        },
                      ),
                    ),
                    _PreviewTile(label: 'Router', child: _RouterPreview()),
                    _PreviewTile(
                      label: 'MaterialPageRoute',
                      child: _RoutePreview(
                        routeBuilder: (child) {
                          return material.MaterialPageRoute<void>(
                            builder: (context) => child,
                          );
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoPageRoute',
                      child: _RoutePreview(
                        routeBuilder: (child) {
                          return cupertino.CupertinoPageRoute<void>(
                            builder: (context) => child,
                          );
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'PageRouteBuilder',
                      child: _RoutePreview(
                        routeBuilder: (child) {
                          return PageRouteBuilder<void>(
                            pageBuilder:
                                (context, animation, secondaryAnimation) {
                                  return child;
                                },
                          );
                        },
                      ),
                    ),
                    _PreviewTile(label: 'Hero', child: _HeroPreview()),
                    _PreviewTile(
                      label: 'AppBar',
                      child: Column(
                        children: [
                          material.AppBar(
                            automaticallyImplyLeading: false,
                            centerTitle: true,
                            title: const Text('Top'),
                          ),
                          const Expanded(child: _MiniRouteSurface(label: '')),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'SliverAppBar',
                      child: CustomScrollView(
                        slivers: [
                          material.SliverAppBar(
                            pinned: true,
                            expandedHeight: 48,
                            automaticallyImplyLeading: false,
                            title: const Text('Sliver'),
                            backgroundColor: theme.colors.primary,
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(
                              height: 72,
                              child: _MiniRouteSurface(label: 'Body'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoNavigationBar',
                      child: cupertino.CupertinoPageScaffold(
                        navigationBar: const cupertino.CupertinoNavigationBar(
                          automaticallyImplyLeading: false,
                          middle: Text('Top'),
                        ),
                        child: const Center(
                          child: _MiniRouteSurface(label: ''),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'BottomNavigationBar',
                      child: material.BottomNavigationBar(
                        currentIndex: 0,
                        onTap: (_) {},
                        items: const [
                          BottomNavigationBarItem(
                            icon: Icon(material.Icons.home_outlined),
                            label: 'One',
                          ),
                          BottomNavigationBarItem(
                            icon: Icon(material.Icons.search),
                            label: 'Two',
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'NavigationBar',
                      child: material.NavigationBar(
                        selectedIndex: 0,
                        onDestinationSelected: (_) {},
                        destinations: const [
                          material.NavigationDestination(
                            icon: Icon(material.Icons.home_outlined),
                            label: 'One',
                          ),
                          material.NavigationDestination(
                            icon: Icon(material.Icons.person_outline),
                            label: 'Two',
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'BottomAppBar',
                      child: material.Scaffold(
                        body: const _MiniRouteSurface(label: 'Body'),
                        bottomNavigationBar: material.BottomAppBar(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const [
                              Icon(material.Icons.home_outlined),
                              Icon(material.Icons.add_circle_outline),
                              Icon(material.Icons.person_outline),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoTabBar',
                      child: cupertino.CupertinoTabBar(
                        currentIndex: 0,
                        onTap: (_) {},
                        items: const [
                          BottomNavigationBarItem(
                            icon: Icon(cupertino.CupertinoIcons.home),
                            label: 'One',
                          ),
                          BottomNavigationBarItem(
                            icon: Icon(cupertino.CupertinoIcons.person),
                            label: 'Two',
                          ),
                        ],
                      ),
                    ),
                    _PreviewTile(
                      label: 'Drawer',
                      child: material.Drawer(
                        width: 160,
                        child: _MiniDrawerContent(),
                      ),
                    ),
                    _PreviewTile(
                      label: 'NavigationDrawer',
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 220,
                          height: 132,
                          child: material.NavigationDrawer(
                            selectedIndex: 0,
                            onDestinationSelected: (_) {},
                            children: const [
                              material.NavigationDrawerDestination(
                                icon: Icon(material.Icons.home_outlined),
                                label: Text('Home'),
                              ),
                              material.NavigationDrawerDestination(
                                icon: Icon(material.Icons.settings_outlined),
                                label: Text('Settings'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'NavigationRail',
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          height: 160,
                          child: material.NavigationRail(
                            selectedIndex: 0,
                            onDestinationSelected: (_) {},
                            labelType: material.NavigationRailLabelType.all,
                            destinations: const [
                              material.NavigationRailDestination(
                                icon: Icon(material.Icons.home_outlined),
                                label: Text('One'),
                              ),
                              material.NavigationRailDestination(
                                icon: Icon(material.Icons.person_outline),
                                label: Text('Two'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'DefaultTabController',
                      child: _TabsPreview(),
                    ),
                    _PreviewTile(
                      label: 'TabBar',
                      child: material.DefaultTabController(
                        length: 2,
                        child: material.TabBar(
                          tabs: const [
                            material.Tab(text: 'One'),
                            material.Tab(text: 'Two'),
                          ],
                        ),
                      ),
                    ),
                    _PreviewTile(
                      label: 'TabBarView',
                      child: _TabBarViewPreview(),
                    ),
                    _PreviewTile(
                      label: 'Tab',
                      child: const material.Tab(
                        icon: Icon(material.Icons.tab_outlined),
                        text: 'Tab',
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoTabScaffold',
                      child: cupertino.CupertinoTabScaffold(
                        tabBar: cupertino.CupertinoTabBar(
                          items: const [
                            BottomNavigationBarItem(
                              icon: Icon(cupertino.CupertinoIcons.home),
                              label: 'One',
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(cupertino.CupertinoIcons.search),
                              label: 'Two',
                            ),
                          ],
                        ),
                        tabBuilder: (context, index) {
                          return cupertino.CupertinoTabView(
                            builder: (context) {
                              return Center(
                                child: _MiniRouteSurface(label: 'Tab $index'),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    _PreviewTile(
                      label: 'CupertinoTabView',
                      child: cupertino.CupertinoTabView(
                        builder: (context) {
                          return const Center(
                            child: _MiniRouteSurface(label: 'Cupertino'),
                          );
                        },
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

typedef _PreviewRouteBuilder = PageRoute<void> Function(Widget child);

class _RoutePreview extends StatelessWidget {
  const _RoutePreview({required this.routeBuilder});

  final _PreviewRouteBuilder routeBuilder;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return routeBuilder(const _MiniRouteSurface(label: 'Route'));
      },
    );
  }
}

class _RouterPreview extends StatefulWidget {
  const _RouterPreview();

  @override
  State<_RouterPreview> createState() => _RouterPreviewState();
}

class _RouterPreviewState extends State<_RouterPreview> {
  late final _MiniRouterDelegate _routerDelegate;
  late final _MiniRouteInformationParser _routeInformationParser;

  @override
  void initState() {
    super.initState();
    _routerDelegate = _MiniRouterDelegate();
    _routeInformationParser = _MiniRouteInformationParser();
  }

  @override
  void dispose() {
    _routerDelegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Router<String>(
      routerDelegate: _routerDelegate,
      routeInformationParser: _routeInformationParser,
    );
  }
}

class _MiniRouterDelegate extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  String? get currentConfiguration => '/preview';

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) {
        return material.MaterialPageRoute<void>(
          builder: (context) => const _MiniRouteSurface(label: 'Router'),
        );
      },
    );
  }

  @override
  Future<void> setNewRoutePath(String configuration) async {}
}

class _MiniRouteInformationParser extends RouteInformationParser<String> {
  @override
  Future<String> parseRouteInformation(
    RouteInformation routeInformation,
  ) async {
    return routeInformation.uri.path;
  }

  @override
  RouteInformation? restoreRouteInformation(String configuration) {
    return RouteInformation(uri: Uri.parse(configuration));
  }
}

class _HeroPreview extends StatelessWidget {
  const _HeroPreview();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Navigator(
      onGenerateRoute: (settings) {
        return material.MaterialPageRoute<void>(
          builder: (context) {
            return Center(
              child: Hero(
                tag: 'navigation-preview-hero',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(width: 48, height: 48),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TabsPreview extends StatelessWidget {
  const _TabsPreview();

  @override
  Widget build(BuildContext context) {
    return material.DefaultTabController(
      length: 2,
      child: Column(
        children: const [
          material.TabBar(
            tabs: [
              material.Tab(text: 'One'),
              material.Tab(text: 'Two'),
            ],
          ),
          Expanded(
            child: material.TabBarView(
              children: [
                _MiniRouteSurface(label: 'One'),
                _MiniRouteSurface(label: 'Two'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBarViewPreview extends StatelessWidget {
  const _TabBarViewPreview();

  @override
  Widget build(BuildContext context) {
    return material.DefaultTabController(
      length: 2,
      child: const material.TabBarView(
        children: [
          _MiniRouteSurface(label: 'View 1'),
          _MiniRouteSurface(label: 'View 2'),
        ],
      ),
    );
  }
}

class _MiniDrawerContent extends StatelessWidget {
  const _MiniDrawerContent();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(material.Icons.home_outlined, color: theme.colors.primary),
        SizedBox(height: theme.spacing.sm),
        Text(
          'Home',
          style: theme.typography.body.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
        SizedBox(height: theme.spacing.md),
        Icon(
          material.Icons.settings_outlined,
          color: theme.colors.textSecondary,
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

class _MiniRouteSurface extends StatelessWidget {
  const _MiniRouteSurface({required this.label});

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
          textAlign: TextAlign.center,
          style: theme.typography.body.copyWith(color: theme.colors.background),
        ),
      ),
    );
  }
}
