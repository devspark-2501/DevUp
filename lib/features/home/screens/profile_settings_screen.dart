import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';

class ProfileSettingsScreen extends StatelessWidget {
  final String userName;
  final String? username;
  final String? emailOrContact;
  final String? bio;

  const ProfileSettingsScreen({
    super.key,
    required this.userName,
    this.username,
    this.emailOrContact,
    this.bio,
  });

  @override
  Widget build(BuildContext context) {
    final cleanHandle = (username != null && username!.trim().isNotEmpty)
        ? username!.trim().replaceAll('@', '')
        : userName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FC),
        elevation: 0,
        foregroundColor: AppTheme.textDark,
        title: const Text(
          'Profile Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppTheme.primaryPurple.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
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
                if (emailOrContact != null && emailOrContact!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    emailOrContact!.trim(),
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.lavenderTop.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        color: AppTheme.primaryPurple,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Profile editing controls (name, bio, avatar/background photo, and links) will be wired here next.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textDark,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}