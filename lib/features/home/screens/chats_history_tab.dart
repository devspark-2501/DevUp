import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_screen.dart';

class ChatsHistoryTab extends StatefulWidget {
  final String? token;
  final VoidCallback onGoExplore;

  const ChatsHistoryTab({
    super.key,
    required this.token,
    required this.onGoExplore,
  });

  @override
  State<ChatsHistoryTab> createState() => _ChatsHistoryTabState();
}

class _ChatsHistoryTabState extends State<ChatsHistoryTab> {
  final List _chats = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/chats'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        final rawList = data is Map && data['conversations'] is List
            ? data['conversations'] as List
            : const [];
        setState(() {
          _chats
            ..clear()
            ..addAll(rawList);
          _loading = false;
        });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chats',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _loadChats();
                },
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _loading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryPurple,
              ),
            )
                : _chats.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'No saved conversations yet.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: widget.onGoExplore,
                    child: const Text('Find a developer in Explore'),
                  ),
                ],
              ),
            )
                : ListView.separated(
              itemCount: _chats.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final conv = _chats[index] is Map
                    ? _chats[index] as Map
                    : const {};
                final target = conv['targetUser'] is Map
                    ? conv['targetUser'] as Map
                    : const {};
                final name =
                (target['name']?.toString() ?? '').trim().isNotEmpty
                    ? target['name'].toString().trim()
                    : 'Developer';
                final handle =
                (target['username']?.toString() ?? '').trim();
                final targetId =
                (target['_id']?.toString() ?? '').trim();
                final lastMsg =
                (conv['lastMessage']?.toString() ?? '').trim();

                return Material(
                  color: const Color(0xFF18141F),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      if (widget.token == null || targetId.isEmpty) {
                        return;
                      }
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            token: widget.token!,
                            targetUserId: targetId,
                            targetUserName: name,
                            targetUsername: handle,
                          ),
                        ),
                      );
                      _loadChats();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color:
                          Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppTheme.primaryPurple,
                            child: Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lastMsg.isNotEmpty
                                      ? lastMsg
                                      : (handle.isNotEmpty
                                      ? '@$handle'
                                      : 'Tap to chat'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.65),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF8E8E93),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}