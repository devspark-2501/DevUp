import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_options_sheet.dart';
import '../../chat/screens/chat_screen.dart';

class LocalChatStore {
  static final Map<String, List> _byToken = {};

  static void recordConversation({
    required String? token,
    required String targetUserId,
    required String targetUserName,
    required String targetUsername,
    String? lastMessage,
    int unreadCount = 0,
    bool isGroup = false,
    List<String> memberIds = const [],
  }) {
    final key = (token == null || token.isEmpty) ? 'default' : token;
    final list = _byToken.putIfAbsent(key, () => []);
    final idx = list.indexWhere(
          (c) => (c['targetUser']?['_id']?.toString() ?? '') == targetUserId,
    );

    final entry = <String, dynamic>{
      'isGroup': isGroup,
      'memberIds': memberIds,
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

  static List getConversations(String? token) {
    final key = (token == null || token.isEmpty) ? 'default' : token;
    return List.from(_byToken[key] ?? const []);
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
  final List _allUsers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiConstants.baseUrl}/users'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final decoded = jsonDecode(res.body);
        final list = decoded is Map && decoded['users'] is Iterable
            ? decoded['users']
            : const [];
        final parsed = [];
        for (final u in list) {
          if (u is Map) parsed.add(Map.from(u));
        }
        setState(() {
          _allUsers
            ..clear()
            ..addAll(parsed);
        });
      }
    } catch (_) {}
  }

  Future<void> _loadChats() async {
    final token = widget.token;
    final localList = LocalChatStore.getConversations(token);

    if (localList.isNotEmpty && mounted) {
      setState(() {
        _chats
          ..clear()
          ..addAll(localList);
        _loading = false;
      });
    }

    if (token == null || token.isEmpty) {
      int unreadSum = 0;
      for (final c in localList) {
        unreadSum += (c['unreadCount'] as num?)?.toInt() ?? 0;
      }
      widget.onUnreadTotalChanged?.call(unreadSum);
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

  List _getSavedCandidates() {
    final byId = <String, Map>{};
    for (final u in _allUsers) {
      final id = (u['_id']?.toString() ?? '').trim();
      if (id.isNotEmpty && widget.savedContactIds.contains(id)) {
        byId[id] = u;
      }
    }
    for (final c in _chats) {
      final target = c['targetUser'] is Map ? c['targetUser'] as Map : const {};
      final id = (target['_id']?.toString() ?? '').trim();
      if (id.isNotEmpty &&
          widget.savedContactIds.contains(id) &&
          !byId.containsKey(id)) {
        byId[id] = {
          '_id': id,
          'name': target['name'] ?? 'Developer',
          'username': target['username'] ?? '',
        };
      }
    }
    return byId.values.toList();
  }

  void _openCreateGroupSheet() {
    final candidates = _getSavedCandidates();
    final selectedIds = <String>{};
    final nameController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  MediaQuery.of(sheetContext).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create group',
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: AppTheme.textDark),
                      decoration: InputDecoration(
                        hintText: 'Group name (optional)',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                        filled: true,
                        fillColor: const Color(0xFFF6F3FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppTheme.primaryPurple
                                .withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Saved contacts',
                      style: TextStyle(
                        color: Color(0xFF6E6E73),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (candidates.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No saved contacts yet. Open a chat header and turn on Save as Important Contact first.',
                          style: TextStyle(
                            color: Color(0xFF6E6E73),
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: candidates.length,
                          itemBuilder: (context, idx) {
                            final person = candidates[idx];
                            final id = (person['_id']?.toString() ?? '').trim();
                            final personName =
                            (person['name']?.toString() ?? '').trim().isNotEmpty
                                ? person['name'].toString().trim()
                                : 'Developer';
                            final handle =
                            (person['username']?.toString() ?? '').trim();
                            final checked = selectedIds.contains(id);

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppTheme.primaryPurple,
                              value: checked,
                              onChanged: (val) {
                                setModalState(() {
                                  if (val == true) {
                                    selectedIds.add(id);
                                  } else {
                                    selectedIds.remove(id);
                                  }
                                });
                              },
                              title: Text(
                                personName,
                                style: const TextStyle(
                                  color: AppTheme.textDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: handle.isNotEmpty
                                  ? Text(
                                '@$handle',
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
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        onPressed: selectedIds.isEmpty
                            ? null
                            : () async {
                          final chosen = candidates
                              .where((p) => selectedIds
                              .contains((p['_id']?.toString() ?? '').trim()))
                              .toList();
                          final customTitle = nameController.text.trim();
                          final groupTitle = customTitle.isNotEmpty
                              ? customTitle
                              : chosen
                              .map((p) =>
                              (p['name']?.toString() ?? 'Dev')
                                  .trim())
                              .join(', ');
                          final groupId =
                              'group_${DateTime.now().millisecondsSinceEpoch}';
                          final groupHandle =
                              '${chosen.length} saved members';

                          LocalChatStore.recordConversation(
                            token: widget.token,
                            targetUserId: groupId,
                            targetUserName: groupTitle,
                            targetUsername: groupHandle,
                            lastMessage: 'Group created',
                            unreadCount: 0,
                            isGroup: true,
                            memberIds: selectedIds.toList(),
                          );

                          Navigator.of(sheetContext).pop();
                          _loadChats();

                          if (widget.token != null &&
                              widget.token!.isNotEmpty) {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  token: widget.token!,
                                  targetUserId: groupId,
                                  targetUserName: groupTitle,
                                  targetUsername: groupHandle,
                                ),
                              ),
                            );
                            _loadChats();
                          }
                        },
                        child: Text(
                          selectedIds.isEmpty
                              ? 'Select saved contacts'
                              : 'Create group (${selectedIds.length})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Create group',
                    onPressed: _openCreateGroupSheet,
                    icon: const Icon(
                      Icons.add_rounded,
                      color: AppTheme.textDark,
                      size: 26,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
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
                final isGroup = conv['isGroup'] == true;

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
                        isGroup: isGroup,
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
                            child: Icon(
                              isGroup
                                  ? Icons.groups_rounded
                                  : Icons.person_rounded,
                              color: Colors.white,
                              size: 20,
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