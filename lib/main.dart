import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'physics/liquid_physics.dart';
import 'screens/home_hub_screen.dart';
import 'theme/liquid_glass_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge full-screen system chrome optimized for OLED / Poco F5 120Hz displays
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const ArcGlassDocsApp());
}

class ArcGlassDocsApp extends StatefulWidget {
  const ArcGlassDocsApp({super.key});

  @override
  State<ArcGlassDocsApp> createState() => _ArcGlassDocsAppState();
}

class _ArcGlassDocsAppState extends State<ArcGlassDocsApp> {
  final ZeroGravityTiltController _tiltController = ZeroGravityTiltController();

  @override
  void initState() {
    super.initState();
    _tiltController.start();
  }

  @override
  void dispose() {
    _tiltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ArcGlass Docs',
      debugShowCheckedModeBanner: false,
      theme: LiquidGlassTheme.buildTheme(),
      home: HomeHubScreen(tiltController: _tiltController),
    );
  }
}
