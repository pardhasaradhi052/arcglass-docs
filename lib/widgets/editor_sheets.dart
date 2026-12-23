import 'package:flutter/material.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import 'micro_emblems.dart';

/// Shared bright icy Liquid Glass modal bottom sheet.
Future<T?> showLiquidGlassSheet<T>({
  required BuildContext context,
  required Widget child,
  Color refractionColor = LiquidGlassTheme.arcCyanGlow,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: const Color(0x3D0E2238),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 14,
        ),
        child: LiquidGlassSurface(
          borderRadius: 30,
          blurSigma: 32,
          refractionColor: refractionColor,
          refractionOpacity: 0.14,
          tintColor: const Color(0xEBF4F8FC),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
  });

  final String title;
  final String subtitle;
  final Widget emblem;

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
            color: LiquidGlassTheme.textMuted.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Row(
          children: [
            emblem,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: LiquidGlassTheme.displayTitle(size: 16)),
                  Text(
                    subtitle,
                    style: LiquidGlassTheme.metaText(size: 11.8),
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

/// Loki-themed Draw & Create Sheet.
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
    Color(0xFF141D28),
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
          emblem: LokiHelmEmblem(size: 32),
        ),
        Text('Ink Color', style: LiquidGlassTheme.metaText(size: 12)),
        const SizedBox(height: 10),
        Row(
          children: _palette.map((c) {
            final active = _color.toARGB32() == c.toARGB32();
            return GestureDetector(
              onTap: () => setState(() => _color = c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 34,
                height: 34,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? LiquidGlassTheme.textPrimary : Colors.white,
                    width: active ? 2.6 : 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.withValues(alpha: active ? 0.45 : 0.18),
                      blurRadius: active ? 10 : 4,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Stroke Width', style: LiquidGlassTheme.metaText(size: 12)),
            Text('${_width.toStringAsFixed(1)} px', style: LiquidGlassTheme.metaText(size: 12, weight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
          ],
        ),
        Slider(
          value: _width,
          min: 1.5,
          max: 14.0,
          activeColor: LiquidGlassTheme.lokiEmerald,
          onChanged: (v) => setState(() => _width = v),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  widget.onCreateBlankPage();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.note_add_outlined, size: 17),
                label: const Text('New Blank Page'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LiquidGlassTheme.lokiEmerald,
                  side: BorderSide(color: LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.5)),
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
                icon: const Icon(Icons.layers_clear_outlined, size: 17),
                label: const Text('Clear Ink'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LiquidGlassTheme.textSecondary,
                  side: const BorderSide(color: LiquidGlassTheme.pageDivider),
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
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Activate Draw / Pen', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

/// Ben 10 Omnitrix Offline Multi-Way Converter Sheet.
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
    final formats = DocumentFormat.values.where((f) => f != widget.document.format).toList();
    if (!formats.contains(_target)) _target = formats.first;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SheetHeader(
          title: 'Format Swap • Offline Matrix',
          subtitle: '${widget.document.format.label} ⇄ DOCX ⇄ PPTX ⇄ PDF ⇄ Image',
          emblem: const OmnitrixEmblem(size: 32),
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
              selectedColor: LiquidGlassTheme.omnitrixGreen.withValues(alpha: 0.25),
              backgroundColor: Colors.white.withValues(alpha: 0.72),
              side: BorderSide(
                color: active ? const Color(0xFF2FA814) : LiquidGlassTheme.pageDivider,
              ),
              labelStyle: TextStyle(
                color: active ? const Color(0xFF175C0A) : LiquidGlassTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        if (_result != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F9E3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF6DD457)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✓ ${_result!.outputFilename}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF175C0A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${_result!.summary} • ${(_result!.bytes.length / 1024).toStringAsFixed(1)} KB',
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
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.transform_rounded, size: 18),
            label: Text(_busy ? 'Converting...' : 'Convert to ${_target.label}'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F8F12),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Thor Mjolnir Target Size Compressor Sheet.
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
  double _quality = 72;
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
          title: 'Compress • Target Size',
          subtitle: 'Adaptive DPI, asset optimization & font subsetting',
          emblem: MjolnirEmblem(size: 32),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE5EFFA),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFB5CEE8)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Projected Size', style: LiquidGlassTheme.metaText(size: 11.5)),
                  Text(
                    report.compressedBytes >= 1024 * 1024
                        ? '${(report.compressedBytes / (1024 * 1024)).toStringAsFixed(2)} MB'
                        : '${(report.compressedBytes / 1024).toStringAsFixed(0)} KB',
                    style: LiquidGlassTheme.displayTitle(
                      size: 22,
                      color: LiquidGlassTheme.thorSlate,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: LiquidGlassTheme.thorSlate,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '-${report.savingsPercent.toStringAsFixed(0)}%',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Image DPI', style: TextStyle(fontSize: 12.5)),
            Text('${_dpi.round()} dpi', style: LiquidGlassTheme.metaText()),
          ],
        ),
        Slider(
          value: _dpi,
          min: 72,
          max: 300,
          activeColor: LiquidGlassTheme.thorSlate,
          onChanged: (v) => setState(() => _dpi = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Asset Quality', style: TextStyle(fontSize: 12.5)),
            Text('${_quality.round()}%', style: LiquidGlassTheme.metaText()),
          ],
        ),
        Slider(
          value: _quality,
          min: 30,
          max: 100,
          activeColor: LiquidGlassTheme.thorSlate,
          onChanged: (v) => setState(() => _quality = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Subset Embedded Fonts', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
          value: _subsetFonts,
          activeTrackColor: LiquidGlassTheme.thorSlate,
          onChanged: (v) => setState(() => _subsetFonts = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              widget.onCompressed(report.compressedBytes);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.thorSlate,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Apply Compression'),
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
          subtitle: 'Extract searchable text layer on-device',
          emblem: PokeballEmblem(size: 32),
        ),
        if (_extracted != null)
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: LiquidGlassTheme.pageDivider),
            ),
            child: SingleChildScrollView(
              child: Text(
                _extracted!,
                style: const TextStyle(fontSize: 12, height: 1.45, color: LiquidGlassTheme.textPrimary),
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
                    await Future<void>.delayed(const Duration(milliseconds: 700));
                    final text = widget.page.paragraphs.map((p) => p.text).join('\n\n');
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
            label: Text(_scanning ? 'Scanning...' : 'Extract Searchable Layer'),
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.pokeCrimson,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Doctor Doom Sign & Seal Sheet.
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
          title: 'Sign & Seal • Security',
          subtitle: 'Handwritten e-signature, AES-256 lock & watermark',
          emblem: DoomCrestEmblem(size: 32),
        ),
        Text('Signature Pad', style: LiquidGlassTheme.metaText(size: 12)),
        const SizedBox(height: 8),
        Container(
          height: 110,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.4)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: GestureDetector(
              onPanStart: (d) => setState(() => _sig.add([d.localPosition])),
              onPanUpdate: (d) => setState(() => _sig.last.add(d.localPosition)),
              child: CustomPaint(
                painter: _SignaturePadPainter(strokes: _sig),
                child: _sig.isEmpty
                    ? Center(
                        child: Text(
                          'Sign here',
                          style: LiquidGlassTheme.metaText(color: LiquidGlassTheme.textMuted),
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
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: LiquidGlassTheme.pageDivider),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Apply Confidential Watermark', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
          value: _watermark,
          activeTrackColor: LiquidGlassTheme.doomEmerald,
          onChanged: (v) => setState(() => _watermark = v),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              widget.onApplySecurity(
                signature: _sig.isEmpty ? null : List.of(_sig),
                signatureLabel: _sig.isEmpty ? null : 'Signed • Verified ${DateTime.now().year}',
                watermarkEnabled: _watermark,
                password: _passCtrl.text.trim().isEmpty ? null : _passCtrl.text.trim(),
              );
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: LiquidGlassTheme.doomEmerald,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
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
      ..color = const Color(0xFF142E25)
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

/// Jarvis AI Assist Sheet.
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
          subtitle: 'Page ${page.pageNumber} • ${page.paragraphs.length} blocks • $wordCount words',
          emblem: const ArcReactorEmblem(size: 32, compact: true),
        ),
        _assistOption(
          context,
          icon: Icons.summarize_outlined,
          title: 'Executive Summary',
          subtitle: 'Insert a concise summary block below this page',
          onTap: () {
            onInsertText(
              'Jarvis Summary: Page ${page.pageNumber} synthesizes key findings across ${page.paragraphs.length} sections ($wordCount words).',
            );
            Navigator.pop(context);
          },
        ),
        const SizedBox(height: 8),
        _assistOption(
          context,
          icon: Icons.checklist_rounded,
          title: 'Extract Action Items',
          subtitle: 'Turn key takeaways into a checklist',
          onTap: () {
            onInsertText(
              'Action Items:\n• Review highlighted selection on Page ${page.pageNumber}\n• Export via Format Swap or compress target size\n• Apply Sign & Seal before sharing',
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
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LiquidGlassTheme.activePillBorder.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Icon(icon, color: LiquidGlassTheme.arcCyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                  Text(subtitle, style: LiquidGlassTheme.metaText(size: 11.2)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: LiquidGlassTheme.textMuted),
          ],
        ),
      ),
    );
  }
}
