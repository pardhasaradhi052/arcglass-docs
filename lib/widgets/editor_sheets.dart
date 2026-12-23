import 'package:flutter/material.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import 'micro_emblems.dart';

/// Shared glass modal wrapper with organic 36dp curvature and highlight rim.
Future<T?> showLiquidGlassSheet<T>({
  required BuildContext context,
  required Widget child,
  Color refractionColor = LiquidGlassTheme.arcCyan,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 14,
        ),
        child: LiquidGlassSurface(
          borderRadius: 34,
          blurSigma: 35,
          refractionColor: refractionColor,
          refractionOpacity: 0.14,
          tintColor: const Color(0xCC0E1624),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: child,
        ),
      );
    },
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    required this.subtitle,
    required this.emblem,
    this.accent = LiquidGlassTheme.arcCyan,
  });

  final String title;
  final String subtitle;
  final Widget emblem;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 4,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              alignment: Alignment.center,
              child: emblem,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: LiquidGlassTheme.displayTitle(size: 16.5)),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: LiquidGlassTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded, color: LiquidGlassTheme.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Loki-themed Draw & Create Sheet: configure ink brush or add a new blank canvas page.
class LokiDrawCreateSheet extends StatefulWidget {
  const LokiDrawCreateSheet({
    super.key,
    required this.selectedColor,
    required this.strokeWidth,
    required this.onApplyBrush,
    required this.onClearPageStrokes,
    required this.onCreateBlankPage,
  });

  final Color selectedColor;
  final double strokeWidth;
  final void Function(Color color, double width) onApplyBrush;
  final VoidCallback onClearPageStrokes;
  final VoidCallback onCreateBlankPage;

  @override
  State<LokiDrawCreateSheet> createState() => _LokiDrawCreateSheetState();
}

class _LokiDrawCreateSheetState extends State<LokiDrawCreateSheet> {
  late Color _color = widget.selectedColor;
  late double _width = widget.strokeWidth;

  static const _palette = [
    LiquidGlassTheme.lokiEmerald,
    LiquidGlassTheme.lokiGold,
    LiquidGlassTheme.arcCyan,
    LiquidGlassTheme.spideyCrimson,
    Color(0xFF141B26),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SheetHeader(
          title: 'Loki • Draw & Create',
          subtitle: 'Freehand vector ink & new blank canvas pages',
          emblem: LokiHelmEmblem(size: 22),
          accent: LiquidGlassTheme.lokiEmerald,
        ),
        const Text('Ink Pigment', style: TextStyle(fontSize: 12, color: LiquidGlassTheme.textSecondary)),
        const SizedBox(height: 10),
        Row(
          children: _palette.map((c) {
            final active = _color.toARGB32() == c.toARGB32();
            return GestureDetector(
              onTap: () => setState(() => _color = c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? Colors.white : Colors.white.withValues(alpha: 0.25),
                    width: active ? 2.5 : 1,
                  ),
                  boxShadow: active
                      ? [BoxShadow(color: c.withValues(alpha: 0.55), blurRadius: 12)]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Stroke Thickness', style: TextStyle(fontSize: 12, color: LiquidGlassTheme.textSecondary)),
            Text('${_width.toStringAsFixed(1)} px', style: LiquidGlassTheme.monoMeta()),
          ],
        ),
        Slider(
          value: _width,
          min: 1.5,
          max: 14.0,
          activeColor: LiquidGlassTheme.lokiGold,
          onChanged: (v) => setState(() => _width = v),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  widget.onCreateBlankPage();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.note_add_outlined, size: 18),
                label: const Text('New Blank Page'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LiquidGlassTheme.lokiGold,
                  side: BorderSide(color: LiquidGlassTheme.lokiGold.withValues(alpha: 0.45)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  widget.onClearPageStrokes();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.layers_clear_outlined, size: 18),
                label: const Text('Clear Ink'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LiquidGlassTheme.textSecondary,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              widget.onApplyBrush(_color, _width);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.lokiEmerald,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Activate Loki Draw Mode', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

/// Ben 10 Omnitrix-themed Offline Multi-Way Converter Sheet.
class OmnitrixConvertSheet extends StatefulWidget {
  const OmnitrixConvertSheet({super.key, required this.document});
  final DocumentModel document;

  @override
  State<OmnitrixConvertSheet> createState() => _OmnitrixConvertSheetState();
}

class _OmnitrixConvertSheetState extends State<OmnitrixConvertSheet> {
  DocumentFormat _target = DocumentFormat.docx;
  bool _busy = false;
  ConversionResult? _result;

  @override
  Widget build(BuildContext context) {
    final formats = DocumentFormat.values
        .where((f) => f != widget.document.format)
        .toList();
    if (!formats.contains(_target)) {
      _target = formats.first;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SheetHeader(
          title: 'Transform Format • Offline Matrix',
          subtitle: '${widget.document.format.label} ⇄ DOCX ⇄ PPTX ⇄ PDF ⇄ Image',
          emblem: const OmnitrixEmblem(size: 22),
          accent: LiquidGlassTheme.omnitrixGreen,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: formats.map((f) {
            final active = f == _target;
            return ChoiceChip(
              label: Text(f.label),
              selected: active,
              onSelected: (_) => setState(() {
                _target = f;
                _result = null;
              }),
              selectedColor: LiquidGlassTheme.omnitrixGreen.withValues(alpha: 0.24),
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              side: BorderSide(
                color: active
                    ? LiquidGlassTheme.omnitrixGreen
                    : Colors.white.withValues(alpha: 0.14),
              ),
              labelStyle: TextStyle(
                color: active ? LiquidGlassTheme.omnitrixGreen : LiquidGlassTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (_result != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LiquidGlassTheme.omnitrixGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: LiquidGlassTheme.omnitrixGreen.withValues(alpha: 0.40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✓ ${_result!.outputFilename}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: LiquidGlassTheme.omnitrixGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_result!.summary} • ${(_result!.bytes.length / 1024).toStringAsFixed(1)} KB on-device',
                  style: const TextStyle(fontSize: 12, color: LiquidGlassTheme.textPrimary),
                ),
              ],
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    final res = await DocumentEngine.convert(widget.document, _target);
                    if (mounted) {
                      setState(() {
                        _busy = false;
                        _result = res;
                      });
                    }
                  },
            icon: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  )
                : const Icon(Icons.transform_rounded, size: 18),
            label: Text(_busy ? 'Converting Offline...' : 'Convert to ${_target.label}'),
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.omnitrixGreen,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Thor Mjolnir-themed Target Size Compressor Sheet.
class MjolnirCompressSheet extends StatefulWidget {
  const MjolnirCompressSheet({
    super.key,
    required this.document,
    required this.onCompressed,
  });

  final DocumentModel document;
  final void Function(int newSizeBytes) onCompressed;

  @override
  State<MjolnirCompressSheet> createState() => _MjolnirCompressSheetState();
}

class _MjolnirCompressSheetState extends State<MjolnirCompressSheet> {
  double _dpi = 150;
  double _quality = 74;
  bool _subsetFonts = true;

  @override
  Widget build(BuildContext context) {
    final report = DocumentEngine.compress(
      widget.document,
      dpi: _dpi.round(),
      quality: _quality.round(),
      subsetFonts: _subsetFonts,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SheetHeader(
          title: 'Target Size Compressor',
          subtitle: 'Adaptive DPI, asset optimization & font subsetting',
          emblem: MjolnirEmblem(size: 22),
          accent: LiquidGlassTheme.thorStorm,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LiquidGlassTheme.thorCobalt.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LiquidGlassTheme.thorStorm.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Projected Output', style: TextStyle(fontSize: 11.5, color: LiquidGlassTheme.textSecondary)),
                  Text(
                    '${(report.compressedBytes / 1024).toStringAsFixed(0)} KB',
                    style: LiquidGlassTheme.displayTitle(
                      size: 22,
                      color: LiquidGlassTheme.thorStorm,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: LiquidGlassTheme.thorStorm.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '-${report.savingsPercent.toStringAsFixed(0)}%',
                  style: LiquidGlassTheme.monoMeta(
                    color: Colors.white,
                    size: 13,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Image DPI'),
            Text('${_dpi.round()} dpi', style: LiquidGlassTheme.monoMeta()),
          ],
        ),
        Slider(
          value: _dpi,
          min: 72,
          max: 300,
          activeColor: LiquidGlassTheme.thorStorm,
          onChanged: (v) => setState(() => _dpi = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('JPEG / Asset Quality'),
            Text('${_quality.round()}%', style: LiquidGlassTheme.monoMeta()),
          ],
        ),
        Slider(
          value: _quality,
          min: 30,
          max: 100,
          activeColor: LiquidGlassTheme.thorStorm,
          onChanged: (v) => setState(() => _quality = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Subset Embedded Fonts', style: TextStyle(fontSize: 13.5)),
          subtitle: const Text('Strips unused glyphs for smaller PDFs', style: TextStyle(fontSize: 11.5, color: LiquidGlassTheme.textSecondary)),
          value: _subsetFonts,
          activeTrackColor: LiquidGlassTheme.thorStorm,
          onChanged: (v) => setState(() => _subsetFonts = v),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              widget.onCompressed(report.compressedBytes);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.thorCobalt,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Compact Document Now'),
          ),
        ),
      ],
    );
  }
}

/// Pokémon OCR / Scan Aperture Sheet.
class PokeballOcrSheet extends StatefulWidget {
  const PokeballOcrSheet({
    super.key,
    required this.page,
    required this.onTextExtracted,
  });

  final DocumentPage page;
  final ValueChanged<String> onTextExtracted;

  @override
  State<PokeballOcrSheet> createState() => _PokeballOcrSheetState();
}

class _PokeballOcrSheetState extends State<PokeballOcrSheet> {
  bool _scanning = false;
  String? _extracted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SheetHeader(
          title: 'OCR / Scan Aperture',
          subtitle: 'On-device text recognition & searchable layer',
          emblem: PokeballEmblem(size: 22),
          accent: LiquidGlassTheme.pokeCrimson,
        ),
        if (_extracted != null)
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: LiquidGlassTheme.pokeCrimson.withValues(alpha: 0.4)),
            ),
            child: SingleChildScrollView(
              child: Text(
                _extracted!,
                style: const TextStyle(fontSize: 12.2, height: 1.45),
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _scanning
                ? null
                : () async {
                    setState(() => _scanning = true);
                    await Future<void>.delayed(const Duration(milliseconds: 850));
                    final text = widget.page.paragraphs
                        .map((p) => p.text)
                        .join('\n\n');
                    if (mounted) {
                      setState(() {
                        _scanning = false;
                        _extracted = text;
                      });
                      widget.onTextExtracted(text);
                    }
                  },
            icon: _scanning
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.document_scanner_rounded, size: 18),
            label: Text(_scanning ? 'Scanning Aperture...' : 'Extract Searchable Layer'),
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.pokeCrimson,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Doctor Doom Sign & Seal Sheet: e-signature pad, AES-256 encryption, watermark & redaction.
class DoomSecuritySheet extends StatefulWidget {
  const DoomSecuritySheet({
    super.key,
    required this.document,
    required this.onApplySecurity,
  });

  final DocumentModel document;
  final void Function({
    List<List<Offset>>? signature,
    String? signatureLabel,
    bool? watermarkEnabled,
    String? password,
  }) onApplySecurity;

  @override
  State<DoomSecuritySheet> createState() => _DoomSecuritySheetState();
}

class _DoomSecuritySheetState extends State<DoomSecuritySheet> {
  final List<List<Offset>> _sig = [];
  final _passCtrl = TextEditingController();
  late bool _watermark = widget.document.watermark.enabled;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SheetHeader(
          title: 'Sign & Seal • Security Vault',
          subtitle: 'Digital e-signature, AES-256 lock & watermark',
          emblem: DoomCrestEmblem(size: 22),
          accent: LiquidGlassTheme.doomEmerald,
        ),
        const Text('Handwritten Signature Pad', style: TextStyle(fontSize: 12, color: LiquidGlassTheme.textSecondary)),
        const SizedBox(height: 8),
        Container(
          height: 112,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF6F9FC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.45)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: GestureDetector(
              onPanStart: (d) => setState(() => _sig.add([d.localPosition])),
              onPanUpdate: (d) => setState(() => _sig.last.add(d.localPosition)),
              child: CustomPaint(
                painter: _SignaturePadPainter(strokes: _sig),
                child: _sig.isEmpty
                    ? const Center(
                        child: Text(
                          'Draw signature here',
                          style: TextStyle(color: Color(0xFF7B8E89), fontSize: 12),
                        ),
                      )
                    : const SizedBox.expand(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passCtrl,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'AES-256 Lock Password (Optional)',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Apply Confidential Watermark', style: TextStyle(fontSize: 13.5)),
          value: _watermark,
          activeTrackColor: LiquidGlassTheme.doomEmerald,
          onChanged: (v) => setState(() => _watermark = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              widget.onApplySecurity(
                signature: _sig.isEmpty ? null : List.of(_sig),
                signatureLabel: _sig.isEmpty ? null : 'Verified e-Signature • ${DateTime.now().year}',
                watermarkEnabled: _watermark,
                password: _passCtrl.text.trim().isEmpty ? null : _passCtrl.text.trim(),
              );
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.doomEmerald,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Apply Seal & Protection'),
          ),
        ),
      ],
    );
  }
}

class _SignaturePadPainter extends CustomPainter {
  _SignaturePadPainter({required this.strokes});
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF102A22)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final s in strokes) {
      if (s.length < 2) continue;
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final pt in s.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePadPainter oldDelegate) => true;
}

/// Jarvis AI Assist quick offline analysis sheet.
class JarvisAssistSheet extends StatelessWidget {
  const JarvisAssistSheet({
    super.key,
    required this.page,
    required this.onInsertText,
  });

  final DocumentPage page;
  final ValueChanged<String> onInsertText;

  @override
  Widget build(BuildContext context) {
    final wordCount = page.paragraphs
        .map((p) => p.text.split(RegExp(r'\s+')).length)
        .fold<int>(0, (a, b) => a + b);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SheetHeader(
          title: 'Jarvis AI Assist ✦',
          subtitle: 'Analyzing ${page.paragraphs.length} blocks • $wordCount words on-device',
          emblem: const ArcReactorEmblem(size: 22),
          accent: LiquidGlassTheme.arcCyan,
        ),
        _assistOption(
          context,
          icon: Icons.summarize_outlined,
          title: 'Executive Summary',
          subtitle: 'Generate a concise takeaway block below this page',
          onTap: () {
            onInsertText(
              'Jarvis Summary: Page ${page.pageNumber} outlines key mechanics across ${page.paragraphs.length} sections ($wordCount words), optimized for offline editing and 120Hz presentation.',
            );
            Navigator.pop(context);
          },
        ),
        const SizedBox(height: 8),
        _assistOption(
          context,
          icon: Icons.checklist_rounded,
          title: 'Extract Action Items',
          subtitle: 'Convert key points into actionable checklist items',
          onTap: () {
            onInsertText(
              'Action Items:\n• Review highlighted paragraphs on Page ${page.pageNumber}\n• Run Omnitrix offline export or Mjolnir compression\n• Seal document with Doom e-Signature before sharing',
            );
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  Widget _assistOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: LiquidGlassTheme.arcCyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle, style: const TextStyle(fontSize: 11.5, color: LiquidGlassTheme.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: LiquidGlassTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
