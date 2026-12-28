import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../models/snap_story.dart';

class CreateSnapScreen extends StatefulWidget {
  final String authorName;
  final String? authorHandle;
  final String? token;

  const CreateSnapScreen({
    super.key,
    required this.authorName,
    this.authorHandle,
    this.token,
  });

  @override
  State<CreateSnapScreen> createState() => _CreateSnapScreenState();
}

class _CreateSnapScreenState extends State<CreateSnapScreen> {
  final _captionController = TextEditingController();

  static const List<Color> _paletteColors = [
    Color(0xFFFFFFFF),
    Color(0xFF0E0B14),
    Color(0xFF7C3AED),
    Color(0xFFDC2626),
    Color(0xFF2563EB),
    Color(0xFFDB2777),
    Color(0xFFFACC15),
    Color(0xFF4ADE80),
  ];

  static const List<Color> _canvasPresets = [
    Color(0xFF1A1426),
    Color(0xFF2A121A),
    Color(0xFF111D33),
    Color(0xFF281224),
    Color(0xFF13221A),
  ];

  Color _textColor = const Color(0xFFFFFFFF);
  Color _canvasColor = const Color(0xFF1A1426);
  bool _editingTextColor = true;
  Uint8List? _pastedImageBytes;
  Offset _textOffset = Offset.zero;
  bool _isPosting = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;

      final file = res.files.first;
      Uint8List? bytes = file.bytes;
      if (bytes == null && file.path != null && file.path!.isNotEmpty) {
        bytes = await File(file.path!).readAsBytes();
      }

      if (!mounted || bytes == null) return;
      setState(() => _pastedImageBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pick image from gallery.')),
      );
    }
  }

  Future<void> _postSnap() async {
    if (_isPosting) return;

    final caption = _captionController.text.trim();
    if (caption.isEmpty && _pastedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add text or paste an image first.')),
      );
      return;
    }

    final cleanHandle = (widget.authorHandle ?? '').replaceAll('@', '').trim();
    final snap = SnapStory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: widget.authorName.trim().isNotEmpty
          ? widget.authorName.trim()
          : 'Developer',
      authorHandle: cleanHandle,
      caption: caption,
      canvasColor: _canvasColor,
      textColor: _textColor,
      imageBytes: _pastedImageBytes,
      createdAt: DateTime.now(),
    );

    final token = widget.token;
    if (token != null && token.isNotEmpty) {
      setState(() => _isPosting = true);
      try {
        await http
            .post(
          Uri.parse('${ApiConstants.baseUrl}/users/me/snaps'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(snap.toJson()),
        )
            .timeout(const Duration(seconds: 10));
      } catch (_) {
        // Still return snap locally if offline.
      } finally {
        if (mounted) setState(() => _isPosting = false);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop(snap);
  }

  @override
  Widget build(BuildContext context) {
    final activeColors = _editingTextColor ? _paletteColors : _canvasPresets;
    final currentColor = _editingTextColor ? _textColor : _canvasColor;

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0B14),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Create Snap',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Paste Image',
            icon: const Icon(Icons.photo_library_rounded),
            onPressed: _pickImageFromGallery,
          ),
          if (_pastedImageBytes != null)
            IconButton(
              tooltip: 'Remove Image',
              icon: const Icon(Icons.hide_image_outlined),
              onPressed: () => setState(() => _pastedImageBytes = null),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: _isPosting ? null : _postSnap,
              child: const Text(
                'Share',
                style: TextStyle(
                  color: Color(0xFFD8C7FF),
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: double.infinity,
                  color: _canvasColor,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_pastedImageBytes != null)
                        Image.memory(
                          _pastedImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      Transform.translate(
                        offset: _textOffset,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _textOffset += details.delta;
                            });
                          },
                          child: Center(
                            child: Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: TextField(
                                  controller: _captionController,
                                  textAlign: TextAlign.center,
                                  maxLines: null,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    color: _textColor,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "What's up? Tap to type...",
                                    hintStyle: TextStyle(
                                      color: _textColor.withValues(alpha: 0.55),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('Text Color'),
                        selected: _editingTextColor,
                        selectedColor: AppTheme.primaryPurple,
                        backgroundColor: const Color(0xFF18141F),
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        onSelected: (_) =>
                            setState(() => _editingTextColor = true),
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text('Backdrop'),
                        selected: !_editingTextColor,
                        selectedColor: AppTheme.primaryPurple,
                        backgroundColor: const Color(0xFF18141F),
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        onSelected: (_) =>
                            setState(() => _editingTextColor = false),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _pickImageFromGallery,
                        icon: const Icon(
                          Icons.add_photo_alternate_rounded,
                          size: 16,
                        ),
                        label: const Text('Gallery'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD8C7FF),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: activeColors.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final color = activeColors[index];
                        final selected =
                            color.toARGB32() == currentColor.toARGB32();
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (_editingTextColor) {
                                _textColor = color;
                              } else {
                                _canvasColor = color;
                              }
                            });
                          },
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.25),
                                width: selected ? 2.5 : 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}