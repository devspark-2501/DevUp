import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_options_sheet.dart';
import '../../chat/screens/chat_screen.dart';

class ChatsHistoryTab extends StatefulWidget {
  final String? token;
  final VoidCallback onGoExplore;
  final Set<String> savedContactIds;
  final Map<String, ChatMetalTheme> chatThemes;
  final void Function(String userId, bool saved)? onSavedChanged;
  final void Function(String userId, ChatMetalTheme theme)? onThemeChanged;
  final ValueChanged<int>? onUnreadTotalChanged;

  const ChatsHistoryTab({
    super.key,
    required this.token,
    required this.onGoExplore,
    this.savedContactIds = const {},
    this.chatThemes = const {},
    this.onSavedChanged,
    this.onThemeChanged,
    this.onUnreadTotalChanged,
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
      final res = await http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/chats'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        final rawList = data is Map && data['conversations'] is Iterable
            ? data['conversations']
            : const [];
        int unreadSum = 0;
        final parsed = [];
        for (final c in rawList) {
          if (c is Map) {
            final copy = Map.from(c);
            unreadSum += (copy['unreadCount'] as num?)?.toInt() ?? 0;
            parsed.add(copy);
          }
        }
        widget.onUnreadTotalChanged?.call(unreadSum);
        setState(() {
          _chats
            ..clear()
            ..addAll(parsed);
        });
      }
    } catch (e) {
      debugPrint('Load chats error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF6F3FC),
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
                  color: AppTheme.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _loadChats();
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppTheme.textDark,
                ),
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
                  const Text(
                    'No saved conversations yet.',
                    style: TextStyle(
                      color: Color(0xFF6E6E73),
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
                final conv = _chats[index];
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
                final unreadCount =
                    (conv['unreadCount'] as num?)?.toInt() ?? 0;
                final isUnread = unreadCount > 0;

                return Material(
                  color: isUnread
                      ? const Color(0xFFEDE9FE)
                      : Colors.white,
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
                            initialSaved: widget.savedContactIds
                                .contains(targetId),
                            initialTheme: widget.chatThemes[targetId] ??
                                ChatMetalTheme.purple,
                            onSavedChanged: widget.onSavedChanged,
                            onThemeChanged: widget.onThemeChanged,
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
                          color: isUnread
                              ? AppTheme.primaryPurple
                              : AppTheme.primaryPurple
                              .withValues(alpha: 0.14),
                          width: isUnread ? 1.3 : 1,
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
                                    color: AppTheme.textDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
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
                                    color: isUnread
                                        ? AppTheme.primaryPurple
                                        : const Color(0xFF6E6E73),
                                    fontSize: 12.5,
                                    fontWeight: isUnread
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isUnread)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            )
                          else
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