import 'package:flutter/material.dart';

import 'src/api/ordering_api.dart';
import 'src/screens/scanner_screen.dart';
import 'src/state/app_scope.dart';
import 'src/state/app_state.dart';

void main() {
  runApp(const QrOrderingApp());
}

class QrOrderingApp extends StatefulWidget {
  const QrOrderingApp({super.key});

  @override
  State<QrOrderingApp> createState() => _QrOrderingAppState();
}

class _QrOrderingAppState extends State<QrOrderingApp> {
  late final AppState _state = AppState(api: buildOrderingApi());

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: MaterialApp(
        title: 'IPOT QR Ordering',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff0f766e),
            secondary: const Color(0xfff97316),
          ),
          scaffoldBackgroundColor: const Color(0xfffbfaf7),
          appBarTheme: const AppBarTheme(centerTitle: false),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              side: BorderSide(color: Color(0xffe7e5df)),
            ),
          ),
        ),
        home: const ScannerScreen(),
      ),
    );
  }
}
