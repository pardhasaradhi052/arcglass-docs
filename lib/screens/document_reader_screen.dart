import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/document_engine.dart';
import '../models/document_model.dart';
import '../physics/liquid_physics.dart';
import '../theme/liquid_glass_theme.dart';
import '../widgets/editor_sheets.dart';
import '../widgets/micro_emblems.dart';

enum _ReaderTab { mobileView, preview, edit }

enum _EditorTool {
  none,
  editText,
  addText,
  highlight,
  lokiDraw,
}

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

class _DocumentReaderScreenState extends State<DocumentReaderScreen>
    with SingleTickerProviderStateMixin {
  late final DocumentModel _doc = widget.document;
  late final PageController _pageController;

  bool _chromeVisible = true;
  bool _editorOpen = false;
  bool _mobileReflow = false;
  int _currentPageIndex = 0;

  _ReaderTab _activeTab = _ReaderTab.preview;
  _EditorTool _activeTool = _EditorTool.none;

  String? _selectedParagraphId;
  Color _lokiBrushColor = LiquidGlassTheme.lokiEmerald;
  double _lokiStrokeWidth = 3.5;

  double _currentFontSize = 12.0;
  String _currentFontFamily = 'Inter';
  Color _currentTextColor = LiquidGlassTheme.paperInk;

  // Simple undo/redo snapshot stacks for paragraph text & ink strokes
  final List<Map<String, dynamic>> _undoStack = [];
  final List<Map<String, dynamic>> _redoStack = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    if (widget.startInEditMode) {
      _editorOpen = true;
      _activeTab = _ReaderTab.edit;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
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

  void _showGlassToast(String message, {Color accent = LiquidGlassTheme.arcCyan}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        content: LiquidGlassSurface(
          borderRadius: 24,
          blurSigma: 28,
          refractionColor: accent,
          refractionOpacity: 0.16,
          tintColor: const Color(0xD60C1422),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Future<void> _editParagraphDialog(DocumentParagraph p) async {
    final ctrl = TextEditingController(text: p.text);
    final updated = await showLiquidGlassSheet<String>(
      context: context,
      refractionColor: LiquidGlassTheme.starkAmber,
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
            style: const TextStyle(fontSize: 13.5, height: 1.45),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              style: FilledButton.styleFrom(
                backgroundColor: LiquidGlassTheme.starkAmber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Apply Text Update', style: TextStyle(fontWeight: FontWeight.w600)),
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
          text: 'New annotation block — tap to customize content.',
          fontSize: _currentFontSize,
          fontFamily: _currentFontFamily,
          color: _currentTextColor,
        ),
      );
    });
    _showGlassToast('Added new text block', accent: LiquidGlassTheme.steelCyan);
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
              fontSize: 17,
            ),
          ],
          strokes: [],
          redactions: [],
        ),
      );
      _currentPageIndex = _doc.pages.length - 1;
      _activeTool = _EditorTool.lokiDraw;
    });
    _pageController.animateToPage(
      _currentPageIndex,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
    _showGlassToast('Loki Canvas created', accent: LiquidGlassTheme.lokiEmerald);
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
              // Subtle ambient zero-gravity depth backdrop
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.5 + tilt.dx * 0.2, -0.7 + tilt.dy * 0.2),
                      radius: 1.35,
                      colors: [
                        _editorOpen
                            ? LiquidGlassTheme.lokiEmerald.withValues(alpha: 0.14)
                            : LiquidGlassTheme.arcCyan.withValues(alpha: 0.12),
                        LiquidGlassTheme.obsidianVoid,
                      ],
                    ),
                  ),
                ),
              ),

              // 100% Full-Screen Document Canvas
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _toggleFullScreen,
                  child: PageView.builder(
                    controller: _pageController,
                    physics: _activeTool == _EditorTool.lokiDraw
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    itemCount: _doc.pages.length,
                    onPageChanged: (i) => setState(() {
                      _currentPageIndex = i;
                      _selectedParagraphId = null;
                    }),
                    itemBuilder: (context, index) {
                      return _buildDocumentPage(_doc.pages[index], tilt);
                    },
                  ),
                ),
              ),

              // Top Floating Liquid-Glass Pill
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                left: 14,
                right: 14,
                child: LiquidSpringPosition(
                  visible: _chromeVisible,
                  hiddenOffset: const Offset(0, -110),
                  child: _buildTopPill(tilt),
                ),
              ),

              // State 1 Bottom Slim 1-Line Capsule (ONLY 3 options)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 14,
                left: 14,
                right: 14,
                child: LiquidSpringPosition(
                  visible: _chromeVisible && !_editorOpen,
                  hiddenOffset: const Offset(0, 120),
                  child: _buildMinimalBottomCapsule(tilt),
                ),
              ),

              // State 2 Expanded "Jarvis" Editor Dashboard Tray (2x4 Grid + Sub-Dock)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 8,
                left: 10,
                right: 10,
                child: LiquidSpringPosition(
                  visible: _editorOpen,
                  hiddenOffset: const Offset(0, 320),
                  scaleWhenHidden: 0.92,
                  child: _buildJarvisEditorTray(tilt),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopPill(Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: LiquidGlassTheme.pillRadius,
      blurSigma: 35,
      tiltOffset: tilt,
      refractionColor: _editorOpen ? LiquidGlassTheme.lokiEmerald : LiquidGlassTheme.arcCyan,
      refractionOpacity: 0.14,
      tintColor: const Color(0x9E0F1826),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: Row(
        children: [
          // Extreme rounded translucent circle with "←" back arrow
          LiquidRippleLayer(
            borderRadius: 99,
            onTap: () {
              if (_editorOpen) {
                setState(() {
                  _editorOpen = false;
                  _activeTool = _EditorTool.none;
                  _activeTab = _ReaderTab.preview;
                });
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 19,
                color: LiquidGlassTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Center Filename or Dynamic Jarvis Editor Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _editorOpen
                      ? 'Jarvis Editor • Page ${_currentPageIndex + 1} of ${_doc.pages.length}'
                      : _doc.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.8,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _editorOpen
                      ? (_activeTool == _EditorTool.lokiDraw
                          ? 'Loki Draw Active • Drag to sketch'
                          : '${_doc.format.label} • ${_doc.formattedSize}${_doc.isEncrypted ? ' • AES-256' : ''}')
                      : 'Page ${_currentPageIndex + 1}/${_doc.pages.length} • ${_doc.formattedSize}${_doc.isEncrypted ? ' • Locked' : ''}',
                  style: LiquidGlassTheme.monoMeta(size: 10.2),
                ),
              ],
            ),
          ),

          if (_editorOpen) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _saveAndExitEditor,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.50),
                  ),
                ),
                child: const Text(
                  '✓ Save',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: LiquidGlassTheme.arcCyan,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ] else
            const SizedBox(width: 8),

          // Glowing light-blue Iron Man Arc Reactor symbol
          GestureDetector(
            onTap: () {
              if (_editorOpen) {
                _saveAndExitEditor();
              } else {
                _openJarvisEditor();
              }
            },
            child: const ArcReactorEmblem(size: 36, animate: true),
          ),
        ],
      ),
    );
  }

  /// Super slim, low-profile, highly transparent 1-line capsule with ONLY 3 options.
  Widget _buildMinimalBottomCapsule(Offset tilt) {
    return Center(
      child: LiquidGlassSurface(
        borderRadius: LiquidGlassTheme.pillRadius,
        blurSigma: 35,
        tiltOffset: tilt,
        tintColor: const Color(0x6B0E1726),
        refractionColor: LiquidGlassTheme.arcCyan,
        refractionOpacity: 0.10,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _capsuleTab('Mobile View', _ReaderTab.mobileView, () {
                setState(() {
                  _activeTab = _ReaderTab.mobileView;
                  _mobileReflow = true;
                });
              }),
              _capsuleTab('Preview', _ReaderTab.preview, () {
                setState(() {
                  _activeTab = _ReaderTab.preview;
                  _mobileReflow = false;
                });
              }),
              _capsuleTab('Edit', _ReaderTab.edit, _openJarvisEditor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _capsuleTab(String label, _ReaderTab tab, VoidCallback onTap) {
    final active = _activeTab == tab;
    return LiquidRippleLayer(
      borderRadius: 28,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: active ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
          border: active
              ? Border.all(color: Colors.white.withValues(alpha: 0.24), width: 0.8)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.2,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active
                ? LiquidGlassTheme.textPrimary
                : LiquidGlassTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentPage(DocumentPage page, Offset tilt) {
    final topPad = _chromeVisible ? MediaQuery.of(context).padding.top + 74 : MediaQuery.of(context).padding.top + 14;
    final botPad = _editorOpen ? 286.0 : (_chromeVisible ? 88.0 : 20.0);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.fromLTRB(
        _mobileReflow ? 10 : 14,
        topPad,
        _mobileReflow ? 10 : 14,
        botPad,
      ),
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..rotateX(tilt.dy * 0.018)
          ..rotateY(-tilt.dx * 0.018),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: LiquidGlassTheme.paperSurface,
            borderRadius: BorderRadius.circular(_mobileReflow ? 24 : 20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 34,
                offset: Offset(-tilt.dx * 10, 14 + tilt.dy * 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_mobileReflow ? 24 : 20),
            child: Stack(
              children: [
                // Main document flow
                Positioned.fill(
                  child: SingleChildScrollView(
                    physics: _activeTool == _EditorTool.lokiDraw
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      _mobileReflow ? 18 : 24,
                      22,
                      _mobileReflow ? 18 : 24,
                      48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (page.imageBytes != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                page.imageBytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ...page.paragraphs.map((p) => _buildParagraphBlock(p)),
                        if (_doc.signatureLabel != null) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: LiquidGlassTheme.doomEmerald.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const DoomCrestEmblem(size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  _doc.signatureLabel!,
                                  style: const TextStyle(
                                    color: Color(0xFF14523D),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Diagonal confidential watermark overlay
                if (_doc.watermark.enabled)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Transform.rotate(
                          angle: -0.52,
                          child: Text(
                            _doc.watermark.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.2,
                              color: const Color(0xFF334155).withValues(alpha: 0.11),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Freehand Loki Draw / Annotation Vector Layer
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
                        setState(() {
                          page.strokes.last.points.add(d.localPosition);
                        });
                      },
                      child: CustomPaint(
                        painter: _VectorInkPainter(strokes: page.strokes),
                      ),
                    ),
                  ),
                ),

                // Page Number Footer Pill
                Positioned(
                  bottom: 10,
                  right: 14,
                  child: IgnorePointer(
                    child: Text(
                      '${page.pageNumber} / ${_doc.pages.length}',
                      style: LiquidGlassTheme.monoMeta(
                        size: 10.5,
                        color: LiquidGlassTheme.paperSubtle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
                ? LiquidGlassTheme.spideyCrimson.withValues(alpha: 0.22)
                : null;
          });
          return;
        }
        if (_activeTool == _EditorTool.editText) {
          _editParagraphDialog(p);
          return;
        }
        setState(() {
          _selectedParagraphId = isSelected ? null : p.id;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1726),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _tooltipAction('Edit Text', () => _editParagraphDialog(p)),
                  _tooltipDivider(),
                  _tooltipAction('Highlight', () {
                    _pushUndoSnapshot();
                    setState(() {
                      p.highlightColor = p.highlightColor == null
                          ? LiquidGlassTheme.spideyCrimson.withValues(alpha: 0.22)
                          : null;
                    });
                  }),
                  _tooltipDivider(),
                  _tooltipAction('Comment', () {
                    setState(() => p.comment = 'Reviewed in Jarvis Editor');
                    _showGlassToast('Comment pinned to paragraph');
                  }),
                ],
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            margin: EdgeInsets.only(bottom: p.isHeading ? 10 : 12),
            padding: isSelected || p.highlightColor != null
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 6)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: p.highlightColor,
              borderRadius: BorderRadius.circular(8),
              border: isSelected
                  ? Border.all(
                      color: LiquidGlassTheme.arcCyan,
                      width: 1.4,
                    )
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.text,
                  style: TextStyle(
                    color: p.color,
                    fontSize: _mobileReflow ? p.fontSize + 1.0 : p.fontSize,
                    fontWeight: p.isHeading ? FontWeight.w700 : FontWeight.w400,
                    height: p.isHeading ? 1.25 : 1.56,
                    letterSpacing: p.isHeading ? -0.3 : 0.0,
                  ),
                ),
                if (p.comment != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.comment_outlined, size: 12, color: Color(0xFF0E7490)),
                        const SizedBox(width: 4),
                        Text(
                          p.comment!,
                          style: const TextStyle(fontSize: 10.5, color: Color(0xFF0E7490)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tooltipAction(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: LiquidGlassTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _tooltipDivider() => Container(
        width: 1,
        height: 12,
        color: Colors.white.withValues(alpha: 0.18),
      );

  /// State 2: Compact 2x4 Grid of Themed Liquid-Glass Tiles + Formatting Sub-Dock.
  Widget _buildJarvisEditorTray(Offset tilt) {
    return LiquidGlassSurface(
      borderRadius: 34,
      blurSigma: 35,
      tiltOffset: tilt,
      tintColor: const Color(0xCC0D1523),
      refractionColor: _activeTool == _EditorTool.lokiDraw
          ? LiquidGlassTheme.lokiEmerald
          : LiquidGlassTheme.arcCyan,
      refractionOpacity: 0.14,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1
          Row(
            children: [
              _featureTile(
                label: 'Edit Text',
                tint: LiquidGlassTheme.starkAmber,
                emblem: const ArcReactorEmblem(
                  size: 16,
                  animate: false,
                  compact: true,
                  tint: LiquidGlassTheme.starkAmber,
                ),
                icon: Icons.edit_note_rounded,
                active: _activeTool == _EditorTool.editText,
                onTap: () => setState(() => _activeTool = _EditorTool.editText),
              ),
              const SizedBox(width: 8),
              _featureTile(
                label: 'Add Text',
                tint: LiquidGlassTheme.steelCyan,
                emblem: const Text(
                  'T+',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: LiquidGlassTheme.steelCyan,
                  ),
                ),
                icon: Icons.text_fields_rounded,
                active: _activeTool == _EditorTool.addText,
                onTap: _addTextBlock,
              ),
              const SizedBox(width: 8),
              _featureTile(
                label: 'Highlight',
                tint: LiquidGlassTheme.spideyCrimson,
                emblem: const SpiderWebEmblem(size: 15),
                icon: Icons.border_color_rounded,
                active: _activeTool == _EditorTool.highlight,
                onTap: () => setState(() => _activeTool = _EditorTool.highlight),
              ),
              const SizedBox(width: 8),
              _featureTile(
                label: 'Draw / Create',
                tint: LiquidGlassTheme.lokiEmerald,
                emblem: const LokiHelmEmblem(size: 16),
                icon: Icons.gesture_rounded,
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
          // Row 2
          Row(
            children: [
              _featureTile(
                label: 'Transform',
                tint: LiquidGlassTheme.omnitrixGreen,
                emblem: const OmnitrixEmblem(size: 15),
                icon: Icons.swap_horiz_rounded,
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.omnitrixGreen,
                  child: OmnitrixConvertSheet(document: _doc),
                ),
              ),
              const SizedBox(width: 8),
              _featureTile(
                label: 'Compress',
                tint: LiquidGlassTheme.thorStorm,
                emblem: const MjolnirEmblem(size: 15),
                icon: Icons.compress_rounded,
                active: false,
                onTap: () => showLiquidGlassSheet(
                  context: context,
                  refractionColor: LiquidGlassTheme.thorStorm,
                  child: MjolnirCompressSheet(
                    document: _doc,
                    onCompressed: (newSize) {
                      setState(() => _doc.fileSizeBytes = newSize);
                      _showGlassToast(
                        'Compressed to ${_doc.formattedSize}',
                        accent: LiquidGlassTheme.thorStorm,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _featureTile(
                label: 'OCR / Scan',
                tint: LiquidGlassTheme.pokeCrimson,
                emblem: const PokeballEmblem(size: 15),
                icon: Icons.document_scanner_rounded,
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
              _featureTile(
                label: 'Sign & Seal',
                tint: LiquidGlassTheme.doomEmerald,
                emblem: const DoomCrestEmblem(size: 15),
                icon: Icons.verified_user_outlined,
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
                      _showGlassToast(
                        'Security seal applied',
                        accent: LiquidGlassTheme.doomEmerald,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Formatting Sub-Dock
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() {
                    _currentFontSize = _currentFontSize >= 18 ? 11 : _currentFontSize + 1;
                    for (final p in _currentPage.paragraphs) {
                      if (!p.isHeading) p.fontSize = _currentFontSize;
                    }
                  }),
                  child: Text(
                    '${_currentFontSize.round()}pt',
                    style: LiquidGlassTheme.monoMeta(
                      color: LiquidGlassTheme.textPrimary,
                      size: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() {
                    _currentFontFamily =
                        _currentFontFamily == 'Inter' ? 'Mono' : 'Inter';
                  }),
                  child: Text(
                    _currentFontFamily,
                    style: const TextStyle(fontSize: 11, color: LiquidGlassTheme.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() {
                    _currentTextColor = _currentTextColor == LiquidGlassTheme.paperInk
                        ? LiquidGlassTheme.lokiEmerald
                        : LiquidGlassTheme.paperInk;
                  }),
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: _currentTextColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white70, width: 1.2),
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _undoStack.isEmpty ? null : _undo,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      Icons.undo_rounded,
                      size: 17,
                      color: _undoStack.isEmpty
                          ? Colors.white24
                          : LiquidGlassTheme.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _redoStack.isEmpty ? null : _redo,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      Icons.redo_rounded,
                      size: 17,
                      color: _redoStack.isEmpty
                          ? Colors.white24
                          : LiquidGlassTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => showLiquidGlassSheet(
                    context: context,
                    refractionColor: LiquidGlassTheme.arcCyan,
                    child: JarvisAssistSheet(
                      page: _currentPage,
                      onInsertText: (text) {
                        _pushUndoSnapshot();
                        setState(() {
                          _currentPage.paragraphs.add(
                            DocumentParagraph(
                              id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
                              text: text,
                              fontSize: 12.2,
                            ),
                          );
                        });
                      },
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: LiquidGlassTheme.arcCyan.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Text(
                      'Jarvis AI ✦',
                      style: TextStyle(
                        fontSize: 10.2,
                        fontWeight: FontWeight.w600,
                        color: LiquidGlassTheme.arcCyan,
                      ),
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

  Widget _featureTile({
    required String label,
    required Color tint,
    required Widget emblem,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: LiquidRippleLayer(
        borderRadius: LiquidGlassTheme.tileRadius,
        rippleColor: tint,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 66,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LiquidGlassTheme.tileRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint.withValues(alpha: active ? 0.30 : 0.14),
                Colors.white.withValues(alpha: active ? 0.08 : 0.03),
              ],
            ),
            border: Border.all(
              color: active
                  ? tint.withValues(alpha: 0.85)
                  : tint.withValues(alpha: 0.28),
              width: active ? 1.4 : 0.9,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: 0, right: 0, child: emblem),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 19, color: Colors.white.withValues(alpha: 0.92)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                      color: LiquidGlassTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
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
