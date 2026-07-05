import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/root_shell.dart';
import 'theme.dart';
import 'widgets/dev_qr_overlay.dart';

void main() {
  runApp(const CiputraApp());
}

class CiputraApp extends StatefulWidget {
  const CiputraApp({super.key});

  @override
  State<CiputraApp> createState() => _CiputraAppState();
}

class _CiputraAppState extends State<CiputraApp> {
  final AppState _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Ciputra One',
        debugShowCheckedModeBanner: false,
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
        builder: (context, child) => Stack(
          children: [
            ?child,
            const DevQrOverlay(),
          ],
        ),
        home: const AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: RootShell(),
        ),
      ),
    );
  }
}
