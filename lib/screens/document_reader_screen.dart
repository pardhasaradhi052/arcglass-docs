import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import '../widgets/editor_sheets.dart';
import '../widgets/micro_emblems.dart';

enum _ReaderTab { mobileView, preview, edit }

enum _EditorCategory { text, markup, convert, pages, security }

enum _EditorTool { none, editText, addText, highlight, lokiDraw }

class DocumentReaderScreen extends StatefulWidget {
  const DocumentReaderScreen({
    super.key,
    required this.document,
    required this.tiltController,
    this.startInEditMode = false,
    this.onDocumentUpdated,
  });

  final DocumentModel document;
  final ZeroGravityTiltController tiltController;
  final bool startInEditMode;
  final ValueChanged<DocumentModel>? onDocumentUpdated;

  @override
  State<DocumentReaderScreen> createState() => _DocumentReaderScreenState();
}

class _DocumentReaderScreenState extends State<DocumentReaderScreen> {
  late final DocumentModel _doc = widget.document;
  final ScrollController _scrollController = ScrollController();

  bool _chromeVisible = true;
  bool _editorOpen = false;
  bool _mobileReflow = false;
  int _currentPageIndex = 0;

  _ReaderTab _activeTab = _ReaderTab.preview;
  _EditorCategory _activeCategory = _EditorCategory.text;
  _EditorTool _activeTool = _EditorTool.none;

  String? _selectedParagraphId;
  Color _lokiBrushColor = LiquidGlassTheme.lokiEmerald;
  double _lokiStrokeWidth = 3.2;

  double _currentFontSize = 12.0;
  String _currentFontFamily = 'Arial / Inter';
  Color _currentTextColor = const Color(0xFF14181F);

  final List<Map<String, dynamic>> _undoStack = [];
  final List<Map<String, dynamic>> _redoStack = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollUpdatePage);
    if (widget.startInEditMode) {
      _editorOpen = true;
      _activeTab = _ReaderTab.edit;
      if (_doc.pages.isNotEmpty && _doc.pages.first.paragraphs.length > 1) {
        _selectedParagraphId = _doc.pages.first.paragraphs[1].id;
      }
    }
  }

  void _onScrollUpdatePage() {
    if (!_scrollController.hasClients || _doc.pages.length <= 1) return;
    final approxPageHeight = 680.0;
    final idx = (_scrollController.offset / approxPageHeight)
        .round()
        .clamp(0, _doc.pages.length - 1);
    if (idx != _currentPageIndex) {
      setState(() => _currentPageIndex = idx);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  DocumentPage get _currentPage => _doc.pages[_currentPageIndex];

  void _pushUndoSnapshot() {
    _undoStack.add({
      'page': _currentPageIndex,
      'texts': _currentPage.paragraphs.map((p) => p.text).toList(),
      'highlights': _currentPage.paragraphs.map((p) => p.highlightColor).toList(),
      'strokes': List<InkStroke>.from(_currentPage.strokes),
    });
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    final snap = _undoStack.removeLast();
    _redoStack.add({
      'page': _currentPageIndex,
      'texts': _currentPage.paragraphs.map((p) => p.text).toList(),
      'highlights': _currentPage.paragraphs.map((p) => p.highlightColor).toList(),
      'strokes': List<InkStroke>.from(_currentPage.strokes),
    });
    final pIdx = snap['page'] as int;
    final page = _doc.pages[pIdx];
    final texts = snap['texts'] as List<String>;
    final highlights = snap['highlights'] as List<Color?>;
    setState(() {
      for (int i = 0; i < page.paragraphs.length && i < texts.length; i++) {
        page.paragraphs[i].text = texts[i];
        page.paragraphs[i].highlightColor = highlights[i];
      }
      page.strokes = List<InkStroke>.from(snap['strokes'] as List<InkStroke>);
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    final snap = _redoStack.removeLast();
    _undoStack.add({
      'page': _currentPageIndex,
      'texts': _currentPage.paragraphs.map((p) => p.text).toList(),
      'highlights': _currentPage.paragraphs.map((p) => p.highlightColor).toList(),
      'strokes': List<InkStroke>.from(_currentPage.strokes),
    });
    final pIdx = snap['page'] as int;
    final page = _doc.pages[pIdx];
    final texts = snap['texts'] as List<String>;
    final highlights = snap['highlights'] as List<Color?>;
    setState(() {
      for (int i = 0; i < page.paragraphs.length && i < texts.length; i++) {
        page.paragraphs[i].text = texts[i];
        page.paragraphs[i].highlightColor = highlights[i];
      }
      page.strokes = List<InkStroke>.from(snap['strokes'] as List<InkStroke>);
    });
  }

  void _toggleFullScreen() {
    if (_editorOpen) {
      setState(() => _selectedParagraphId = null);
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _chromeVisible = !_chromeVisible);
  }

  void _openJarvisEditor() {
    HapticFeedback.lightImpact();
    setState(() {
      _chromeVisible = true;
      _editorOpen = true;
      _activeTab = _ReaderTab.edit;
      if (_selectedParagraphId == null &&
          _currentPage.paragraphs.length > 1) {
        _selectedParagraphId = _currentPage.paragraphs[1].id;
      }
    });
  }

  void _exitEditor() {
    HapticFeedback.selectionClick();
    setState(() {
      _editorOpen = false;
      _activeTool = _EditorTool.none;
      _selectedParagraphId = null;
      _activeTab = _ReaderTab.preview;
    });
  }

  void _saveAndExitEditor() {
    HapticFeedback.mediumImpact();
    _doc.lastModified = DateTime.now();
    widget.onDocumentUpdated?.call(_doc);
    setState(() {
      _editorOpen = false;
      _activeTool = _EditorTool.none;
      _selectedParagraphId = null;
      _activeTab = _ReaderTab.preview;
    });
    _showGlassToast('Saved locally • ${_doc.title}');
  }

  void _showGlassToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(22, 0, 22, 92),
        content: LiquidGlassSurface(
          borderRadius: 24,
          blurSigma: 28,
          tintColor: const Color(0xF0F4F8FC),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: LiquidGlassTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editParagraphDialog(DocumentParagraph p) async {
    final ctrl = TextEditingController(text: p.text);
    final updated = await showLiquidGlassSheet<String>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Block', style: LiquidGlassTheme.displayTitle(size: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: ctrl,
            maxLines: 6,
            autofocus: true,
            style: const TextStyle(fontSize: 13.5, height: 1.45, color: LiquidGlassTheme.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: LiquidGlassTheme.pageDivider),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              style: FilledButton.styleFrom(
                backgroundColor: LiquidGlassTheme.arcCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Apply Update', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
    if (updated != null && updated != p.text) {
      _pushUndoSnapshot();
      setState(() => p.text = updated);
    }
  }

  void _addTextBlock() {
    _pushUndoSnapshot();
    setState(() {
      _currentPage.paragraphs.add(
        DocumentParagraph(
          id: 'added-${DateTime.now().microsecondsSinceEpoch}',
          text: 'New annotation block — tap to edit content.',
          fontSize: _currentFontSize,
          fontFamily: _currentFontFamily,
          color: _currentTextColor,
        ),
      );
    });
    _showGlassToast('Added new text block');
  }

  void _createBlankPage() {
    setState(() {
      _doc.pages.add(
        DocumentPage(
          pageNumber: _doc.pages.length + 1,
          paragraphs: [
            DocumentParagraph(
              id: 'blank-h-${_doc.pages.length + 1}',
              text: 'Canvas Page ${_doc.pages.length + 1}',
              isHeading: true,
              fontSize: 16,
            ),
          ],
          strokes: [],
          redactions: [],
        ),
      );
      _currentPageIndex = _doc.pages.length - 1;
      _activeTool = _EditorTool.lokiDraw;
    });
    _showGlassToast('New Loki canvas page added');
  }

  void _onCategoryTap(_EditorCategory cat) {
    setState(() => _activeCategory = cat);
    switch (cat) {
      case _EditorCategory.text:
        setState(() => _activeTool = _EditorTool.editText);
        break;
      case _EditorCategory.markup:
        setState(() => _activeTool = _EditorTool.highlight);
        break;
      case _EditorCategory.convert:
        showLiquidGlassSheet(
          context: context,
          refractionColor: LiquidGlassTheme.omnitrixGreen,
          child: OmnitrixConvertSheet(document: _doc),
        );
        break;
      case _EditorCategory.pages:
        _createBlankPage();
        break;
      case _EditorCategory.security:
        showLiquidGlassSheet(
          context: context,
          refractionColor: LiquidGlassTheme.doomEmerald,
          child: DoomSecuritySheet(
            document: _doc,
            onApplySecurity: ({
              List<List<Offset>>? signature,
              String? signatureLabel,
              bool? watermarkEnabled,
              String? password,
            }) {
              setState(() {
                if (signature != null) _doc.signaturePoints = signature;
                if (signatureLabel != null) _doc.signatureLabel = signatureLabel;
                if (watermarkEnabled != null) {
                  _doc.watermark = WatermarkConfig(enabled: watermarkEnabled);
                }
                if (password != null && password.isNotEmpty) {
                  DocumentEngine.encryptPayloadAes256(_doc.title, password);
                  _doc.isEncrypted = true;
                }
              });
              _showGlassToast('Security seal applied');
            },
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final botInset = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: widget.tiltController,
      builder: (context, _) {
        final tilt = widget.tiltController.tilt;

        return Scaffold(
          backgroundColor: LiquidGlassTheme.iceCanvas,
          body: Stack(
            children: [
              // Continuous Vertical Scrolling White Document Pages
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _toggleFullScreen,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: _activeTool == _EditorTool.lokiDraw
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      _editorOpen ? 10 : 0,
                      _chromeVisible ? topInset + 70 : topInset + 8,
                      _editorOpen ? 10 : 0,
                      _editorOpen ? 316 + botInset : (_chromeVisible ? 90 + botInset : 24 + botInset),
                    ),
                    itemCount: _doc.pages.length,
                    separatorBuilder: (_, _) => Container(
                      height: _editorOpen ? 12 : 10,
                      color: _editorOpen ? Colors.transparent : LiquidGlassTheme.iceCanvas,
                      alignment: Alignment.center,
                      child: _editorOpen
                          ? null
                          : Container(
                              height: 1.5,
                              color: LiquidGlassTheme.pageDivider,
                            ),
                    ),
                    itemBuilder: (context, index) => _buildPaperPage(_doc.pages[index]),
                  ),
                ),
              ),

              // Top Frosted Icy Liquid Glass Bar (State 1 & State 2)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LiquidSpringPosition(
                  visible: _chromeVisible,
                  hiddenOffset: const Offset(0, -110),
                  child: _editorOpen
                      ? _buildEditorTopBar(topInset, tilt)
                      : _buildReaderTopBar(topInset, tilt),
                ),
              ),

              // State 1 Bottom Slim Floating Capsule (3 options with icons)
              Positioned(
                bottom: botInset + 14,
                left: 18,
                right: 18,
                child: LiquidSpringPosition(
                  visible: _chromeVisible && !_editorOpen,
                  hiddenOffset: const Offset(0, 110),
                  child: _buildMinimalBottomCapsule(tilt),
                ),
              ),

              // State 2 Expanded Jarvis Editor Tray
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: LiquidSpringPosition(
                  visible: _editorOpen,
                  hiddenOffset: const Offset(0, 360),
                  scaleWhenHidden: 0.96,
                  child: _buildJarvisEditorSheet(botInset, tilt),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Reference Image 1 Top Bar: frosted icy bar, circle ←, bold title + meta, pulsing Arc Reactor.
  Widget _buildReaderTopBar(double topInset, Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: 0,
      blurSigma: 28,
      elevation: 6,
      tiltOffset: tilt,
      tintColor: const Color(0xDCF2F7FB),
      borderColor: Colors.white.withValues(alpha: 0.85),
      padding: EdgeInsets.fromLTRB(14, topInset + 8, 14, 10),
      child: Row(
        children: [
          LiquidRippleLayer(
            borderRadius: 99,
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.88),
                border: Border.all(color: Colors.white, width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: LiquidGlassTheme.shadowTint,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: LiquidGlassTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _doc.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiquidGlassTheme.displayTitle(size: 16.5),
                ),
                const SizedBox(height: 1),
                Text(
                  'Page ${_currentPageIndex + 1} of ${_doc.pages.length} • ${_doc.formattedSize}${_doc.isEncrypted ? ' • AES-256' : ''}',
                  style: LiquidGlassTheme.metaText(size: 11.8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _openJarvisEditor,
            child: const ArcReactorEmblem(size: 46, animate: true),
          ),
        ],
      ),
    );
  }

  /// Reference Image 2 Top Bar: [ ← Exit ] | title + Jarvis Editor • Page X of Y | Arc Reactor | [ ✓ Save ]
  Widget _buildEditorTopBar(double topInset, Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: 0,
      blurSigma: 28,
      elevation: 6,
      tiltOffset: tilt,
      tintColor: const Color(0xE0F3F8FC),
      borderColor: Colors.white.withValues(alpha: 0.88),
      padding: EdgeInsets.fromLTRB(10, topInset + 8, 10, 10),
      child: Row(
        children: [
          LiquidRippleLayer(
            borderRadius: 24,
            onTap: _exitEditor,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 1.2),
                boxShadow: const [
                  BoxShadow(color: LiquidGlassTheme.shadowTint, blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 16, color: LiquidGlassTheme.textPrimary),
                  SizedBox(width: 4),
                  Text('Exit', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _doc.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiquidGlassTheme.displayTitle(size: 13.8),
                ),
                Text(
                  'Jarvis Editor • Page ${_currentPageIndex + 1} of ${_doc.pages.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiquidGlassTheme.metaText(size: 10.6),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const ArcReactorEmblem(size: 32, animate: true, compact: true),
          const SizedBox(width: 6),
          LiquidRippleLayer(
            borderRadius: 24,
            onTap: _saveAndExitEditor,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 1.2),
                boxShadow: const [
                  BoxShadow(color: LiquidGlassTheme.shadowTint, blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_rounded, size: 16, color: LiquidGlassTheme.textPrimary),
                  SizedBox(width: 3),
                  Text('Save', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Reference Image 1 Bottom Capsule: Mobile view | Preview | Edit (only 3 items).
  Widget _buildMinimalBottomCapsule(Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: 34,
      blurSigma: 30,
      elevation: 14,
      tiltOffset: tilt,
      tintColor: const Color(0xDCF3F8FC),
      borderColor: Colors.white.withValues(alpha: 0.92),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _capsuleOption(
            icon: Icons.smartphone_rounded,
            label: 'Mobile view',
            tab: _ReaderTab.mobileView,
            onTap: () => setState(() {
              _activeTab = _ReaderTab.mobileView;
              _mobileReflow = true;
            }),
          ),
          _capsuleOption(
            icon: Icons.grid_view_rounded,
            label: 'Preview',
            tab: _ReaderTab.preview,
            onTap: () => setState(() {
              _activeTab = _ReaderTab.preview;
              _mobileReflow = false;
            }),
          ),
          _capsuleOption(
            icon: Icons.edit_outlined,
            label: 'Edit',
            tab: _ReaderTab.edit,
            accentIcon: true,
            onTap: _openJarvisEditor,
          ),
        ],
      ),
    );
  }

  Widget _capsuleOption({
    required IconData icon,
    required String label,
    required _ReaderTab tab,
    required VoidCallback onTap,
    bool accentIcon = false,
  }) {
    final active = _activeTab == tab;
    return Expanded(
      child: LiquidRippleLayer(
        borderRadius: 24,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: active ? LiquidGlassTheme.activePillFill : Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: accentIcon
                    ? LiquidGlassTheme.arcCyan
                    : (active ? LiquidGlassTheme.textPrimary : LiquidGlassTheme.textSecondary),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.2,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: LiquidGlassTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaperPage(DocumentPage page) {
    return Container(
      decoration: BoxDecoration(
        color: LiquidGlassTheme.paperSurface,
        borderRadius: BorderRadius.circular(_editorOpen ? 10 : 0),
        boxShadow: _editorOpen
            ? const [
                BoxShadow(
                  color: LiquidGlassTheme.shadowTint,
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              _mobileReflow ? 18 : 24,
              26,
              _mobileReflow ? 18 : 24,
              34,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (page.imageBytes != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(page.imageBytes!, fit: BoxFit.contain),
                    ),
                  ),
                ...page.paragraphs.map((p) => _buildParagraphBlock(p)),
                if (_doc.signatureLabel != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const DoomCrestEmblem(size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _doc.signatureLabel!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: LiquidGlassTheme.doomEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    '${page.pageNumber}',
                    style: LiquidGlassTheme.metaText(size: 10.5, color: LiquidGlassTheme.textMuted),
                  ),
                ),
              ],
            ),
          ),

          if (_doc.watermark.enabled)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Transform.rotate(
                    angle: -0.5,
                    child: Text(
                      _doc.watermark.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                        color: const Color(0xFF475569).withValues(alpha: 0.11),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Freehand Loki Draw / Pen Layer
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _activeTool != _EditorTool.lokiDraw,
              child: GestureDetector(
                onPanStart: (d) {
                  _pushUndoSnapshot();
                  setState(() {
                    page.strokes = [
                      ...page.strokes,
                      InkStroke(
                        points: [d.localPosition],
                        color: _lokiBrushColor,
                        strokeWidth: _lokiStrokeWidth,
                      ),
                    ];
                  });
                },
                onPanUpdate: (d) {
                  setState(() => page.strokes.last.points.add(d.localPosition));
                },
                child: CustomPaint(painter: _VectorInkPainter(strokes: page.strokes)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParagraphBlock(DocumentParagraph p) {
    final isSelected = _editorOpen && _selectedParagraphId == p.id;
    return GestureDetector(
      onTap: () {
        if (!_editorOpen) {
          _toggleFullScreen();
          return;
        }
        if (_activeTool == _EditorTool.highlight) {
          _pushUndoSnapshot();
          setState(() {
            p.highlightColor = p.highlightColor == null
                ? LiquidGlassTheme.spideyCrimson.withValues(alpha: 0.18)
                : null;
          });
          return;
        }
        if (_activeTool == _EditorTool.editText) {
          _editParagraphDialog(p);
          return;
        }
        setState(() => _selectedParagraphId = isSelected ? null : p.id);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: double.infinity,
                margin: EdgeInsets.only(bottom: p.isHeading ? 8 : 10),
                padding: isSelected || p.highlightColor != null
                    ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
                    : EdgeInsets.zero,
                decoration: BoxDecoration(
                  color: isSelected
                      ? LiquidGlassTheme.selectionBlue
                      : p.highlightColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  p.text,
                  textAlign: p.isHeading && p.text.length > 45
                      ? TextAlign.center
                      : TextAlign.justify,
                  style: p.isHeading
                      ? LiquidGlassTheme.paperHeading(
                          size: _mobileReflow ? p.fontSize + 1.0 : p.fontSize,
                        )
                      : LiquidGlassTheme.paperBody(
                          size: _mobileReflow ? p.fontSize + 0.8 : p.fontSize,
                        ),
                ),
              ),
              if (isSelected) ...[
                // Round blue drag handles matching Reference Image 2
                Positioned(
                  left: -5,
                  top: 12,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: const BoxDecoration(
                      color: LiquidGlassTheme.selectionHandle,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: -5,
                  bottom: 6,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: const BoxDecoration(
                      color: LiquidGlassTheme.selectionHandle,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (isSelected)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassSurface(
                borderRadius: 20,
                blurSigma: 20,
                elevation: 6,
                tintColor: const Color(0xF5F6FAFD),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tooltipBtn('Edit Text', () => _editParagraphDialog(p)),
                      _tooltipSep(),
                      _tooltipBtn('Highlight', () {
                        _pushUndoSnapshot();
                        setState(() {
                          p.highlightColor = p.highlightColor == null
                              ? LiquidGlassTheme.spideyCrimson.withValues(alpha: 0.18)
                              : null;
                        });
                      }),
                      _tooltipSep(),
                      _tooltipBtn('Comment', () {
                        setState(() => p.comment = 'Pinned note');
                        _showGlassToast('Comment added');
                      }),
                    ],
                  ),
                ),
              ),
            ),
          if (p.comment != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.comment_outlined, size: 12, color: LiquidGlassTheme.arcCyan),
                  const SizedBox(width: 4),
                  Text(p.comment!, style: const TextStyle(fontSize: 10.5, color: LiquidGlassTheme.arcCyan)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tooltipBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w600,
            color: LiquidGlassTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _tooltipSep() => Container(
        width: 1,
        height: 12,
        color: LiquidGlassTheme.pageDivider,
      );

  /// Reference Image 2 Bottom Sheet:
  /// Category Pills (Text | Markup | Convert | Pages | Security)
  /// + 2x4 Frosted White Tiles with Circular Pop-Culture Micro-Badges (including Loki!)
  /// + Slim Formatting Sub-Dock
  Widget _buildJarvisEditorSheet(double botInset, Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: 30,
      blurSigma: 32,
      elevation: 18,
      tiltOffset: tilt,
      tintColor: const Color(0xE8EAF2F8),
      borderColor: Colors.white.withValues(alpha: 0.92),
      padding: EdgeInsets.fromLTRB(12, 12, 12, botInset + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 0: Category Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _catTab('Text', _EditorCategory.text),
                _catTab('Markup', _EditorCategory.markup),
                _catTab('Convert', _EditorCategory.convert),
                _catTab('Pages', _EditorCategory.pages),
                _catTab('Security', _EditorCategory.security),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Row 1: 4 Tiles
          Row(
            children: [
              _editorTile(
                label: 'Edit Text',
                icon: Icons.edit_note_rounded,
                badge: const CircularMicroBadge(
                  size: 22,
                  backgroundColor: Color(0xFF1F4E78),
                  child: ArcReactorEmblem(size: 18, animate: false, compact: true),
                ),
                active: _activeTool == _EditorTool.editText,
                onTap: () => setState(() => _activeTool = _EditorTool.editText),
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'Add Text',
                icon: Icons.text_fields_rounded,
                active: _activeTool == _EditorTool.addText,
                onTap: _addTextBlock,
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'Highlight',
                icon: Icons.border_color_rounded,
                badge: const SpiderWebEmblem(size: 22),
                active: _activeTool == _EditorTool.highlight,
                onTap: () => setState(() => _activeTool = _EditorTool.highlight),
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'Draw / Pen',
                icon: Icons.draw_rounded,
                badge: const LokiHelmEmblem(size: 22),
                active: _activeTool == _EditorTool.lokiDraw,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.lokiEmerald,
                  child: LokiDrawCreateSheet(
                    selectedColor: _lokiBrushColor,
                    strokeWidth: _lokiStrokeWidth,
                    onApplyBrush: (color, width) => setState(() {
                      _lokiBrushColor = color;
                      _lokiStrokeWidth = width;
                      _activeTool = _EditorTool.lokiDraw;
                    }),
                    onClearPageStrokes: () {
                      _pushUndoSnapshot();
                      setState(() => _currentPage.strokes = []);
                    },
                    onCreateBlankPage: _createBlankPage,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: 4 Tiles
          Row(
            children: [
              _editorTile(
                label: 'Format Swap',
                icon: Icons.swap_horiz_rounded,
                badge: const OmnitrixEmblem(size: 22),
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.omnitrixGreen,
                  child: OmnitrixConvertSheet(document: _doc),
                ),
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'Compress',
                icon: Icons.filter_center_focus_rounded,
                badge: const MjolnirEmblem(size: 22),
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.thorStorm,
                  child: MjolnirCompressSheet(
                    document: _doc,
                    onCompressed: (newSize) {
                      setState(() => _doc.fileSizeBytes = newSize);
                      _showGlassToast('Compressed to ${_doc.formattedSize}');
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'OCR / Scan',
                icon: Icons.document_scanner_outlined,
                badge: const PokeballEmblem(size: 22),
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.pokeCrimson,
                  child: PokeballOcrSheet(
                    page: _currentPage,
                    onTextExtracted: (text) {
                      setState(() {
                        _currentPage.ocrCompleted = true;
                        _currentPage.ocrExtractedText = text;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _editorTile(
                label: 'Sign & Seal',
                icon: Icons.draw_outlined,
                badge: const DoomCrestEmblem(size: 22),
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.doomEmerald,
                  child: DoomSecuritySheet(
                    document: _doc,
                    onApplySecurity: ({
                      List<List<Offset>>? signature,
                      String? signatureLabel,
                      bool? watermarkEnabled,
                      String? password,
                    }) {
                      setState(() {
                        if (signature != null) _doc.signaturePoints = signature;
                        if (signatureLabel != null) _doc.signatureLabel = signatureLabel;
                        if (watermarkEnabled != null) {
                          _doc.watermark = WatermarkConfig(enabled: watermarkEnabled);
                        }
                        if (password != null && password.isNotEmpty) {
                          DocumentEngine.encryptPayloadAes256(_doc.title, password);
                          _doc.isEncrypted = true;
                        }
                      });
                      _showGlassToast('Security seal applied');
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 3: Slim Formatting Sub-Dock (exact reference layout)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _dockPill(
                  Text('${_currentFontSize.round()}pt',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                  onTap: () => setState(() {
                    _currentFontSize = _currentFontSize >= 18 ? 11 : _currentFontSize + 1;
                    for (final p in _currentPage.paragraphs) {
                      if (!p.isHeading) p.fontSize = _currentFontSize;
                    }
                  }),
                ),
                const SizedBox(width: 6),
                _dockPill(
                  Text(_currentFontFamily,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                  onTap: () => setState(() {
                    _currentFontFamily =
                        _currentFontFamily == 'Arial / Inter' ? 'Serif' : 'Arial / Inter';
                  }),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() {
                    _currentTextColor = _currentTextColor == const Color(0xFF14181F)
                        ? LiquidGlassTheme.lokiEmerald
                        : const Color(0xFF14181F);
                  }),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2),
                    child: RainbowColorWheel(size: 28),
                  ),
                ),
                const SizedBox(width: 6),
                _dockCircle(
                  Icons.undo_rounded,
                  enabled: _undoStack.isNotEmpty,
                  onTap: _undo,
                ),
                const SizedBox(width: 6),
                _dockCircle(
                  Icons.redo_rounded,
                  enabled: _redoStack.isNotEmpty,
                  onTap: _redo,
                ),
                const SizedBox(width: 6),
                _dockPill(
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Jarvis AI Assist',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: LiquidGlassTheme.textPrimary)),
                      SizedBox(width: 4),
                      Icon(Icons.auto_awesome, size: 13, color: LiquidGlassTheme.arcCyan),
                    ],
                  ),
                  onTap: () => showLiquidGlassSheet(
                    context: context,
                    child: JarvisAssistSheet(
                      page: _currentPage,
                      onInsertText: (text) {
                        _pushUndoSnapshot();
                        setState(() {
                          _currentPage.paragraphs.add(
                            DocumentParagraph(
                              id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
                              text: text,
                              fontSize: 11.8,
                            ),
                          );
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _catTab(String label, _EditorCategory cat) {
    final active = _activeCategory == cat;
    return GestureDetector(
      onTap: () => _onCategoryTap(cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: active ? LiquidGlassTheme.activePillFill : Colors.transparent,
          border: active
              ? Border.all(color: LiquidGlassTheme.activePillBorder, width: 1)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active
                ? LiquidGlassTheme.textPrimary
                : LiquidGlassTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _editorTile({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    return Expanded(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          LiquidRippleLayer(
            borderRadius: LiquidGlassTheme.tileRadius,
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFFE1F2FC)
                    : LiquidGlassTheme.glassTile,
                borderRadius: BorderRadius.circular(LiquidGlassTheme.tileRadius),
                border: Border.all(
                  color: active ? LiquidGlassTheme.arcCyan : Colors.white,
                  width: active ? 1.5 : 1.1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: LiquidGlassTheme.shadowTint,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: const Color(0xFF283A4E)),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.6,
                      fontWeight: FontWeight.w600,
                      color: LiquidGlassTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -5,
              right: -3,
              child: IgnorePointer(child: badge),
            ),
        ],
      ),
    );
  }

  Widget _dockPill(Widget child, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 1),
          boxShadow: const [
            BoxShadow(color: LiquidGlassTheme.shadowTint, blurRadius: 5, offset: Offset(0, 2)),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _dockCircle(IconData icon, {required bool enabled, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.88),
          border: Border.all(color: Colors.white, width: 1),
          boxShadow: const [
            BoxShadow(color: LiquidGlassTheme.shadowTint, blurRadius: 5, offset: Offset(0, 2)),
          ],
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? LiquidGlassTheme.textPrimary : LiquidGlassTheme.textMuted.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _VectorInkPainter extends CustomPainter {
  _VectorInkPainter({required this.strokes});
  final List<InkStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      if (s.points.length < 2) continue;
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = s.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (int i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx, s.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VectorInkPainter oldDelegate) => true;
}
