import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_screen.dart';
import 'chats_history_tab.dart';
import 'explore_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _DevUpHomeFeedTab(
        userName: widget.userName,
        username: widget.username,
        token: widget.token,
        onOpenChats: () => setState(() => _currentIndex = 1),
        onOpenExplore: () => setState(() => _currentIndex = 2),
        onOpenSaved: () => setState(() => _currentIndex = 3),
        onOpenProfile: () => setState(() => _currentIndex = 4),
      ),
      ChatsHistoryTab(
        token: widget.token,
        onGoExplore: () => setState(() => _currentIndex = 2),
      ),
      ExploreScreen(
        token: widget.token,
        currentUserName: widget.userName,
        currentUsername: widget.username,
        currentTabIndex: _currentIndex,
        onSelectTab: (idx) => setState(() => _currentIndex = idx),
      ),
      const _CleanTabPlaceholder(
        title: 'Saved',
        subtitle: 'Your bookmarked builds and developer profiles.',
        icon: Icons.bookmarks_rounded,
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
      backgroundColor: const Color(0xFF0E0B14),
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
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _DevUpHomeFeedTab extends StatefulWidget {
  final String userName;
  final String? username;
  final String? token;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenProfile;

  const _DevUpHomeFeedTab({
    required this.userName,
    this.username,
    this.token,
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRealData();
  }

  Future<void> _loadRealData() async {
    final token = widget.token;
    try {
      final usersRes = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/users'),
      );
      if (usersRes.statusCode >= 200 && usersRes.statusCode < 300 && mounted) {
        final decodedUsers = jsonDecode(usersRes.body);
        final list = decodedUsers is Map && decodedUsers['users'] is List
            ? decodedUsers['users'] as List
            : const [];
        final selfHandle =
        (widget.username ?? '').replaceAll('@', '').trim().toLowerCase();
        final filtered = list.where((u) {
          if (u is! Map) return false;
          final handle = (u['username']?.toString() ?? '')
              .replaceAll('@', '')
              .trim()
              .toLowerCase();
          return selfHandle.isEmpty || handle != selfHandle;
        }).toList();
        _suggestedUsers
          ..clear()
          ..addAll(filtered);
      }

      if (token != null && token.isNotEmpty) {
        final chatsRes = await http.get(
          Uri.parse('${ApiConstants.baseUrl}/chats'),
          headers: {'Authorization': 'Bearer $token'},
        );
        if (chatsRes.statusCode >= 200 && chatsRes.statusCode < 300 && mounted) {
          final decodedChats = jsonDecode(chatsRes.body);
          final convs =
          decodedChats is Map && decodedChats['conversations'] is List
              ? decodedChats['conversations'] as List
              : const [];
          _chatContacts
            ..clear()
            ..addAll(convs);
        }
      }
    } catch (_) {
      // Keep lists empty on network error without using placeholder users.
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.userName.trim().isNotEmpty
        ? widget.userName.trim()[0].toUpperCase()
        : 'D';

    return RefreshIndicator(
      color: AppTheme.primaryPurple,
      backgroundColor: const Color(0xFF18141F),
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
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onOpenChats,
                icon: const Icon(
                  Icons.forum_outlined,
                  color: Colors.white,
                  size: 23,
                ),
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
                      color: Colors.white.withValues(alpha: 0.25),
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'People You Talked To',
                style: TextStyle(
                  color: Colors.white,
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
                    color: Color(0xFFD8C7FF),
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
                color: const Color(0xFF18141F),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Text(
                'No chats yet. Message a developer to see them here.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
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
                final conv =
                _chatContacts[index] is Map ? _chatContacts[index] as Map : const {};
                final target =
                conv['targetUser'] is Map ? conv['targetUser'] as Map : const {};
                final targetId = (target['_id']?.toString() ?? '').trim();
                final name =
                (target['name']?.toString() ?? '').trim().isNotEmpty
                    ? target['name'].toString().trim()
                    : 'Developer';
                final handle = (target['username']?.toString() ?? '').trim();
                final lastMsg = (conv['lastMessage']?.toString() ?? '').trim();

                return Material(
                  color: const Color(0xFF18141F),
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
                          color: Colors.white.withValues(alpha: 0.08),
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
                                    color: Colors.white,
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
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.65),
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
                  color: Colors.white,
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
                    color: Color(0xFFD8C7FF),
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
                color: const Color(0xFF18141F),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Text(
                'No other developers found yet.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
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
                final user = _suggestedUsers[index] is Map
                    ? _suggestedUsers[index] as Map
                    : const {};
                final userId = (user['_id']?.toString() ?? '').trim();
                final name =
                (user['name']?.toString() ?? '').trim().isNotEmpty
                    ? user['name'].toString().trim()
                    : 'Developer';
                final handle = (user['username']?.toString() ?? '').trim();
                final bio = (user['bio']?.toString() ?? '').trim();
                final avatar = (user['avatarUrl']?.toString() ?? '').trim();

                return Material(
                  color: const Color(0xFF18141F),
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
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: const Color(0xFF282233),
                            backgroundImage:
                            avatar.isNotEmpty ? NetworkImage(avatar) : null,
                            child: avatar.isEmpty
                                ? Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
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
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (handle.isNotEmpty)
                                  Text(
                                    '@$handle',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.62),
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

class _CleanTabPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _CleanTabPlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1929),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 38,
                  color: const Color(0xFFD8C7FF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DevUpFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final String userName;
  final ValueChanged<int> onTap;

  const DevUpFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.userName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = userName.trim().isNotEmpty
        ? userName.trim()[0].toUpperCase()
        : 'D';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1A26).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BarTabItem(
                    icon: currentIndex == 0
                        ? Icons.space_dashboard_rounded
                        : Icons.space_dashboard_outlined,
                    label: 'Home',
                    selected: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _BarTabItem(
                    icon: currentIndex == 1
                        ? Icons.forum_rounded
                        : Icons.forum_outlined,
                    label: 'Chats',
                    selected: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  _BarTabItem(
                    icon: currentIndex == 2
                        ? Icons.search_rounded
                        : Icons.search_outlined,
                    label: 'Explore',
                    selected: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  _BarTabItem(
                    icon: currentIndex == 3
                        ? Icons.bookmarks_rounded
                        : Icons.bookmarks_outlined,
                    label: 'Saved',
                    selected: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                  GestureDetector(
                    onTap: () => onTap(4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: currentIndex == 4
                              ? const Color(0xFFD8C7FF)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: AppTheme.primaryPurple,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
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
    );
  }
}

class _BarTabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BarTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryPurple.withValues(alpha: 0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? const Color(0xFFD8C7FF) : const Color(0xFFA1A1AA),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}