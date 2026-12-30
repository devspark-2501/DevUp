import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../models/snap_story.dart';

class SnapViewerScreen extends StatefulWidget {
  final SnapStory snap;
  final String? token;
  final String? authorId;
  final bool isOwner;

  const SnapViewerScreen({
    super.key,
    required this.snap,
    this.token,
    this.authorId,
    this.isOwner = false,
  });

  @override
  State<SnapViewerScreen> createState() => _SnapViewerScreenState();
}

class _SnapViewerScreenState extends State<SnapViewerScreen> {
  var _viewers = >[];
  bool _loadingViewers = false;

  @override
  void initState() {
    super.initState();
    if (widget.isOwner) {
      _loadViewers();
    } else {
      _recordView();
    }
  }

  Future<void> _recordView() async {
    final token = widget.token;
    final ownerId = widget.authorId;
    if (token == null || ownerId == null || ownerId.isEmpty) return;
    try {
      await http
          .post(
        Uri.parse(
          '${ApiConstants.baseUrl}/users/snaps/$ownerId/${widget.snap.id}/view',
        ),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));
    } catch (_) {}
  }

  Future<void> _loadViewers() async {
    final token = widget.token;
    if (token == null || token.isEmpty) return;
    setState(() => _loadingViewers = true);
    try {
      final res = await http
          .get(
        Uri.parse(
          '${ApiConstants.baseUrl}/users/me/snaps/${widget.snap.id}/viewers',
        ),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final decoded = jsonDecode(res.body);
        final raw = decoded is Map && decoded['viewers'] is Iterable
            ? decoded['viewers']
            : const [];
        final parsed = >[];
    for (final v in raw) {
    if (v is Map) {
    parsed.add(Map<String, dynamic>.from(v));
    }
    }
    setState(() {
    _viewers = parsed;
    });
    }
    } catch (_) {
    // Ignore viewer load error.
    } finally {
    if (mounted) setState(() => _loadingViewers = false);
    }
  }

  void _showViewersSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.visibility_rounded,
                    color: AppTheme.primaryPurple,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Viewers (${_viewers.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loadingViewers)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                )
              else if (_viewers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No views yet.',
                    style: TextStyle(color: Color(0xFF6E6E73)),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _viewers.length,
                    separatorBuilder: (context, index) =>
                    const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final v = _viewers[index];
                      final name =
                      (v['name']?.toString() ?? 'Developer').trim();
                      final username =
                      (v['username']?.toString() ?? '').trim();
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryPurple,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'D',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        subtitle: username.isNotEmpty
                            ? Text(
                          '@$username',
                          style: const TextStyle(
                            color: AppTheme.primaryPurple,
                            fontSize: 12,
                          ),
                        )
                            : null,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.snap.authorName.trim().isNotEmpty
        ? widget.snap.authorName.trim()[0].toUpperCase()
        : 'D';

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: widget.snap.canvasColor),
            if (widget.snap.imageBytes != null)
              Image.memory(
                widget.snap.imageBytes!,
                fit: BoxFit.cover,
              ),
            if (widget.snap.caption.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      widget.snap.caption,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: widget.snap.textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primaryPurple,
                      backgroundImage: widget.snap.imageProvider,
                      child: widget.snap.imageBytes == null
                          ? Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.snap.authorName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          if (widget.snap.authorHandle.isNotEmpty)
                            Text(
                              '@${widget.snap.authorHandle}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.isOwner)
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _showViewersSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.visibility_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _loadingViewers
                                ? 'Loading...'
                                : '${_viewers.length} viewed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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