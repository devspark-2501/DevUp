import 'dart:convert';
import 'dart:ui';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import 'home_dashboard_screen.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String? username;
  final String? emailOrContact;
  final String? avatarUrl;
  final String? bio;
  final int followersCount;
  final int followingCount;
  final int creationsCount;
  final bool isSelf;
  final String? navUserName;
  final int navTabIndex;
  final ValueChanged<int>? onSelectNavTab;

  const ProfileScreen({
    super.key,
    required this.userName,
    this.username,
    this.emailOrContact,
    this.avatarUrl,
    this.bio,
    this.followersCount = 521,
    this.followingCount = 345,
    this.creationsCount = 64,
    this.isSelf = true,
    this.navUserName,
    this.navTabIndex = 4,
    this.onSelectNavTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isFollowing = false;
  bool _isStarred = false;
  bool _bgImageFailed = false;

  String get _cleanName =>
      widget.userName.trim().isNotEmpty ? widget.userName.trim() : 'Developer';

  String get _cleanHandle {
    if (widget.username != null && widget.username!.trim().isNotEmpty) {
      return widget.username!.trim().replaceAll('@', '');
    }
    final sanitized =
    _cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');
    return sanitized.isNotEmpty ? sanitized : 'devup_user';
  }

  String? get _resolvedPhotoUrl {
    if (_bgImageFailed) return null;
    if (widget.avatarUrl != null && widget.avatarUrl!.trim().isNotEmpty) {
      return widget.avatarUrl!.trim();
    }
    final contact = widget.emailOrContact?.trim().toLowerCase() ?? '';
    if (contact.contains('@')) {
      final hash = md5.convert(utf8.encode(contact)).toString();
      return 'https://www.gravatar.com/avatar/$hash?d=404&s=600';
    }
    return null;
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileSettingsScreen(
          userName: _cleanName,
          username: _cleanHandle,
          emailOrContact: widget.emailOrContact,
          bio: widget.bio,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bioText = (widget.bio != null && widget.bio!.trim().isNotEmpty)
        ? widget.bio!.trim()
        : 'Developers building fast, social-first apps with clean UI and real-time tools.';
    final photoUrl = _resolvedPhotoUrl;
    final displayFollowers = widget.followersCount + (_isFollowing ? 1 : 0);

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF140E21),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background portrait / Gravatar / DevUp purple-lavender fallback
          _ProfileBackdrop(
            photoUrl: photoUrl,
            initial: _cleanName[0].toUpperCase(),
            onImageError: () {
              if (!_bgImageFailed && mounted) {
                setState(() => _bgImageFailed = true);
              }
            },
          ),

          // Subtle top gradient for crisp top controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 130,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF120B22).withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Top bar: Back (if viewing someone else) + Edit Profile pill
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.isSelf)
                    _TopCircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181129).withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: Color(0xFFD8C7FF),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'DevUp Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Material(
                    color: const Color(0xFF14111A).withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: _openSettings,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.settings_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Edit Profile',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Frosted dark glass card anchored above floating bottom bar
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  widget.isSelf ? 104 : 104,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF211638).withValues(alpha: 0.84),
                            const Color(0xFF120E1A).withValues(alpha: 0.92),
                          ],
                        ),
                        border: Border.all(
                          color: AppTheme.lavenderTop.withValues(alpha: 0.24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  _cleanName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    height: 1.08,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: _openSettings,
                                child: Text(
                                  'See profile',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '@$_cleanHandle',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _GlassActionCircle(
                                filled: _isStarred,
                                onTap: () =>
                                    setState(() => _isStarred = !_isStarred),
                                child: Icon(
                                  _isStarred
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _GlassActionCircle(
                                filled: true,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Direct messaging with @$_cleanHandle coming up.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.mail_outline_rounded,
                                  color: Color(0xFF14111A),
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            bioText,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _StatBlock(
                                value: '$displayFollowers',
                                label: 'Followers',
                              ),
                              _StatBlock(
                                value: '${widget.followingCount}',
                                label: 'Following',
                              ),
                              _StatBlock(
                                value: '${widget.creationsCount}',
                                label: 'Creations',
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          // Theme-matched vibrant gradient CTA pill
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                gradient: LinearGradient(
                                  colors: _isFollowing
                                      ? [
                                    const Color(0xFF6B46C1),
                                    AppTheme.primaryPurple,
                                  ]
                                      : [
                                    const Color(0xFF93C5FD),
                                    const Color(0xFFC084FC),
                                    AppTheme.primaryPurple,
                                    const Color(0xFFF472B6),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryPurple
                                        .withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(26),
                                  onTap: () => setState(
                                        () => _isFollowing = !_isFollowing,
                                  ),
                                  child: Center(
                                    child: Text(
                                      widget.isSelf
                                          ? 'Customize Profile'
                                          : (_isFollowing
                                          ? 'Following'
                                          : 'Follow'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Container(
                              width: 44,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !widget.isSelf
          ? DevUpFloatingNavBar(
        currentIndex: widget.navTabIndex,
        userName: widget.navUserName ?? _cleanName,
        onTap: (index) {
          if (widget.onSelectNavTab != null) {
            widget.onSelectNavTab!(index);
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => HomeDashboardScreen(
                  userName: widget.navUserName ?? _cleanName,
                  username: widget.username,
                  initialIndex: index,
                ),
              ),
                  (route) => false,
            );
          }
        },
      )
          : null,
    );
  }
}

class _ProfileBackdrop extends StatelessWidget {
  final String? photoUrl;
  final String initial;
  final VoidCallback onImageError;

  const _ProfileBackdrop({
    required this.photoUrl,
    required this.initial,
    required this.onImageError,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Default purple/lavender backdrop
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFEDE4FF),
                Color(0xFFCBB6FA),
                Color(0xFF7C3AED),
                Color(0xFF23153C),
              ],
              stops: [0.0, 0.35, 0.72, 1.0],
            ),
          ),
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 168,
                fontWeight: FontWeight.w900,
                color: Colors.white.withValues(alpha: 0.22),
                height: 1.0,
              ),
            ),
          ),
        ),

        // Existing Gravatar / avatar image when available
        if (photoUrl != null)
          Image.network(
            photoUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onImageError());
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}

class _TopCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopCircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF14111A).withValues(alpha: 0.78),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}

class _GlassActionCircle extends StatelessWidget {
  final bool filled;
  final Widget child;
  final VoidCallback onTap;

  const _GlassActionCircle({
    required this.filled,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled
              ? Colors.white
              : AppTheme.primaryPurple.withValues(alpha: 0.32),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.28),
          ),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String value;
  final String label;

  const _StatBlock({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}