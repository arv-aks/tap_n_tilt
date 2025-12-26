import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tap_n_tilt/src/routes/app_router.dart';

class TapNtTiltApp extends ConsumerWidget {
  const TapNtTiltApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return MaterialApp.router(
      title: 'Tap & Tilt: Color Drop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF536DFE),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      routerConfig: appRouter,
    );
  }
}
