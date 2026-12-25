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
  final VoidCallback onOpenChats;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenProfile;

  const _DevUpHomeFeedTab({
    required this.userName,
    this.username,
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
    _DevStoryItem(name: 'Aarav', handle: 'aarav_dev', online: true, accent: Color(0xFF8B5CF6)),
    _DevStoryItem(name: 'Maya', handle: 'maya_ui', online: true, accent: Color(0xFFA855F7)),
    _DevStoryItem(name: 'Rohan', handle: 'rohan_rs', online: true, accent: Color(0xFF6366F1)),
    _DevStoryItem(name: 'Nisha', handle: 'nisha_ml', online: true, accent: Color(0xFFC084FC)),
    _DevStoryItem(name: 'Kabir', handle: 'kabir_ops', online: false, accent: Color(0xFF7C3AED)),
    _DevStoryItem(name: 'Zoya', handle: 'zoya_fl', online: true, accent: Color(0xFF9333EA)),
  ];

  static const List<_LiveSessionCardData> _liveSessions = [
    _LiveSessionCardData(
      creatorName: 'Marina',
      followersText: '119 FOLLOWERS',
      title: 'WINDS OF\nDESTINY',
      durationText: '2m',
      viewersText: '86.54k',
      extraCountText: '+15',
      topGradient: [Color(0xFF0E7490), Color(0xFF4C1D95), Color(0xFF140D24)],
      glowColor: Color(0xFF38BDF8),
    ),
    _LiveSessionCardData(
      creatorName: 'Marina',
      followersText: '119 FOLLOWERS',
      title: 'WINDS OF\nDESTINY',
      durationText: '2m',
      viewersText: '86.54k',
      extraCountText: '+12',
      topGradient: [Color(0xFF9F1239), Color(0xFF5B21B6), Color(0xFF140D24)],
      glowColor: Color(0xFFF472B6),
    ),
  ];

  static const List<_PopularShowcaseData> _popularItems = [
    _PopularShowcaseData(
      badgeText: '18th oct',
      badgeColor: Color(0xFF2563EB),
      title: 'UI Kit',
      colors: [Color(0xFFFDE68A), Color(0xFF7C3AED), Color(0xFF1E1035)],
    ),
    _PopularShowcaseData(
      badgeText: '20th oct',
      badgeColor: Color(0xFF7C3AED),
      title: 'Realtime Sync',
      colors: [Color(0xFF1E3A2F), Color(0xFF4C1D95), Color(0xFF120C1E)],
    ),
    _PopularShowcaseData(
      badgeText: '24th oct',
      badgeColor: Color(0xFF9333EA),
      title: 'Shader Lab',
      colors: [Color(0xFF92400E), Color(0xFF6D28D9), Color(0xFF170F26)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final initial = widget.userName.trim().isNotEmpty
        ? widget.userName.trim()[0].toUpperCase()
        : 'D';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        // Top header bar: purple-lavender star mark + DevUp title + notification + profile avatar
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF38BDF8),
                    Color(0xFFC084FC),
                    AppTheme.primaryPurple,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.45),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 17,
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
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEDE4FF), Color(0xFF9B6BFF)],
                  ),
                  border: Border.all(
                    color: AppTheme.lavenderTop.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Color(0xFF180F29),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Horizontal active developer avatars row with online dot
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
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            dev.accent.withValues(alpha: 0.95),
                            const Color(0xFF23153C),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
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
                          width: 15,
                          height: 15,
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

        // Live sessions header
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

        // Two-column tall cards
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: item.topGradient,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Soft ambient highlight
                          Positioned(
                            top: 26,
                            left: 16,
                            right: 16,
                            height: 130,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: RadialGradient(
                                  colors: [
                                    item.glowColor.withValues(alpha: 0.34),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top glass pill inside card: avatar + name/followers + Follow button
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1A1426)
                                            .withValues(alpha: 0.68),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 13,
                                            backgroundColor:
                                            AppTheme.primaryPurple,
                                            child: Text(
                                              item.creatorName[0],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  item.creatorName,
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.1,
                                                  ),
                                                ),
                                                Text(
                                                  item.followersText,
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.65),
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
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
                                                horizontal: 9,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isFollowed
                                                    ? AppTheme.primaryPurple
                                                    : const Color(0xFF3A3447)
                                                    .withValues(alpha: 0.9),
                                                borderRadius:
                                                BorderRadius.circular(14),
                                              ),
                                              child: Text(
                                                isFollowed
                                                    ? 'Following'
                                                    : 'Follow',
                                                style: TextStyle(
                                                  color: isFollowed
                                                      ? Colors.white
                                                      : const Color(0xFFEAB308),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const Spacer(),

                                // Bold uppercase title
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

                                // Bottom LIVE pill + duration + viewers + +15 badge
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF97316),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'LIVE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '• ${item.durationText}',
                                      style: TextStyle(
                                        color:
                                        Colors.white.withValues(alpha: 0.75),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        item.viewersText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.extraCountText,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 18),

        // Lower section: Popular DevUp builds / showcases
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
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: pop.colors,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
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
                            color: pop.badgeColor,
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
  final Color accent;

  const _DevStoryItem({
    required this.name,
    required this.handle,
    required this.online,
    required this.accent,
  });
}

class _LiveSessionCardData {
  final String creatorName;
  final String followersText;
  final String title;
  final String durationText;
  final String viewersText;
  final String extraCountText;
  final List<Color> topGradient;
  final Color glowColor;

  const _LiveSessionCardData({
    required this.creatorName,
    required this.followersText,
    required this.title,
    required this.durationText,
    required this.viewersText,
    required this.extraCountText,
    required this.topGradient,
    required this.glowColor,
  });
}

class _PopularShowcaseData {
  final String badgeText;
  final Color badgeColor;
  final String title;
  final List<Color> colors;

  const _PopularShowcaseData({
    required this.badgeText,
    required this.badgeColor,
    required this.title,
    required this.colors,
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
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.lavenderTop.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 38,
                  color: Color(0xFFD8C7FF),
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
                color: const Color(0xFF282036).withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppTheme.lavenderTop.withValues(alpha: 0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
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
              ? AppTheme.primaryPurple.withValues(alpha: 0.34)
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