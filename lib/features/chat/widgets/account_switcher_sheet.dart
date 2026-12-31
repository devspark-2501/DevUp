import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_theme.dart';

class SavedAccount {
  final String userId;
  final String name;
  final String username;
  final String? emailOrContact;
  final String? avatarUrl;
  final String? bio;
  final String token;

  const SavedAccount({
    required this.userId,
    required this.name,
    required this.username,
    this.emailOrContact,
    this.avatarUrl,
    this.bio,
    required this.token,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'username': username,
    'emailOrContact': emailOrContact,
    'avatarUrl': avatarUrl,
    'bio': bio,
    'token': token,
  };

  factory SavedAccount.fromJson(Map<String, dynamic> json) => SavedAccount(
    userId: json['userId']?.toString() ?? '',
    name: json['name']?.toString() ?? 'Developer',
    username: json['username']?.toString() ?? '',
    emailOrContact: json['emailOrContact']?.toString(),
    avatarUrl: json['avatarUrl']?.toString(),
    bio: json['bio']?.toString(),
    token: json['token']?.toString() ?? '',
  );
}

class AccountSwitcherStorage {
  static const _key = 'devup_saved_accounts_v1';

  static Future<List<SavedAccount>> loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType()
        .map((m) => SavedAccount.fromJson(Map<String, dynamic>.from(m)))
        .where((a) => a.token.isNotEmpty)
        .toList();
  }

  static Future<void> saveAccount(SavedAccount account) async {
    if (account.token.isEmpty) return;
    final current = await loadAccounts();
    current.removeWhere((a) =>
    (a.userId.isNotEmpty && a.userId == account.userId) ||
        (a.username.isNotEmpty &&
            a.username.toLowerCase() == account.username.toLowerCase()));
    current.insert(0, account);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }
}

Future<void> showSwitchAccountSheet({
  required BuildContext context,
  required String currentUsername,
  required ValueChanged<SavedAccount> onSelectAccount,
  required VoidCallback onAddAnotherAccount,
}) async {
  final accounts = await AccountSwitcherStorage.loadAccounts();
  if (!context.mounted) return;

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
              const Text(
                'Switch Account',
                style: TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (accounts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No saved accounts on this device yet.',
                    style: TextStyle(color: Color(0xFF6E6E73)),
                  ),
                )
              else
                ...accounts.map((acc) {
                  final isCurrent = acc.username.toLowerCase() ==
                      currentUsername.replaceAll('@', '').toLowerCase();
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryPurple,
                      child: Text(
                        acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'D',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      acc.name,
                      style: const TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '@${acc.username}',
                      style: const TextStyle(
                        color: AppTheme.primaryPurple,
                        fontSize: 12,
                      ),
                    ),
                    trailing: isCurrent
                        ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.primaryPurple,
                    )
                        : const Icon(
                      Icons.swap_horiz_rounded,
                      color: Color(0xFF6E6E73),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onSelectAccount(acc);
                    },
                  );
                }),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryPurple,
                    side: const BorderSide(color: AppTheme.primaryPurple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    onAddAnotherAccount();
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Log in or Register Another Account'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}