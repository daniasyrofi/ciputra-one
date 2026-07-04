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
          fontFamily: 'Inter',
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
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
