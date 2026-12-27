import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/dinam_controller.dart';
import 'about_screen.dart';
import 'calendar_tab.dart';
import 'chart_tab.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'rasi_phala_screen.dart';
import 'shraddham_tab.dart';
import 'splash_overlay.dart';
import 'today_tab.dart';
import 'vratham_tab.dart';

class DinamApp extends StatelessWidget {
  const DinamApp({super.key, required this.controller});
  final DinamController controller;

  ThemeData _theme(Palette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.gold,
      brightness: p.dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      surface: p.cardBg,
      primary: p.gold,
      onPrimary: p.onGold,
      secondary: p.patina,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: p.dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.paper,
      canvasColor: p.cardBg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      dividerColor: p.line,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.gold,
        selectionColor: p.gold.withValues(alpha: 0.3),
        selectionHandleColor: p.gold,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.cardBg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final mode = controller.prefs.themeMode;
        return MaterialApp(
          title: 'Dinam',
          debugShowCheckedModeBanner: false,
          theme: _theme(Palette.light),
          darkTheme: _theme(Palette.darkPalette),
          themeMode: mode == 'light'
              ? ThemeMode.light
              : (mode == 'dark' ? ThemeMode.dark : ThemeMode.system),
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});
  final DinamController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  late final AnimationController _tabAnim;
  final ScrollController _scroll = ScrollController();
  bool _splashDone = false;
  bool _revealed = false;
  String _navSig = '';

  DinamController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _tabAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 200), value: 1.0);
    c.addListener(_onController);
    if (c.loaded) {
      _onLoaded();
    } else {
      c.load().then((_) => _onLoaded());
    }
  }

  void _onController() {
    if (mounted) setState(() {});
  }

  void _onLoaded() {
    if (!mounted) return;
    _tryReveal();
  }

  void _tryReveal() {
    if (_splashDone && c.loaded && !_revealed) {
      setState(() {
        _revealed = true;
        c.contentReady = true;
      });
    }
  }

  @override
  void dispose() {
    c.removeListener(_onController);
    _tabAnim.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onTabTap(int i) {
    final dir = i > c.tab ? 1 : (i < c.tab ? -1 : 0);
    c.setTab(i);
    if (dir != 0 && !MediaQuery.disableAnimationsOf(context)) {
      _tabAnim.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: p.paper,
      systemNavigationBarIconBrightness: p.dark ? Brightness.light : Brightness.dark,
    );

    Widget content;
    if (!c.loaded) {
      content = const SizedBox.shrink();
    } else if (c.rasiOpen) {
      content = RasiPhalaScreen(controller: c);
    } else if (c.aboutOpen) {
      content = AboutScreen(controller: c);
    } else {
      switch (c.tab) {
        case 0:
          content = TodayTab(controller: c);
        case 1:
          content = VrathamTab(controller: c);
        case 2:
          content = const SizedBox.shrink();
        case 3:
          content = ShraddhamTab(controller: c);
        default:
          content = ChartTab(controller: c);
      }
      if (c.tab == 2 && !c.aboutOpen) {
        content = CalendarTab(controller: c);
      }
    }

    final sig = '${c.tab}|${c.aboutOpen}|${c.rasiOpen}|${c.calYear}|${c.calMonth}';
    if (sig != _navSig) {
      _navSig = sig;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }

    final showFooter = c.tab != 2 || c.aboutOpen;

    final page = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        content,
        if (showFooter && c.loaded)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
            child: Text(
              'Tithi is computed from the Chandra - Suryan gap and needs no ayanamsa; months follow the Tamil solar reckoning. Wallpaper changes run from a daily alarm  -  some phones restrict background work, so open the app if a day is missed.',
              style: sansStyle(11.5, color: p.inkSoft, height: 1.35),
            ),
          ),
      ],
    );

    final rootChild = (!_revealed && c.loaded) ? _RevealWrapper(key: const ValueKey('reveal'), child: page) : KeyedSubtree(key: const ValueKey('revealed'), child: page);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.paper,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        child: AnimatedBuilder(
                          animation: _tabAnim,
                          builder: (context, child) {
                            final v = Curves.easeOut.transform(_tabAnim.value);
                            final dir = c.tabDirection;
                            final dx = dir == 0 ? 0.0 : (dir > 0 ? 16.0 : -16.0) * (1 - v);
                            return Opacity(
                              opacity: dir == 0 && _tabAnim.value >= 1.0 ? 1.0 : v,
                              child: Transform.translate(offset: Offset(dx, 0), child: child),
                            );
                          },
                          child: rootChild,
                        ),
                      ),
                    ),
                  ),
                  _bottomBar(p),
                ],
              ),
            ),
            if (!_splashDone)
              SplashOverlay(
                palette: p,
                onDone: () {
                  if (!mounted) return;
                  setState(() => _splashDone = true);
                  _tryReveal();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(Palette p) {
    const labels = ['TODAY', 'VRATHAM', 'CALENDAR', 'SHRADDHAM', 'CHART'];
    const kinds = [
      GlyphKind.today,
      GlyphKind.vratham,
      GlyphKind.calendar,
      GlyphKind.shraddha,
      GlyphKind.chart,
    ];
    return Container(
      color: p.cardBg,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                key: ValueKey('tab_$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _onTabTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GlyphIcon(kinds[i], color: i == c.tab ? p.ink : p.inkSoft, size: 22),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 3, 2, 0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            style: monoStyle(
                              7.5,
                              weight: FontWeight.bold,
                              em: 0.04,
                              color: i == c.tab ? p.ink : p.inkSoft,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Container(
                          width: 18,
                          height: 3,
                          decoration: BoxDecoration(
                            color: i == c.tab ? p.goldDeep : Colors.transparent,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RevealWrapper extends StatefulWidget {
  const _RevealWrapper({super.key, required this.child});
  final Widget child;

  @override
  State<_RevealWrapper> createState() => _RevealWrapperState();
}

class _RevealWrapperState extends State<_RevealWrapper> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
        );
      },
      child: widget.child,
    );
  }
}
