import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugPaintBaselinesEnabled;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/root_shell.dart';
import 'theme.dart';
import 'widgets/dev_qr_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _disableDebugBaselines();
  runApp(const CiputraApp());
}

void _disableDebugBaselines() {
  debugPaintBaselinesEnabled = false;
  SchedulerBinding.instance.addPostFrameCallback((_) {
    debugPaintBaselinesEnabled = false;
  });
}

class _DebugPaintGuardObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _disableDebugBaselines();
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _disableDebugBaselines();
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _disableDebugBaselines();
    super.didPop(route, previousRoute);
  }
}

class CiputraApp extends StatefulWidget {
  const CiputraApp({super.key});

  @override
  State<CiputraApp> createState() => _CiputraAppState();
}

class _CiputraAppState extends State<CiputraApp> {
  final AppState _state = AppState();
  final NavigatorObserver _debugPaintGuard = _DebugPaintGuardObserver();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Ciputra One',
        debugShowCheckedModeBanner: false,
        navigatorObservers: [_debugPaintGuard],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'SF Pro Text',
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          // A single refined push/pop everywhere: the iOS parallax slide,
          // applied on every platform so pages that use the default route
          // (My Bookings, reports) move with the same polish as the custom
          // shared-element flights.
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
              TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
        builder: (context, child) => LayoutBuilder(
          builder: (context, constraints) {
            const maxPhoneWidth = 480.0;
            final usePhoneFrame = constraints.maxWidth > maxPhoneWidth;

            return ColoredBox(
              color: usePhoneFrame ? const Color(0xFFF0F2F1) : Colors.white,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: maxPhoneWidth,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: usePhoneFrame ? AppShadow.raised : null,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                  const DevQrOverlay(),
                ],
              ),
            );
          },
        ),
        home: const AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: RootShell(),
        ),
      ),
    );
  }
}
