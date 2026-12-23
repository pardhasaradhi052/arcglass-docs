import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import '../widgets/editor_sheets.dart';
import '../widgets/micro_emblems.dart';
import 'document_reader_screen.dart';

/// Standalone App Drawer hub in bright icy frosted Liquid Glass.
class HomeHubScreen extends StatefulWidget {
  const HomeHubScreen({
    super.key,
    required this.tiltController,
    this.externalDocument,
  });

  final ZeroGravityTiltController tiltController;
  final DocumentModel? externalDocument;

  @override
  State<HomeHubScreen> createState() => _HomeHubScreenState();
}

class _HomeHubScreenState extends State<HomeHubScreen> {
  final List<DocumentModel> _library = DocumentEngine.createSampleLibrary();
  DocumentFormat? _filter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (widget.externalDocument != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _insertAndOpen(widget.externalDocument!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant HomeHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalDocument != null &&
        widget.externalDocument?.id != oldWidget.externalDocument?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _insertAndOpen(widget.externalDocument!);
      });
    }
  }

  void _insertAndOpen(DocumentModel doc) {
    setState(() => _library.insert(0, doc));
    _openDocument(doc);
  }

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
    final titleCtrl = TextEditingController(text: 'Loki_Canvas_01');
    final format = await showLiquidGlassSheet<DocumentFormat>(
      context: context,
      refractionColor: LiquidGlassTheme.lokiEmerald,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const LokiHelmEmblem(size: 32),
              const SizedBox(width: 10),
              Text(
                'Loki • Create / Draw',
                style: LiquidGlassTheme.displayTitle(size: 17),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Start a blank canvas or document ready for freehand emerald-gold drawing.',
            style: LiquidGlassTheme.metaText(size: 12),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: titleCtrl,
            decoration: InputDecoration(
              labelText: 'Document / Canvas Title',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: LiquidGlassTheme.pageDivider),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                    foregroundColor: LiquidGlassTheme.lokiEmerald,
                    side: BorderSide(color: LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.55)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (context, anim, _) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          child: DocumentReaderScreen(
            document: doc,
            tiltController: widget.tiltController,
            startInEditMode: startInEditMode,
            onDocumentUpdated: (_) => setState(() {}),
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
          backgroundColor: LiquidGlassTheme.iceCanvas,
          body: Stack(
            children: [
              // Subtle soft icy light gradient
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        LiquidGlassTheme.iceCanvasSoft,
                        LiquidGlassTheme.iceCanvas,
                        const Color(0xFFD9E5EF),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Frosted Header Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: LiquidGlassSurface(
                          borderRadius: LiquidGlassTheme.pillRadius,
                          blurSigma: 28,
                          tiltOffset: tilt,
                          tintColor: const Color(0xE0F4F8FC),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const ArcReactorEmblem(size: 40, animate: true),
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
                                      'Viewer • Jarvis Editor • Offline Converter',
                                      style: LiquidGlassTheme.metaText(size: 11),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Open file',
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

                    // Dual Action Cards: Open File / Image + Loki Create / Draw
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: LiquidRippleLayer(
                                borderRadius: 24,
                                onTap: _pickAnyDocument,
                                child: LiquidGlassSurface(
                                  borderRadius: 24,
                                  blurSigma: 24,
                                  tiltOffset: tilt,
                                  tintColor: const Color(0xE8F6FAFD),
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: LiquidGlassTheme.activePillFill,
                                          borderRadius: BorderRadius.circular(13),
                                        ),
                                        child: const Icon(
                                          Icons.upload_file_rounded,
                                          color: LiquidGlassTheme.steelCyan,
                                          size: 21,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Open File / Image',
                                        style: LiquidGlassTheme.displayTitle(size: 14),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'PDF, DOCX, PPTX, TXT, PNG',
                                        style: LiquidGlassTheme.metaText(size: 10.6),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LiquidRippleLayer(
                                borderRadius: 24,
                                rippleColor: LiquidGlassTheme.lokiEmerald,
                                onTap: _createWithLoki,
                                child: LiquidGlassSurface(
                                  borderRadius: 24,
                                  blurSigma: 24,
                                  tiltOffset: tilt,
                                  refractionColor: LiquidGlassTheme.lokiEmerald,
                                  refractionOpacity: 0.10,
                                  tintColor: const Color(0xE8F3FAF6),
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const LokiHelmEmblem(size: 38),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Create / Draw',
                                        style: LiquidGlassTheme.displayTitle(size: 14),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Loki blank canvas & ink',
                                        style: LiquidGlassTheme.metaText(size: 10.6),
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
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: 'Search documents...',
                            hintStyle: LiquidGlassTheme.metaText(
                              size: 13,
                              color: LiquidGlassTheme.textMuted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: LiquidGlassTheme.textMuted,
                            ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.80),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: Colors.white),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: Colors.white),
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

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                        child: Text(
                          'Recent Documents',
                          style: LiquidGlassTheme.metaText(
                            size: 12,
                            weight: FontWeight.w600,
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
                          return _buildDocumentTile(_filteredLibrary[index], tilt);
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
        selectedColor: LiquidGlassTheme.activePillFill,
        backgroundColor: Colors.white.withValues(alpha: 0.72),
        side: BorderSide(
          color: active ? LiquidGlassTheme.activePillBorder : Colors.white,
        ),
        labelStyle: TextStyle(
          fontSize: 11.8,
          fontWeight: FontWeight.w600,
          color: active
              ? LiquidGlassTheme.textPrimary
              : LiquidGlassTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildDocumentTile(DocumentModel doc, Offset tilt) {
    return LiquidRippleLayer(
      borderRadius: 20,
      onTap: () => _openDocument(doc),
      child: LiquidGlassSurface(
        borderRadius: 20,
        blurSigma: 20,
        elevation: 6,
        tiltOffset: tilt,
        tintColor: const Color(0xEAF7FAFD),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: doc.format.badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: doc.format.badgeColor.withValues(alpha: 0.35),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                doc.format.label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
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
                    style: LiquidGlassTheme.displayTitle(size: 14.2, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Page 1 of ${doc.pages.length} • ${doc.formattedSize}${doc.isEncrypted ? ' • AES-256' : ''}',
                    style: LiquidGlassTheme.metaText(size: 11.2),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit',
              onPressed: () => _openDocument(doc, startInEditMode: true),
              icon: const Icon(
                Icons.edit_outlined,
                size: 19,
                color: LiquidGlassTheme.arcCyan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
