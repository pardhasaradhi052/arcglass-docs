import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'engine/document_engine.dart';
import 'models/document_model.dart';
import 'physics/liquid_physics.dart';
import 'screens/home_hub_screen.dart';
import 'theme/liquid_glass_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge full-screen system chrome with DARK icons for icy light glass
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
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
  static const _intentChannel = MethodChannel('com.arcglass.docs/intent');
  final ZeroGravityTiltController _tiltController = ZeroGravityTiltController();
  DocumentModel? _externalDoc;

  @override
  void initState() {
    super.initState();
    _tiltController.start();
    _listenForExternalDocuments();
  }

  Future<void> _listenForExternalDocuments() async {
    _intentChannel.setMethodCallHandler((call) async {
      if (call.method == 'onDocumentReceived') {
        _handleIncomingPayload(call.arguments);
      }
    });
    try {
      final initial = await _intentChannel.invokeMethod<dynamic>('getInitialDocument');
      if (initial != null) {
        _handleIncomingPayload(initial);
      }
    } catch (_) {
      // Non-Android / standalone launch
    }
  }

  void _handleIncomingPayload(dynamic raw) {
    if (raw is! Map) return;
    final name = raw['name'] as String?;
    final bytes = raw['bytes'] as Uint8List?;
    if (name == null || bytes == null || bytes.isEmpty) return;
    final doc = DocumentEngine.loadFromBytes(filename: name, bytes: bytes);
    if (mounted) {
      setState(() => _externalDoc = doc);
    }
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
      home: HomeHubScreen(
        tiltController: _tiltController,
        externalDocument: _externalDoc,
      ),
    );
  }
}
