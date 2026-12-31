import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_options_sheet.dart';
import '../../chat/screens/chat_screen.dart';

class LocalChatStore {
  static final Map<String, List>> _byToken = {};

  static void recordConversation({
    required String? token,
    required String targetUserId,
    required String targetUserName,
    required String targetUsername,
    String? lastMessage,
    int unreadCount = 0,
  }) {
    final key = (token == null || token.isEmpty) ? 'default' : token;
    final list = _byToken.putIfAbsent(key, () => []);
    final idx = list.indexWhere(
          (c) => (c['targetUser']?['_id']?.toString() ?? '') == targetUserId,
    );

    final entry = <String, dynamic>{
      'targetUser': {
        '_id': targetUserId,
        'name': targetUserName,
        'username': targetUsername,
      },
      'lastMessage': lastMessage ??
          (idx != -1 ? (list[idx]['lastMessage'] ?? '') : ''),
      'unreadCount': unreadCount,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (idx != -1) {
      list[idx] = entry;
    } else {
      list.insert(0, entry);
    }
  }

  static List> getConversations(String? token) {
    final key = (token == null || token.isEmpty) ? 'default' : token;
    return List>.from(_byToken[key] ?? const []);
  }
}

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
    final localList = LocalChatStore.getConversations(token);

    if (token == null || token.isEmpty) {
      int unreadSum = 0;
      for (final c in localList) {
        unreadSum += (c['unreadCount'] as num?)?.toInt() ?? 0;
      }
      widget.onUnreadTotalChanged?.call(unreadSum);
      if (mounted) {
        setState(() {
          _chats
            ..clear()
            ..addAll(localList);
          _loading = false;
        });
      }
      return;
    }

    try {
      final res = await http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/chats'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));

      final mergedByUserId = <String, Map>{};
      for (final localConv in localList) {
        final target = localConv['targetUser'] is Map
            ? localConv['targetUser'] as Map
            : const {};
        final id = (target['_id']?.toString() ?? '').trim();
        if (id.isNotEmpty) {
          mergedByUserId[id] = Map.from(localConv);
        }
      }

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body);
        final rawList = data is Map && data['conversations'] is Iterable
            ? data['conversations']
            : const [];
        for (final c in rawList) {
          if (c is! Map) continue;
          final copy = Map.from(c);
          final target =
          copy['targetUser'] is Map ? copy['targetUser'] as Map : const {};
          final id = (target['_id']?.toString() ?? '').trim();
          if (id.isNotEmpty) {
            final existing = mergedByUserId[id];
            final apiLast = (copy['lastMessage']?.toString() ?? '').trim();
            final localLast =
            (existing?['lastMessage']?.toString() ?? '').trim();
            if (apiLast.isEmpty && localLast.isNotEmpty) {
              copy['lastMessage'] = localLast;
            }
            mergedByUserId[id] = copy;
          } else {
            mergedByUserId['conv_${mergedByUserId.length}'] = copy;
          }
        }
      }

      final combined = mergedByUserId.values.toList();
      int unreadSum = 0;
      for (final c in combined) {
        unreadSum += (c['unreadCount'] as num?)?.toInt() ?? 0;
      }
      widget.onUnreadTotalChanged?.call(unreadSum);

      if (mounted) {
        setState(() {
          _chats
            ..clear()
            ..addAll(combined);
        });
      }
    } catch (e) {
      debugPrint('Load chats error: $e');
      if (mounted) {
        setState(() {
          _chats
            ..clear()
            ..addAll(localList);
        });
      }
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
                      LocalChatStore.recordConversation(
                        token: widget.token,
                        targetUserId: targetId,
                        targetUserName: name,
                        targetUsername: handle,
                        unreadCount: 0,
                      );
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