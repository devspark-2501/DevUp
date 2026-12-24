import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import 'home_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String userName;
  final String? username;
  final String? emailOrContact;
  final bool isSelf;
  final String? navUserName;
  final int navTabIndex;
  final ValueChanged<int>? onSelectNavTab;

  const ProfileScreen({
    super.key,
    required this.userName,
    this.username,
    this.emailOrContact,
    this.isSelf = true,
    this.navUserName,
    this.navTabIndex = 4,
    this.onSelectNavTab,
  });

  @override
  Widget build(BuildContext context) {
    final cleanName = userName.trim().isNotEmpty ? userName.trim() : 'Developer';
    final cleanHandle = (username != null && username!.trim().isNotEmpty)
        ? username!.trim().replaceAll('@', '')
        : cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');
    final initial = cleanName[0].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: isSelf
          ? null
          : AppBar(
        backgroundColor: const Color(0xFFF8F6FC),
        elevation: 0,
        foregroundColor: AppTheme.textDark,
        title: Text(
          '@$cleanHandle',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF9B6BFF), AppTheme.primaryPurple],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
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
                  const SizedBox(height: 14),
                  Text(
                    cleanName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@$cleanHandle',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                  if (emailOrContact != null &&
                      emailOrContact!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      emailOrContact!.trim(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lavenderTop.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isSelf ? 'Open Developer Profile' : 'Public Profile',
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Building on DevUp. Anyone can find you by @$cleanHandle and start a conversation directly.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF6E6E73),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !isSelf
          ? DevUpFloatingNavBar(
        currentIndex: navTabIndex,
        userName: navUserName ?? cleanName,
        onTap: (index) {
          if (onSelectNavTab != null) {
            onSelectNavTab!(index);
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => HomeDashboardScreen(
                  userName: navUserName ?? cleanName,
                  username: username,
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