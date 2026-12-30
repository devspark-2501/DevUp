import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _transformController = TransformationController();
  final _focusNode = FocusNode();

  static const List<Color> _swatches = [
    Color(0xFFFFFFFF),
    Color(0xFF18181B),
    Color(0xFF7C3AED),
    Color(0xFFEC4899),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
  ];

  Color _textColor = Colors.white;
  Color _canvasColor = const Color(0xFF1D162B);
  bool _pickTextColor = true;
  bool _fillWholeFrame = false; // false = fill/cover, true = whole/contain
  double _zoom = 1.0;
  Uint8List? _imageBytes;
  Offset _textOffset = Offset.zero;
  bool _isPosting = false;

  @override
  void dispose() {
    _captionController.dispose();
    _transformController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(1.0, 4.0);
    setState(() {
      _zoom = clamped;
      _transformController.value = Matrix4.identity()..scale(clamped);
    });
  }

  Future<void> _pickImage() async {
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

      setState(() {
        _imageBytes = bytes;
        _setZoom(1.0);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open gallery.')),
      );
    }
  }

  Future<void> _shareSnap() async {
    if (_isPosting) return;
    final caption = _captionController.text.trim();
    if (caption.isEmpty && _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a note or add a photo first.')),
      );
      return;
    }

    final handle = (widget.authorHandle ?? '').replaceAll('@', '').trim();
    final snap = SnapStory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: widget.authorName.trim().isNotEmpty
          ? widget.authorName.trim()
          : 'Developer',
      authorHandle: handle,
      caption: caption,
      canvasColor: _canvasColor,
      textColor: _textColor,
      imageBytes: _imageBytes,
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
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        // Keep local snap if request times out or fails.
      } finally {
        if (mounted) setState(() => _isPosting = false);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop(snap);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.equal ||
        key == LogicalKeyboardKey.add ||
        key == LogicalKeyboardKey.numpadAdd) {
      _setZoom(_zoom + 0.25);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.minus ||
        key == LogicalKeyboardKey.numpadSubtract) {
      _setZoom(_zoom - 0.25);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = _swatches;
    final activeColor = _pickTextColor ? _textColor : _canvasColor;

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0910),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed story canvas
            Container(color: _canvasColor),
            if (_imageBytes != null)
              InteractiveViewer(
                transformationController: _transformController,
                minScale: 1.0,
                maxScale: 4.0,
                onInteractionEnd: (details) {
                  final scale =
                  _transformController.value.getMaxScaleOnAxis();
                  setState(() => _zoom = scale.clamp(1.0, 4.0));
                },
                child: SizedBox.expand(
                  child: Image.memory(
                    _imageBytes!,
                    fit: _fillWholeFrame ? BoxFit.contain : BoxFit.cover,
                  ),
                ),
              ),
            // Story caption overlay (drag to reposition)
            Transform.translate(
              offset: _textOffset,
              child: GestureDetector(
                onPanUpdate: (d) => setState(() => _textOffset += d.delta),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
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
                          hintText: 'Say what you are up to...',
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
            // Top bar
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    _GlassCircleButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (_imageBytes != null) ...[
                      _GlassPillButton(
                        label: _fillWholeFrame ? 'Whole' : 'Fill',
                        icon: _fillWholeFrame
                            ? Icons.fit_screen_rounded
                            : Icons.crop_free_rounded,
                        onTap: () => setState(
                              () => _fillWholeFrame = !_fillWholeFrame,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _GlassCircleButton(
                        icon: Icons.remove_rounded,
                        onTap: () => _setZoom(_zoom - 0.25),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${(_zoom * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _GlassCircleButton(
                        icon: Icons.add_rounded,
                        onTap: () => _setZoom(_zoom + 0.25),
                      ),
                      const SizedBox(width: 8),
                    ],
                    _GlassCircleButton(
                      icon: Icons.photo_library_rounded,
                      onTap: _pickImage,
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _isPosting ? null : _shareSnap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Share',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom color & mode bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _GlassPillButton(
                            label: 'Text',
                            icon: Icons.format_color_text_rounded,
                            active: _pickTextColor,
                            onTap: () => setState(() => _pickTextColor = true),
                          ),
                          const SizedBox(width: 8),
                          _GlassPillButton(
                            label: 'Bg',
                            icon: Icons.format_color_fill_rounded,
                            active: !_pickTextColor,
                            onTap: () => setState(() => _pickTextColor = false),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: colors.length,
                          separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final c = colors[index];
                            final selected =
                                c.toARGB32() == activeColor.toARGB32();
                            return GestureDetector(
                              onTap: () => setState(() {
                                if (_pickTextColor) {
                                  _textColor = c;
                                } else {
                                  _canvasColor = c;
                                }
                              }),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c,
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFD8C7FF)
                                        : Colors.white38,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, color: Colors.white, size: 19),
        ),
      ),
    );
  }
}

class _GlassPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  const _GlassPillButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? AppTheme.primaryPurple.withValues(alpha: 0.75)
          : Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 15),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}