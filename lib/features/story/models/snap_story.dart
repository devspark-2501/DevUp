import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class SnapStory {
  final String id;
  final String authorName;
  final String authorHandle;
  final String caption;
  final Color canvasColor;
  final Color textColor;
  final Uint8List? imageBytes;
  final DateTime createdAt;

  const SnapStory({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.caption,
    required this.canvasColor,
    required this.textColor,
    this.imageBytes,
    required this.createdAt,
  });

  ImageProvider? get imageProvider =>
      imageBytes != null ? MemoryImage(imageBytes!) : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'authorHandle': authorHandle,
    'caption': caption,
    'canvasColor': canvasColor.toARGB32(),
    'textColor': textColor.toARGB32(),
    'imageBase64': imageBytes != null ? base64Encode(imageBytes!) : null,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SnapStory.fromJson(Map<String, dynamic> json) {
    Uint8List? bytes;
    final rawB64 = json['imageBase64'] as String?;
    if (rawB64 != null && rawB64.isNotEmpty) {
      try {
        bytes = base64Decode(rawB64);
      } catch (_) {
        bytes = null;
      }
    }
    return SnapStory(
      id: json['id']?.toString() ?? '',
      authorName: json['authorName']?.toString() ?? 'Developer',
      authorHandle: json['authorHandle']?.toString() ?? '',
      caption: json['caption']?.toString() ?? '',
      canvasColor: Color((json['canvasColor'] as num?)?.toInt() ?? 0xFF1A1426),
      textColor: Color((json['textColor'] as num?)?.toInt() ?? 0xFFFFFFFF),
      imageBytes: bytes,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}