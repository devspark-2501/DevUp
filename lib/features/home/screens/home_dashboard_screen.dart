import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';

class HomeDashboardScreen extends StatefulWidget {
  final String userName;
  final String? token;

  const HomeDashboardScreen({
    super.key,
    required this.userName,
    this.token,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeFeedTab(
        userName: widget.userName,
        onOpenChats: () => setState(() => _currentIndex = 1),
        onOpenExplore: () => setState(() => _currentIndex = 2),
      ),
      const _PlaceholderTab(
        title: 'Messages',
        subtitle: 'Direct developer chats, snippets, and rooms.',
        icon: Icons.forum_rounded,
      ),
      const _PlaceholderTab(
        title: 'Explore Devs',
        subtitle: 'Discover builders, stacks, and open collaborations.',
        icon: Icons.hub_rounded,
      ),
      const _PlaceholderTab(
        title: 'Saved',
        subtitle: 'Bookmarked threads, repos, and code snippets.',
        icon: Icons.bookmarks_rounded,
      ),
      _ProfileTab(userName: widget.userName),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: _DevUpBottomBar(
        currentIndex: _currentIndex,
        userName: widget.userName,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HOME FEED TAB
// ---------------------------------------------------------------------------

class _HomeFeedTab extends StatelessWidget {
  final String userName;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenExplore;

  const _HomeFeedTab({
    required this.userName,
    required this.onOpenChats,
    required this.onOpenExplore,
  });

  static const _activeDevs = [
    _DevPresence(name: 'You', role: 'Host', isYou: true),
    _DevPresence(name: 'Aarav', role: 'Flutter'),
    _DevPresence(name: 'Maya', role: 'Node.js'),
    _DevPresence(name: 'Rohan', role: 'UI/UX'),
    _DevPresence(name: 'Priya', role: 'DevOps'),
    _DevPresence(name: 'Karan', role: 'AI/ML'),
  ];

  @override
  Widget build(BuildContext context) {
    final firstName = userName.trim().isNotEmpty
        ? userName.trim().split(' ').first
        : 'Developer';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        // Top Header
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF9B6BFF), AppTheme.primaryPurple],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.terminal_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DevUp',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Hey $firstName, ready to ship?',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF6E6E73),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            _HeaderIconButton(
              icon: Icons.notifications_none_rounded,
              showDot: true,
              onTap: () {},
            ),
            const SizedBox(width: 8),
            _HeaderIconButton(
              icon: Icons.add_rounded,
              filled: true,
              onTap: onOpenChats,
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Search Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: AppTheme.primaryPurple.withValues(alpha: 0.75),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Search developers, stacks, or rooms...',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 16,
                  color: AppTheme.primaryPurple,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Active Builders Strip
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _activeDevs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final dev = _activeDevs[index];
              return _PresenceAvatar(dev: dev, onTap: onOpenChats);
            },
          ),
        ),

        const SizedBox(height: 18),

        // Hero Workspace Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF9B6BFF),
                AppTheme.primaryPurple,
                Color(0xFF5D2AE0),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withValues(alpha: 0.32),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                top: -22,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF86EFAC),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'CLUSTER LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Developer Hub',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your session & MongoDB connection are synced. Start a room or connect with builders.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroActionChip(
                          icon: Icons.forum_rounded,
                          label: 'Open Chats',
                          onTap: onOpenChats,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HeroActionChip(
                          icon: Icons.hub_rounded,
                          label: 'Explore Devs',
                          outlined: true,
                          onTap: onOpenExplore,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Quick Stats Row
        const Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.bolt_rounded,
                label: 'Active Rooms',
                value: '04',
                badgeColor: Color(0xFFEDE9FE),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.group_rounded,
                label: 'Online Devs',
                value: '18',
                badgeColor: Color(0xFFF3E8FF),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Quick Actions Header
        const Text(
          'Workspace',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 12),

        _FeatureTile(
          icon: Icons.forum_rounded,
          title: 'Messages & Rooms',
          subtitle: 'Real-time Socket.io chats with code blocks',
          trailing: 'Live',
          onTap: onOpenChats,
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          icon: Icons.rocket_launch_rounded,
          title: 'Find Collaborators',
          subtitle: 'Match by Flutter, Node.js, UI/UX, or AI stack',
          trailing: 'New',
          onTap: onOpenExplore,
        ),
        const SizedBox(height: 10),
        const _FeatureTile(
          icon: Icons.cloud_done_rounded,
          title: 'Backend Sync',
          subtitle: 'Express API & MongoDB Atlas connected',
          trailing: 'OK',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// SUB-WIDGETS
// ---------------------------------------------------------------------------

class _DevPresence {
  final String name;
  final String role;
  final bool isYou;

  const _DevPresence({
    required this.name,
    required this.role,
    this.isYou = false,
  });
}

class _PresenceAvatar extends StatelessWidget {
  final _DevPresence dev;
  final VoidCallback onTap;

  const _PresenceAvatar({required this.dev, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initial = dev.name.isNotEmpty ? dev.name[0].toUpperCase() : 'D';
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: dev.isYou
                      ? null
                      : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF9B6BFF), AppTheme.primaryPurple],
                  ),
                  color: dev.isYou
                      ? AppTheme.primaryPurple.withValues(alpha: 0.25)
                      : null,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CircleAvatar(
                    backgroundColor: dev.isYou
                        ? AppTheme.lavenderTop.withValues(alpha: 0.45)
                        : const Color(0xFFEDE9FE),
                    child: dev.isYou
                        ? const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primaryPurple,
                      size: 24,
                    )
                        : Text(
                      initial,
                      style: const TextStyle(
                        color: AppTheme.primaryPurple,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dev.isYou
                        ? AppTheme.primaryPurple
                        : const Color(0xFF22C55E),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: dev.isYou
                      ? const Icon(Icons.add, size: 10, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            dev.name,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final bool showDot;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    this.filled = false,
    this.showDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppTheme.primaryPurple : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: filled
                ? null
                : Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.14),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 21,
                color: filled ? Colors.white : AppTheme.textDark,
              ),
              if (showDot)
                Positioned(
                  right: 9,
                  top: 9,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryPurple,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool outlined;
  final VoidCallback onTap;

  const _HeroActionChip({
    required this.icon,
    required this.label,
    this.outlined = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: outlined ? Colors.white.withValues(alpha: 0.14) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: outlined ? Colors.white : AppTheme.primaryPurple,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: outlined ? Colors.white : AppTheme.primaryPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color badgeColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.primaryPurple.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppTheme.primaryPurple),
          ),
          const SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF6E6E73),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback? onTap;

  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryPurple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  trailing,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PLACEHOLDER & PROFILE TABS
// ---------------------------------------------------------------------------

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderTab({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6E6E73),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  icon,
                  size: 46,
                  color: AppTheme.primaryPurple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final String userName;

  const _ProfileTab({required this.userName});

  @override
  Widget build(BuildContext context) {
    final initial = userName.trim().isNotEmpty
        ? userName.trim()[0].toUpperCase()
        : 'D';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9B6BFF), AppTheme.primaryPurple],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.lavenderTop.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'DevUp Builder',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BOTTOM NAVIGATION BAR
// ---------------------------------------------------------------------------

class _DevUpBottomBar extends StatelessWidget {
  final int currentIndex;
  final String userName;
  final ValueChanged<int> onTap;

  const _DevUpBottomBar({
    required this.currentIndex,
    required this.userName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = userName.trim().isNotEmpty
        ? userName.trim()[0].toUpperCase()
        : 'D';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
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
                  ? Icons.hub_rounded
                  : Icons.hub_outlined,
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
                        ? AppTheme.primaryPurple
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
              ? AppTheme.primaryPurple.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color:
              selected ? AppTheme.primaryPurple : const Color(0xFF8E8E93),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryPurple,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}