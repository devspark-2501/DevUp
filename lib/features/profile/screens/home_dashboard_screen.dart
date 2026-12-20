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
      ),
      const _PlaceholderTab(
        title: 'Messages',
        subtitle: 'Direct developer chats & rooms will live here next.',
        icon: Icons.chat_bubble_outline_rounded,
      ),
      const _PlaceholderTab(
        title: 'Explore Devs',
        subtitle: 'Discover builders, stacks, and collabs.',
        icon: Icons.explore_outlined,
      ),
      const _PlaceholderTab(
        title: 'Saved',
        subtitle: 'Bookmarked snippets, threads, and repos.',
        icon: Icons.bookmark_border_rounded,
      ),
      _ProfileTab(userName: widget.userName),
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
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

class _HomeFeedTab extends StatelessWidget {
  final String userName;
  final VoidCallback onOpenChats;

  const _HomeFeedTab({
    required this.userName,
    required this.onOpenChats,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DevUp',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Welcome back, $userName',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF6E6E73),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: onOpenChats,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.textDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF9B6BFF),
                AppTheme.primaryPurple,
              ],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Developer Hub',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your auth & session are live. Ready to hook up real-time chats next.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '</>',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Quick Overview',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 12),
        _SimpleStatusCard(
          title: 'Active Chats',
          subtitle: 'Jump into the Messages tab to wire up conversations',
          trailingText: 'Soon',
          onTap: onOpenChats,
        ),
        const SizedBox(height: 12),
        const _SimpleStatusCard(
          title: 'Workspace Status',
          subtitle: 'Connected to backend API & MongoDB',
          trailingText: 'Online',
        ),
      ],
    );
  }
}

class _SimpleStatusCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailingText;
  final VoidCallback? onTap;

  const _SimpleStatusCard({
    required this.title,
    required this.subtitle,
    required this.trailingText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  trailingText,
                  style: const TextStyle(
                    fontSize: 12,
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
              child: Icon(
                icon,
                size: 56,
                color: AppTheme.primaryPurple.withValues(alpha: 0.45),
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
          CircleAvatar(
            radius: 38,
            backgroundColor: AppTheme.primaryPurple,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            userName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'DevUp Member',
            style: TextStyle(
              fontSize: 13.5,
              color: Color(0xFF6E6E73),
            ),
          ),
        ],
      ),
    );
  }
}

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
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        border: Border(
          top: BorderSide(color: AppTheme.borderGrey.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BarIconButton(
                icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _BarIconButton(
                icon: currentIndex == 1
                    ? Icons.chat_bubble_rounded
                    : Icons.chat_bubble_outline_rounded,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _BarIconButton(
                icon: currentIndex == 2
                    ? Icons.explore_rounded
                    : Icons.explore_outlined,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _BarIconButton(
                icon: currentIndex == 3
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                selected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              GestureDetector(
                onTap: () => onTap(4),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryPurple,
                    border: currentIndex == 4
                        ? Border.all(color: AppTheme.textDark, width: 2)
                        : null,
                  ),
                  alignment: Alignment.center,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIconButton extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _BarIconButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 25,
        color: selected ? AppTheme.primaryPurple : const Color(0xFF71717A),
      ),
    );
  }
}