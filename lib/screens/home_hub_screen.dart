import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import '../widgets/editor_sheets.dart';
import '../widgets/micro_emblems.dart';
import 'document_reader_screen.dart';

/// Standalone App Drawer hub: opens as a fluid Liquid Glass document editor
/// where users can pick any PDF/DOCX/PPTX/TXT/MD/image file, create a new
/// blank Loki canvas, or launch recent documents directly.
class HomeHubScreen extends StatefulWidget {
  const HomeHubScreen({
    super.key,
    required this.tiltController,
  });

  final ZeroGravityTiltController tiltController;

  @override
  State<HomeHubScreen> createState() => _HomeHubScreenState();
}

class _HomeHubScreenState extends State<HomeHubScreen> {
  final List<DocumentModel> _library = DocumentEngine.createSampleLibrary();
  DocumentFormat? _filter;
  String _query = '';

  Future<void> _pickAnyDocument() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'txt',
          'md',
          'png',
          'jpg',
          'jpeg',
        ],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      final doc = DocumentEngine.loadFromBytes(
        filename: file.name,
        bytes: bytes,
      );
      setState(() => _library.insert(0, doc));
      if (mounted) _openDocument(doc, startInEditMode: false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file: $e')),
      );
    }
  }

  Future<void> _createWithLoki() async {
    final titleCtrl = TextEditingController(text: 'Loki_Sketch_01');
    final format = await showLiquidGlassSheet<DocumentFormat>(
      context: context,
      refractionColor: LiquidGlassTheme.lokiEmerald,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const LokiHelmEmblem(size: 24),
              const SizedBox(width: 10),
              Text(
                'Loki • Create / Draw New',
                style: LiquidGlassTheme.displayTitle(size: 17),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Start a blank canvas or structured document ready for freehand emerald-gold drawing.',
            style: TextStyle(fontSize: 12, color: LiquidGlassTheme.textSecondary),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: titleCtrl,
            decoration: InputDecoration(
              labelText: 'Document / Canvas Title',
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, DocumentFormat.pdf),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('PDF Canvas'),
                  style: FilledButton.styleFrom(
                    backgroundColor: LiquidGlassTheme.lokiEmerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, DocumentFormat.md),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('Markdown'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LiquidGlassTheme.lokiGold,
                    side: BorderSide(
                      color: LiquidGlassTheme.lokiGold.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (format == null) return;
    final created = DocumentEngine.createBlankDocument(
      title: titleCtrl.text,
      format: format,
    );
    setState(() => _library.insert(0, created));
    if (mounted) _openDocument(created, startInEditMode: true);
  }

  void _openDocument(DocumentModel doc, {bool startInEditMode = false}) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, anim, _) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          child: DocumentReaderScreen(
            document: doc,
            tiltController: widget.tiltController,
            startInEditMode: startInEditMode,
            onDocumentUpdated: (updated) {
              setState(() {});
            },
          ),
        ),
      ),
    );
  }

  List<DocumentModel> get _filteredLibrary {
    return _library.where((d) {
      final matchesFormat = _filter == null || d.format == _filter;
      final matchesQuery = _query.trim().isEmpty ||
          d.title.toLowerCase().contains(_query.trim().toLowerCase());
      return matchesFormat && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.tiltController,
      builder: (context, _) {
        final tilt = widget.tiltController.tilt;

        return Scaffold(
          backgroundColor: LiquidGlassTheme.obsidianVoid,
          body: Stack(
            children: [
              // Subtle ambient zero-gravity glow
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.75 + tilt.dx * 0.15, -0.82 + tilt.dy * 0.15),
                      radius: 1.25,
                      colors: [
                        LiquidGlassTheme.arcCyan.withValues(alpha: 0.14),
                        LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.06),
                        LiquidGlassTheme.obsidianVoid,
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Floating Header Pill
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                        child: LiquidGlassSurface(
                          borderRadius: LiquidGlassTheme.pillRadius,
                          blurSigma: 35,
                          tiltOffset: tilt,
                          tintColor: const Color(0x88101826),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          child: Row(
                            children: [
                              const ArcReactorEmblem(size: 34, animate: true),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ArcGlass Docs',
                                      style: LiquidGlassTheme.displayTitle(size: 18),
                                    ),
                                    Text(
                                      'Offline Reader • Editor • Converter',
                                      style: LiquidGlassTheme.monoMeta(size: 10.2),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Open any file',
                                onPressed: _pickAnyDocument,
                                icon: const Icon(
                                  Icons.folder_open_rounded,
                                  color: LiquidGlassTheme.arcCyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Primary Dual Actions: Open File + Loki Create/Draw
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: LiquidRippleLayer(
                                borderRadius: 28,
                                rippleColor: LiquidGlassTheme.arcCyan,
                                onTap: _pickAnyDocument,
                                child: LiquidGlassSurface(
                                  borderRadius: 28,
                                  blurSigma: 32,
                                  tiltOffset: tilt,
                                  refractionColor: LiquidGlassTheme.arcCyan,
                                  refractionOpacity: 0.14,
                                  tintColor: const Color(0x88101C2E),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.18),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: const Icon(
                                          Icons.upload_file_rounded,
                                          color: LiquidGlassTheme.arcCyan,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'Open File / Image',
                                        style: LiquidGlassTheme.displayTitle(size: 14.5),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'PDF, DOCX, PPTX, TXT, PNG',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: LiquidGlassTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LiquidRippleLayer(
                                borderRadius: 28,
                                rippleColor: LiquidGlassTheme.lokiEmerald,
                                onTap: _createWithLoki,
                                child: LiquidGlassSurface(
                                  borderRadius: 28,
                                  blurSigma: 32,
                                  tiltOffset: tilt,
                                  refractionColor: LiquidGlassTheme.lokiEmerald,
                                  refractionOpacity: 0.16,
                                  tintColor: const Color(0x880E1E1A),
                                  borderColor: LiquidGlassTheme.lokiGold.withValues(alpha: 0.34),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.20),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: LiquidGlassTheme.lokiGold.withValues(alpha: 0.40),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: const LokiHelmEmblem(size: 22),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'Create / Draw',
                                        style: LiquidGlassTheme.displayTitle(size: 14.5),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Loki blank canvas & ink',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: LiquidGlassTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Search Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                        child: TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: 'Search documents...',
                            hintStyle: const TextStyle(color: LiquidGlassTheme.textSecondary, fontSize: 13),
                            prefixIcon: const Icon(Icons.search_rounded, size: 20, color: LiquidGlassTheme.textSecondary),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.06),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Format Filter Chips
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            _filterChip('All', null),
                            _filterChip('PDF', DocumentFormat.pdf),
                            _filterChip('DOCX', DocumentFormat.docx),
                            _filterChip('PPTX', DocumentFormat.pptx),
                            _filterChip('MD', DocumentFormat.md),
                            _filterChip('PNG', DocumentFormat.png),
                          ],
                        ),
                      ),
                    ),

                    // Section Heading
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Text(
                          'Recent Documents',
                          style: LiquidGlassTheme.monoMeta(
                            size: 11.2,
                            color: LiquidGlassTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),

                    // Document List
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                      sliver: SliverList.separated(
                        itemCount: _filteredLibrary.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final doc = _filteredLibrary[index];
                          return _buildDocumentTile(doc, tilt);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterChip(String label, DocumentFormat? format) {
    final active = _filter == format;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _filter = format),
        selectedColor: LiquidGlassTheme.arcCyan.withValues(alpha: 0.22),
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        side: BorderSide(
          color: active
              ? LiquidGlassTheme.arcCyan.withValues(alpha: 0.65)
              : Colors.white.withValues(alpha: 0.12),
        ),
        labelStyle: TextStyle(
          fontSize: 11.8,
          fontWeight: FontWeight.w600,
          color: active ? LiquidGlassTheme.arcCyan : LiquidGlassTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildDocumentTile(DocumentModel doc, Offset tilt) {
    return LiquidRippleLayer(
      borderRadius: 24,
      rippleColor: doc.format.badgeColor,
      onTap: () => _openDocument(doc),
      child: LiquidGlassSurface(
        borderRadius: 24,
        blurSigma: 26,
        elevation: 10,
        tiltOffset: tilt,
        refractionColor: doc.format.badgeColor,
        refractionOpacity: 0.08,
        tintColor: const Color(0x7A121B2A),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: doc.format.badgeColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: doc.format.badgeColor.withValues(alpha: 0.42),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                doc.format.label,
                style: LiquidGlassTheme.monoMeta(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: doc.format.badgeColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${doc.pages.length} page${doc.pages.length == 1 ? '' : 's'} • ${doc.formattedSize}${doc.isEncrypted ? ' • AES-256' : ''}',
                    style: LiquidGlassTheme.monoMeta(size: 10.5),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit directly',
              onPressed: () => _openDocument(doc, startInEditMode: true),
              icon: const Icon(
                Icons.edit_outlined,
                size: 19,
                color: LiquidGlassTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
