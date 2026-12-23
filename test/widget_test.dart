import 'package:arcglass_docs/engine/document_engine.dart';
import 'package:arcglass_docs/main.dart';
import 'package:arcglass_docs/models/document_model.dart';
import 'package:arcglass_docs/physics/liquid_physics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LiquidSpring matches zeta=0.85 and omega=28 rad/s', () {
    expect(LiquidSpring.dampingRatio, 0.85);
    expect(LiquidSpring.naturalFrequency, 28.0);
    expect(LiquidSpring.stiffness, 784.0);
    expect(LiquidSpring.damping, closeTo(47.6, 0.01));
  });

  test('DocumentEngine converts, compresses, and encrypts offline', () async {
    final library = DocumentEngine.createSampleLibrary();
    final c2Paper = library.first;
    expect(c2Paper.title, 'C2 Paper Updated V1.pdf');

    final docx = await DocumentEngine.convert(c2Paper, DocumentFormat.docx);
    expect(docx.bytes.isNotEmpty, isTrue);
    expect(docx.outputFilename, 'C2 Paper Updated V1.docx');

    final pptx = await DocumentEngine.convert(c2Paper, DocumentFormat.pptx);
    expect(pptx.bytes.isNotEmpty, isTrue);

    final txt = await DocumentEngine.convert(c2Paper, DocumentFormat.txt);
    expect(txt.bytes.isNotEmpty, isTrue);

    final report = DocumentEngine.compress(
      c2Paper,
      dpi: 120,
      quality: 65,
      subsetFonts: true,
    );
    expect(report.compressedBytes, lessThan(report.originalBytes));
    expect(report.savingsPercent, greaterThan(20));

    final encrypted = DocumentEngine.encryptPayloadAes256('secret', 'jarvis2026');
    expect(encrypted.isNotEmpty, isTrue);
  });

  testWidgets('HomeHub renders Open File, Loki Create/Draw, and opens Jarvis Editor',
      (WidgetTester tester) async {
    // Poco F5 logical viewport
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const ArcGlassDocsApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ArcGlass Docs'), findsOneWidget);
    expect(find.text('Open File / Image'), findsOneWidget);
    expect(find.text('Create / Draw'), findsOneWidget);
    expect(find.text('C2 Paper Updated V1.pdf'), findsOneWidget);

    await tester.ensureVisible(find.text('C2 Paper Updated V1.pdf'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('C2 Paper Updated V1.pdf'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Mobile View'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Draw / Create'), findsOneWidget);
    expect(find.text('Transform'), findsOneWidget);
    expect(find.text('Compress'), findsOneWidget);
    expect(find.text('OCR / Scan'), findsOneWidget);
    expect(find.text('Sign & Seal'), findsOneWidget);
    expect(find.text('Jarvis AI ✦'), findsOneWidget);
  });
}
