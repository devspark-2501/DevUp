import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_options_sheet.dart';
import '../../chat/screens/chat_screen.dart';
import '../../story/models/snap_story.dart';
import '../../story/screens/create_snap_screen.dart';
import '../../story/screens/snap_viewer_screen.dart';
import 'chats_history_tab.dart';
import 'explore_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  final String userName;
  final String? username;
  final String? token;
  final int initialIndex;

  const HomeDashboardScreen({
    super.key,
    required this.userName,
    this.username,
    this.token,
    this.initialIndex = 0,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  late int _currentIndex;
  int _unreadMessagesTotal = 0;
  int _unreadNotificationsCount = 0;
  final Set<String> _savedContactIds = {};
  final Map<String, ChatMetalTheme> _chatThemes = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _handleSavedChanged(String userId, bool saved) {
    setState(() {
      if (saved) {
        _savedContactIds.add(userId);
      } else {
        _savedContactIds.remove(userId);
      }
    });
  }

  void _handleThemeChanged(String userId, ChatMetalTheme theme) {
    setState(() {
      _chatThemes[userId] = theme;
    });
  }

  void _handleNotificationsCountChanged(int count) {
    if (mounted && _unreadNotificationsCount != count) {
      setState(() => _unreadNotificationsCount = count);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _DevUpHomeFeedTab(
        userName: widget.userName,
        username: widget.username,
        token: widget.token,
        savedContactIds: _savedContactIds,
        chatThemes: _chatThemes,
        unreadNotificationsCount: _unreadNotificationsCount,
        onNotificationsCountChanged: _handleNotificationsCountChanged,
        onSavedChanged: _handleSavedChanged,
        onThemeChanged: _handleThemeChanged,
        onOpenChats: () => setState(() => _currentIndex = 1),
        onOpenExplore: () => setState(() => _currentIndex = 2),
        onOpenSaved: () => setState(() => _currentIndex = 3),
        onOpenProfile: () => setState(() => _currentIndex = 4),
      ),
      ChatsHistoryTab(
        token: widget.token,
        onGoExplore: () => setState(() => _currentIndex = 2),
        savedContactIds: _savedContactIds,
        chatThemes: _chatThemes,
        onSavedChanged: _handleSavedChanged,
        onThemeChanged: _handleThemeChanged,
        onUnreadTotalChanged: (total) {
          if (mounted && _unreadMessagesTotal != total) {
            setState(() => _unreadMessagesTotal = total);
          }
        },
      ),
      ExploreScreen(
        token: widget.token,
        currentUserName: widget.userName,
        currentUsername: widget.username,
        currentTabIndex: _currentIndex,
        onSelectTab: (idx) => setState(() => _currentIndex = idx),
      ),
      _SavedContactsTab(
        token: widget.token,
        savedContactIds: _savedContactIds,
        chatThemes: _chatThemes,
        onSavedChanged: _handleSavedChanged,
        onThemeChanged: _handleThemeChanged,
      ),
      ProfileScreen(
        userName: widget.userName,
        username: widget.username,
        token: widget.token,
        isSelf: true,
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF6F3FC),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: DevUpFloatingNavBar(
        currentIndex: _currentIndex,
        userName: widget.userName,
        unreadChatsCount: _unreadMessagesTotal,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _DevUpHomeFeedTab extends StatefulWidget {
  final String userName;
  final String? username;
  final String? token;
  final Set<String> savedContactIds;
  final Map<String, ChatMetalTheme> chatThemes;
  final int unreadNotificationsCount;
  final ValueChanged<int> onNotificationsCountChanged;
  final void Function(String userId, bool saved) onSavedChanged;
  final void Function(String userId, ChatMetalTheme theme) onThemeChanged;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenProfile;

  const _DevUpHomeFeedTab({
    required this.userName,
    this.username,
    this.token,
    required this.savedContactIds,
    required this.chatThemes,
    required this.unreadNotificationsCount,
    required this.onNotificationsCountChanged,
    required this.onSavedChanged,
    required this.onThemeChanged,
    required this.onOpenChats,
    required this.onOpenExplore,
    required this.onOpenSaved,
    required this.onOpenProfile,
  });

  @override
  State<_DevUpHomeFeedTab> createState() => _DevUpHomeFeedTabState();
}

class _DevUpHomeFeedTabState extends State<_DevUpHomeFeedTab> {
  final List _chatContacts = [];
  final List _suggestedUsers = [];
  final List _notifications = [];
  final List<SnapStory> _snaps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRealData();
  }

  Future<void> _openCreateSnap() async {
    final created = await Navigator.of(context).push<SnapStory>(
      MaterialPageRoute(
        builder: (_) => CreateSnapScreen(
          authorName: widget.userName,
          authorHandle: widget.username,
          token: widget.token,
        ),
      ),
    );

    if (created != null && mounted) {
      setState(() {
        _snaps.insert(0, created);
      });
    }
  }

  Future<void> _loadRealData() async {
    final token = widget.token;
    try {
      final usersFuture = http
          .get(Uri.parse('${ApiConstants.baseUrl}/users'))
          .timeout(const Duration(seconds: 6));

      final chatsFuture = (token != null && token.isNotEmpty)
          ? http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/chats'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6))
          : Future<http.Response?>.value(null);

      final snapsFuture = (token != null && token.isNotEmpty)
          ? http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/users/me/snaps'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6))
          : Future<http.Response?>.value(null);

      final notifsFuture = (token != null && token.isNotEmpty)
          ? http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/notifications'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6))
          : Future<http.Response?>.value(null);

      final results = await Future.wait([
        usersFuture,
        chatsFuture,
        snapsFuture,
        notifsFuture,
      ]);
      final usersRes = results[0];
      final chatsRes = results[1];
      final snapsRes = results[2];
      final notifsRes = results[3];

      if (usersRes != null &&
          usersRes.statusCode >= 200 &&
          usersRes.statusCode < 300 &&
          mounted) {
        final decodedUsers = jsonDecode(usersRes.body);
        final list = decodedUsers is Map && decodedUsers['users'] is Iterable
            ? decodedUsers['users']
            : const [];
        final selfHandle =
        (widget.username ?? '').replaceAll('@', '').trim().toLowerCase();
        final filtered = [];
        for (final u in list) {
          if (u is! Map) continue;
          final handle = (u['username']?.toString() ?? '')
              .replaceAll('@', '')
              .trim()
              .toLowerCase();
          if (selfHandle.isEmpty || handle != selfHandle) {
            filtered.add(Map.from(u));
          }
        }
        _suggestedUsers
          ..clear()
          ..addAll(filtered);
      }

      if (chatsRes != null &&
          chatsRes.statusCode >= 200 &&
          chatsRes.statusCode < 300 &&
          mounted) {
        final decodedChats = jsonDecode(chatsRes.body);
        final items =
        decodedChats is Map && decodedChats['conversations'] is Iterable
            ? decodedChats['conversations']
            : const [];
        final parsedChats = [];
        for (final c in items) {
          if (c is Map) parsedChats.add(Map.from(c));
        }
        _chatContacts
          ..clear()
          ..addAll(parsedChats);
      }

      if (snapsRes != null &&
          snapsRes.statusCode >= 200 &&
          snapsRes.statusCode < 300 &&
          mounted) {
        final decodedSnaps = jsonDecode(snapsRes.body);
        final rawSnaps =
        decodedSnaps is Map && decodedSnaps['snaps'] is Iterable
            ? decodedSnaps['snaps']
            : const [];
        final parsedSnaps = <SnapStory>[];
        for (final item in rawSnaps) {
          if (item is Map) {
            parsedSnaps.add(SnapStory.fromJson(Map<String, dynamic>.from(item)));
          }
        }
        _snaps
          ..clear()
          ..addAll(parsedSnaps);
      }

      if (notifsRes != null &&
          notifsRes.statusCode >= 200 &&
          notifsRes.statusCode < 300 &&
          mounted) {
        final decodedNotifs = jsonDecode(notifsRes.body);
        final rawNotifs = decodedNotifs is Map &&
            decodedNotifs['notifications'] is Iterable
            ? decodedNotifs['notifications']
            : const [];
        int unread = 0;
        final parsedNotifs = [];
        for (final n in rawNotifs) {
          if (n is Map) {
            final copy = Map.from(n);
            if (copy['read'] != true) unread += 1;
            parsedNotifs.add(copy);
          }
        }
        _notifications
          ..clear()
          ..addAll(parsedNotifs);
        widget.onNotificationsCountChanged(unread);
      }
    } on TimeoutException {
      debugPrint('Dashboard load timed out');
    } catch (e) {
      debugPrint('Dashboard load error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showNotificationsPopup() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Notifications',
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (widget.unreadNotificationsCount > 0) ...[
                          const SizedBox(width: 8),
                          _RedCountBadge(count: widget.unreadNotificationsCount),
                        ],
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context)
                            .push(
                          MaterialPageRoute(
                            builder: (_) =>
                                NotificationsScreen(token: widget.token),
                          ),
                        )
                            .then((_) => _loadRealData());
                      },
                      child: const Text(
                        'Open All',
                        style: TextStyle(
                          color: AppTheme.primaryPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_notifications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No new notifications.',
                        style: TextStyle(color: Color(0xFF6E6E73)),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _notifications.length,
                      separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _notifications[index];
                        final title =
                        (item['title']?.toString() ?? 'Notification')
                            .trim();
                        final body = (item['message']?.toString() ??
                            item['body']?.toString() ??
                            '')
                            .trim();
                        final isUnread = item['read'] != true;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: isUnread
                                ? AppTheme.primaryPurple
                                : const Color(0xFFF3F0FA),
                            child: Icon(
                              Icons.notifications_rounded,
                              color: isUnread
                                  ? Colors.white
                                  : AppTheme.primaryPurple,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            title,
                            style: TextStyle(
                              color: AppTheme.textDark,
                              fontWeight:
                              isUnread ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                          subtitle: body.isNotEmpty
                              ? Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF6E6E73),
                              fontSize: 12,
                            ),
                          )
                              : null,
                          trailing: isUnread
                              ? Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFFDC2626),
                              shape: BoxShape.circle,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.userName.trim().isNotEmpty
        ? widget.userName.trim()[0].toUpperCase()
        : 'D';

    return RefreshIndicator(
      color: AppTheme.primaryPurple,
      backgroundColor: Colors.white,
      onRefresh: _loadRealData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryPurple,
                ),
                child: const Icon(
                  Icons.terminal_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'DevUp',
                  style: TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Create Snap',
                onPressed: _openCreateSnap,
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppTheme.textDark,
                  size: 24,
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: _showNotificationsPopup,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppTheme.textDark,
                      size: 24,
                    ),
                  ),
                  if (widget.unreadNotificationsCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: _RedCountBadge(
                        count: widget.unreadNotificationsCount,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: widget.onOpenProfile,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryPurple,
                    border: Border.all(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _HomeSnapsStrip(
            snaps: _snaps,
            onAddTap: _openCreateSnap,
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'People You Talked To',
                style: TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              GestureDetector(
                onTap: widget.onOpenChats,
                child: const Text(
                  'All chats',
                  style: TextStyle(
                    color: AppTheme.primaryPurple,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.primaryPurple),
              ),
            )
          else if (_chatContacts.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                ),
              ),
              child: const Text(
                'No chats yet. Message a developer to see them here.',
                style: TextStyle(
                  color: Color(0xFF6E6E73),
                  fontSize: 13,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _chatContacts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final conv = _chatContacts[index];
                final target = conv['targetUser'] is Map
                    ? conv['targetUser'] as Map
                    : const {};
                final targetId = (target['_id']?.toString() ?? '').trim();
                final name =
                (target['name']?.toString() ?? '').trim().isNotEmpty
                    ? target['name'].toString().trim()
                    : 'Developer';
                final handle = (target['username']?.toString() ?? '').trim();
                final lastMsg = (conv['lastMessage']?.toString() ?? '').trim();

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      if (widget.token == null || targetId.isEmpty) return;
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            token: widget.token!,
                            targetUserId: targetId,
                            targetUserName: name,
                            targetUsername: handle,
                            initialSaved:
                            widget.savedContactIds.contains(targetId),
                            initialTheme: widget.chatThemes[targetId] ??
                                ChatMetalTheme.purple,
                            onSavedChanged: widget.onSavedChanged,
                            onThemeChanged: widget.onThemeChanged,
                          ),
                        ),
                      );
                      _loadRealData();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textDark,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lastMsg.isNotEmpty
                                      ? lastMsg
                                      : (handle.isNotEmpty ? '@$handle' : ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF6E6E73),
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
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Suggested Developers',
                style: TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              GestureDetector(
                onTap: widget.onOpenExplore,
                child: const Text(
                  'Search @user',
                  style: TextStyle(
                    color: AppTheme.primaryPurple,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!_isLoading && _suggestedUsers.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                ),
              ),
              child: const Text(
                'No other developers found yet.',
                style: TextStyle(
                  color: Color(0xFF6E6E73),
                  fontSize: 13,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestedUsers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final user = _suggestedUsers[index];
                final userId = (user['_id']?.toString() ?? '').trim();
                final name =
                (user['name']?.toString() ?? '').trim().isNotEmpty
                    ? user['name'].toString().trim()
                    : 'Developer';
                final handle = (user['username']?.toString() ?? '').trim();
                final bio = (user['bio']?.toString() ?? '').trim();
                final avatar = (user['avatarUrl']?.toString() ?? '').trim();

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(
                            userName: name,
                            username: handle,
                            avatarUrl: avatar.isNotEmpty ? avatar : null,
                            bio: bio.isNotEmpty ? bio : null,
                            targetUserId: userId.isNotEmpty ? userId : null,
                            token: widget.token,
                            isSelf: false,
                            navUserName: widget.userName,
                            navTabIndex: 0,
                          ),
                        ),
                      );
                      _loadRealData();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: const Color(0xFFF3F0FA),
                            backgroundImage:
                            avatar.isNotEmpty ? NetworkImage(avatar) : null,
                            child: avatar.isEmpty
                                ? Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textDark,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (handle.isNotEmpty)
                                  Text(
                                    '@$handle',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF6E6E73),
                                      fontSize: 12,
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
        ],
      ),
    );
  }
}

class _RedCountBadge extends StatelessWidget {
  final int count;

  const _RedCountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: const BoxDecoration(
        color: Color(0xFFDC2626),
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _HomeSnapsStrip extends StatelessWidget {
  final List<SnapStory> snaps;
  final VoidCallback onAddTap;

  const _HomeSnapsStrip({
    required this.snaps,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: snaps.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          if (index == 0) {
            return GestureDetector(
              onTap: onAddTap,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: AppTheme.primaryPurple,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: AppTheme.primaryPurple,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Your Snap',
                    style: TextStyle(
                      color: AppTheme.textDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }

          final snap = snaps[index - 1];
          final initial = snap.authorName.trim().isNotEmpty
              ? snap.authorName.trim()[0].toUpperCase()
              : 'D';

          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SnapViewerScreen(snap: snap),
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryPurple,
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    backgroundColor: snap.canvasColor,
                    backgroundImage: snap.imageProvider,
                    child: snap.imageBytes == null
                        ? Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    )
                        : null,
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 64,
                  child: Text(
                    snap.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF4B5563),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SavedContactsTab extends StatefulWidget {
  final String? token;
  final Set<String> savedContactIds;
  final Map<String, ChatMetalTheme> chatThemes;
  final void Function(String userId, bool saved) onSavedChanged;
  final void Function(String userId, ChatMetalTheme theme) onThemeChanged;

  const _SavedContactsTab({
    required this.token,
    required this.savedContactIds,
    required this.chatThemes,
    required this.onSavedChanged,
    required this.onThemeChanged,
  });

  @override
  State<_SavedContactsTab> createState() => _SavedContactsTabState();
}

class _SavedContactsTabState extends State<_SavedContactsTab> {
  final List _allUsers = [];

  @override
  void initState() {
    super.initState();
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
    } catch (e) {
      debugPrint('Saved contacts load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedUsers = _allUsers.where((u) {
      final id = (u['_id']?.toString() ?? '').trim();
      return widget.savedContactIds.contains(id);
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saved Contacts',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Important chats you saved from inside a conversation.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF6E6E73),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: savedUsers.isEmpty
                ? const Center(
              child: Text(
                'No saved contacts yet. Tap a chat header and enable Save as Important Contact.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF6E6E73),
                  fontSize: 13.5,
                ),
              ),
            )
                : ListView.separated(
              itemCount: savedUsers.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final u = savedUsers[index];
                final id = (u['_id']?.toString() ?? '').trim();
                final name =
                (u['name']?.toString() ?? '').trim().isNotEmpty
                    ? u['name'].toString().trim()
                    : 'Developer';
                final handle = (u['username']?.toString() ?? '').trim();

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      if (widget.token == null || id.isEmpty) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            token: widget.token!,
                            targetUserId: id,
                            targetUserName: name,
                            targetUsername: handle,
                            initialSaved: true,
                            initialTheme: widget.chatThemes[id] ??
                                ChatMetalTheme.purple,
                            onSavedChanged: widget.onSavedChanged,
                            onThemeChanged: widget.onThemeChanged,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.primaryPurple
                              .withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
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
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (handle.isNotEmpty)
                                  Text(
                                    '@$handle',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.primaryPurple,
                                      fontSize: 12,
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