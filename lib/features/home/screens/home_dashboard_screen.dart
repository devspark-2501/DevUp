import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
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
      const _CleanTabPlaceholder(
        title: 'Messages',
        subtitle: 'Search by @username and start chatting directly.',
        icon: Icons.forum_rounded,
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
  final Set<int> _followedCards = {};

  static const List<_DevStoryItem> _activeDevs = [
    _DevStoryItem(name: 'Aarav', handle: 'aarav_dev', online: true),
    _DevStoryItem(name: 'Maya', handle: 'maya_ui', online: true),
    _DevStoryItem(name: 'Rohan', handle: 'rohan_rs', online: true),
    _DevStoryItem(name: 'Nisha', handle: 'nisha_ml', online: true),
    _DevStoryItem(name: 'Kabir', handle: 'kabir_ops', online: false),
    _DevStoryItem(name: 'Zoya', handle: 'zoya_fl', online: true),
  ];

  static const List<_LiveSessionCardData> _liveSessions = [
    _LiveSessionCardData(
      creatorName: 'Marina',
      followersText: '119 FOLLOWERS',
      title: 'WINDS OF\nDESTINY',
      durationText: '2m',
      viewersText: '86.54k',
      extraCountText: '+15',
      surfaceColor: Color(0xFF1A1622),
    ),
    _LiveSessionCardData(
      creatorName: 'Marina',
      followersText: '119 FOLLOWERS',
      title: 'WINDS OF\nDESTINY',
      durationText: '2m',
      viewersText: '86.54k',
      extraCountText: '+12',
      surfaceColor: Color(0xFF1E1829),
    ),
  ];

  static const List<_PopularShowcaseData> _popularItems = [
    _PopularShowcaseData(badgeText: '18th oct', title: 'UI Kit'),
    _PopularShowcaseData(badgeText: '20th oct', title: 'Realtime Sync'),
    _PopularShowcaseData(badgeText: '24th oct', title: 'Shader Lab'),
  ];

  @override
  Widget build(BuildContext context) {
    final initial = widget.userName.trim().isNotEmpty
        ? widget.userName.trim()[0].toUpperCase()
        : 'D';

    return ListView(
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
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 24,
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
        const SizedBox(height: 18),
        const Text(
          'Your Devs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _activeDevs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final dev = _activeDevs[index];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(
                        userName: dev.name,
                        username: dev.handle,
                        token: widget.token,
                        isSelf: false,
                        navUserName: widget.userName,
                        navTabIndex: 0,
                      ),
                    ),
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF231C30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        dev.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (dev.online)
                      Positioned(
                        right: 1,
                        bottom: 1,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4ADE80),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF0E0B14),
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "DevUp's on Live",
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
        SizedBox(
          height: 265,
          child: Row(
            children: List.generate(_liveSessions.length, (index) {
              final item = _liveSessions[index];
              final isFollowed = _followedCards.contains(index);

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 6,
                    right: index == _liveSessions.length - 1 ? 0 : 6,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: item.surfaceColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF282233),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppTheme.primaryPurple,
                                child: Text(
                                  item.creatorName[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.creatorName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                    ),
                                    Text(
                                      item.followersText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color:
                                        Colors.white.withValues(alpha: 0.6),
                                        fontSize: 8,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isFollowed) {
                                      _followedCards.remove(index);
                                    } else {
                                      _followedCards.add(index);
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isFollowed
                                        ? AppTheme.primaryPurple
                                        : const Color(0xFF3A3447),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    isFollowed ? 'Following' : 'Follow',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.02,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurple,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '• ${item.durationText}',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 11,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                item.viewersText,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF282233),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.extraCountText,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Popular DevUp',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _popularItems.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final pop = _popularItems[index];
              return GestureDetector(
                onTap: widget.onOpenSaved,
                child: Container(
                  width: 124,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1622),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryPurple,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            pop.badgeText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        pop.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DevStoryItem {
  final String name;
  final String handle;
  final bool online;

  const _DevStoryItem({
    required this.name,
    required this.handle,
    required this.online,
  });
}

class _LiveSessionCardData {
  final String creatorName;
  final String followersText;
  final String title;
  final String durationText;
  final String viewersText;
  final String extraCountText;
  final Color surfaceColor;

  const _LiveSessionCardData({
    required this.creatorName,
    required this.followersText,
    required this.title,
    required this.durationText,
    required this.viewersText,
    required this.extraCountText,
    required this.surfaceColor,
  });
}

class _PopularShowcaseData {
  final String badgeText;
  final String title;

  const _PopularShowcaseData({
    required this.badgeText,
    required this.title,
  });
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
                  ),A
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