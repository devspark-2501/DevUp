import 'package:flutter/material.dart';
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
}

class AccountSwitcherStorage {
  static final List<SavedAccount> _accounts = [];

  static Future<List<SavedAccount>> loadAccounts() async {
    return List<SavedAccount>.from(_accounts);
  }

  static Future<void> saveAccount(SavedAccount account) async {
    if (account.token.isEmpty) return;
    _accounts.removeWhere(
          (a) =>
      (a.userId.isNotEmpty && a.userId == account.userId) ||
          (a.username.isNotEmpty &&
              a.username.toLowerCase() == account.username.toLowerCase()),
    );
    _accounts.insert(0, account);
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
                    'No saved accounts in this session yet.',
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