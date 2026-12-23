import 'dart:typed_data';
import 'package:flutter/material.dart';

enum DocumentFormat {
  pdf('PDF', 'pdf', Color(0xFFE0485A)),
  docx('DOCX', 'docx', Color(0xFF4285F4)),
  pptx('PPTX', 'pptx', Color(0xFFF59E0B)),
  txt('TXT', 'txt', Color(0xFF94A3B8)),
  md('MD', 'md', Color(0xFF56D4FF)),
  png('PNG', 'png', Color(0xFF1CA86B)),
  jpeg('JPG', 'jpg', Color(0xFF00D68F));

  const DocumentFormat(this.label, this.extension, this.badgeColor);
  final String label;
  final String extension;
  final Color badgeColor;

  static DocumentFormat fromExtension(String ext) {
    final clean = ext.toLowerCase().replaceAll('.', '');
    switch (clean) {
      case 'pdf':
        return DocumentFormat.pdf;
      case 'doc':
      case 'docx':
        return DocumentFormat.docx;
      case 'ppt':
      case 'pptx':
        return DocumentFormat.pptx;
      case 'md':
      case 'markdown':
        return DocumentFormat.md;
      case 'png':
        return DocumentFormat.png;
      case 'jpg':
      case 'jpeg':
        return DocumentFormat.jpeg;
      default:
        return DocumentFormat.txt;
    }
  }
}

class DocumentParagraph {
  DocumentParagraph({
    required this.id,
    required this.text,
    this.isHeading = false,
    this.fontSize = 13.0,
    this.fontFamily = 'Inter',
    this.color = const Color(0xFF141B26),
    this.highlightColor,
    this.comment,
  });

  final String id;
  String text;
  bool isHeading;
  double fontSize;
  String fontFamily;
  Color color;
  Color? highlightColor;
  String? comment;

  DocumentParagraph copyWith({
    String? text,
    bool? isHeading,
    double? fontSize,
    String? fontFamily,
    Color? color,
    Color? highlightColor,
    bool clearHighlight = false,
    String? comment,
  }) {
    return DocumentParagraph(
      id: id,
      text: text ?? this.text,
      isHeading: isHeading ?? this.isHeading,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      color: color ?? this.color,
      highlightColor: clearHighlight ? null : (highlightColor ?? this.highlightColor),
      comment: comment ?? this.comment,
    );
  }
}

class InkStroke {
  InkStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });

  final List<Offset> points;
  final Color color;
  final double strokeWidth;
}

class RedactionBox {
  RedactionBox({required this.rect});
  final Rect rect;
}

class DocumentPage {
  DocumentPage({
    required this.pageNumber,
    required this.paragraphs,
    this.imageBytes,
    this.strokes = const [],
    this.redactions = const [],
    this.ocrCompleted = false,
    this.ocrExtractedText,
  });

  final int pageNumber;
  List<DocumentParagraph> paragraphs;
  Uint8List? imageBytes;
  List<InkStroke> strokes;
  List<RedactionBox> redactions;
  bool ocrCompleted;
  String? ocrExtractedText;
}

class WatermarkConfig {
  const WatermarkConfig({
    this.enabled = false,
    this.text = 'CONFIDENTIAL • ARCGLASS',
    this.opacity = 0.14,
  });

  final bool enabled;
  final String text;
  final double opacity;
}

class DocumentModel {
  DocumentModel({
    required this.id,
    required this.title,
    required this.format,
    required this.fileSizeBytes,
    required this.lastModified,
    required this.pages,
    this.sourceBytes,
    this.isEncrypted = false,
    this.encryptionPasswordHint,
    this.signaturePoints = const [],
    this.signatureLabel,
    this.watermark = const WatermarkConfig(),
  });

  final String id;
  String title;
  DocumentFormat format;
  int fileSizeBytes;
  DateTime lastModified;
  List<DocumentPage> pages;
  Uint8List? sourceBytes;
  bool isEncrypted;
  String? encryptionPasswordHint;
  List<List<Offset>> signaturePoints;
  String? signatureLabel;
  WatermarkConfig watermark;

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class ConversionResult {
  ConversionResult({
    required this.targetFormat,
    required this.outputFilename,
    required this.bytes,
    required this.summary,
  });

  final DocumentFormat targetFormat;
  final String outputFilename;
  final Uint8List bytes;
  final String summary;
}

class CompressionReport {
  CompressionReport({
    required this.originalBytes,
    required this.compressedBytes,
    required this.dpi,
    required this.quality,
    required this.fontsSubsetted,
  });

  final int originalBytes;
  final int compressedBytes;
  final int dpi;
  final int quality;
  final bool fontsSubsetted;

  double get savingsPercent => originalBytes == 0
      ? 0
      : ((1.0 - (compressedBytes / originalBytes)) * 100).clamp(0, 99);
}
