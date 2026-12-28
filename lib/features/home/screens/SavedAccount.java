import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import 'edit_profile_screen.dart';
import 'home_dashboard_screen.dart';

class SavedAccount {
    final String name;
    final String username;
    final String? email;
    final String? token;

  const SavedAccount({
        required this.name,
                required this.username,
                this.email,
                this.token,
    });
}

class BlockedUser {
    final String name;
    final String username;

  const BlockedUser({
        required this.name,
                required this.username,
    });
}

class ProfileSettingsScreen extends StatefulWidget {
    final String userName;
    final String? username;
    final String? emailOrContact;
    final String? bio;
    final String? avatarUrl;
    final String? token;
    final List<SavedAccount>? savedAccounts;
    final List<BlockedUser>? blockedUsers;

  const ProfileSettingsScreen({
        super.key,
                required this.userName,
                this.username,
                this.emailOrContact,
                this.bio,
                this.avatarUrl,
                this.token,
                this.savedAccounts,
                this.blockedUsers,
    });

    @override
    State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
    late String _name;
    late String _handle;
    late String _bio;
    late String? _avatarUrl;
    bool _notificationsEnabled = true;

    late List<SavedAccount> _accounts;
    late List<BlockedUser> _blockedUsers;
    final List _followers = [];

    @override
    void initState() {
        super.initState();
        _name = widget.userName.trim().isNotEmpty
                ? widget.userName.trim()
                : 'Developer';
        _handle = (widget.username != null && widget.username!.trim().isNotEmpty)
        ? widget.username!.trim().replaceAll('@', '')
        : _name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');
        _bio = widget.bio?.trim() ?? '';
        _avatarUrl = widget.avatarUrl?.trim();

        _accounts = widget.savedAccounts != null && widget.savedAccounts!.isNotEmpty
                ? List<SavedAccount>.from(widget.savedAccounts!)
        : [
        SavedAccount(
                name: _name,
                username: _handle,
                email: widget.emailOrContact,
                token: widget.token,
            ),
          ];

        _blockedUsers = widget.blockedUsers != null
                ? List<BlockedUser>.from(widget.blockedUsers!)
        : [];

        _loadFollowers();
    }

    String? _myUserIdFromToken() {
        final token = widget.token;
        if (token == null || token.isEmpty) return null;
        try {
            final parts = token.split('.');
            if (parts.length != 3) return null;
            final payload =
            jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
            return payload['userId']?.toString();
        } catch (_) {
            return null;
        }
    }

    Future<void> _loadFollowers() async {
        final myId = _myUserIdFromToken();
        final token = widget.token;
        if (myId == null || token == null || token.isEmpty) return;

        try {
            final res = await http.get(
                    Uri.parse('${ApiConstants.baseUrl}/users/$myId/profile'),
                    headers: {'Authorization': 'Bearer $token'},
      );
            if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
                final decoded = jsonDecode(res.body);
                final user =
                decoded is Map && decoded['user'] is Map ? decoded['user'] as Map : const {};
                final list =
                user['followers'] is List ? user['followers'] as List : const [];
                setState(() {
                    _followers
                            ..clear()
                            ..addAll(list);
                });
            }
        } catch (_) {}
    }

    Future<void> _removeFollower(String followerId, int index) async {
        final token = widget.token;
        setState(() => _followers.removeAt(index));

        if (token == null || token.isEmpty || followerId.isEmpty) return;
        try {
            await http.delete(
                    Uri.parse('${ApiConstants.baseUrl}/users/me/followers/$followerId'),
                    headers: {'Authorization': 'Bearer $token'},
      );
            _loadFollowers();
        } catch (_) {}
    }

    void _openManageFollowersSheet() {
        showModalBottomSheet(
                context: context,
                backgroundColor: const Color(0xFF18141F),
                shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
        builder: (sheetContext) {
        return StatefulBuilder(
                builder: (context, setSheetState) {
            return SafeArea(
                    child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            Center(
                    child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
            Text(
                    'Followers (${_followers.length})',
                    style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
            if (_followers.isEmpty)
                Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
                    child: Text(
                    'No followers to manage.',
                    style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.62),
            fontSize: 13.5,
                            ),
                          ),
                        ),
                      )
                    else
            ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _followers.length,
                    separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
            itemBuilder: (context, index) {
                final f = _followers[index] is Map
                                ? _followers[index] as Map
                                : const {};
                final fId = (f['_id']?.toString() ?? '').trim();
                final fName =
                (f['name']?.toString() ?? '').trim().isNotEmpty
                        ? f['name'].toString().trim()
                        : 'Developer';
                final fHandle =
                (f['username']?.toString() ?? '').trim();

                return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryPurple,
                        child: Text(
                        fName[0].toUpperCase(),
                        style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                title: Text(
                        fName,
                        style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                                ),
                              ),
                subtitle: fHandle.isNotEmpty
                        ? Text(
                        '@$fHandle',
                        style: TextStyle(
                        color: Colors.white
                        .withValues(alpha: 0.62),
                fontSize: 12,
                                      ),
                                    )
                                  : null,
                        trailing: TextButton(
                        onPressed: () async {
                    await _removeFollower(fId, index);
                    setSheetState(() {});
                },
                child: const Text(
                        'Remove',
                        style: TextStyle(
                        color: Color(0xFFF87171),
                        fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
            },
                        ),
                      ),
                  ],
                ),
              ),
            );
        },
        );
      },
    );
    }

    Future<void> _openEditProfile() async {
        final result = await Navigator.of(context).push(
                MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                name: _name,
                username: _handle,
                bio: _bio,
                avatarUrl: _avatarUrl,
                token: widget.token,
        ),
      ),
    );

        if (result is Map && mounted) {
            setState(() {
                _name = (result['name']?.toString() ?? '').trim().isNotEmpty
                        ? result['name'].toString().trim()
                        : _name;
                _handle = (result['username']?.toString() ?? '').trim().isNotEmpty
                        ? result['username'].toString().trim()
                        : _handle;
                _bio = result['bio']?.toString().trim() ?? _bio;
                _avatarUrl = result['avatarUrl']?.toString().trim();
            });
        }
    }

    void _openSwitchAccountSheet() {
        showModalBottomSheet(
                context: context,
                backgroundColor: const Color(0xFF18141F),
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
        Center(
                child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                'Switch Account',
                style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
        Text(
                'Your current session stays saved while you switch.',
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.62),
        fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                ..._accounts.map((acc) {
        final isCurrent = acc.username == _handle;
        return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                backgroundColor: isCurrent
                ? AppTheme.primaryPurple
                : const Color(0xFF282233),
                child: Text(
                acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'D',
                style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
        title: Text(
                acc.name,
                style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                      ),
                    ),
        subtitle: Text(
                '@${acc.username}',
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
        fontSize: 12.5,
                      ),
                    ),
        trailing: isCurrent
                ? const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFFD8C7FF),
                          )
                        : const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF8E8E93),
                          ),
        onTap: () {
            Navigator.of(sheetContext).pop();
            if (!isCurrent) {
                Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                                builder: (_) => HomeDashboardScreen(
                        userName: acc.name,
                        username: acc.username,
                        token: acc.token,
                            ),
                          ),
                (route) => false,
                        );
            }
        },
                  );
                }),
                const Divider(color: Color(0xFF2B2436), height: 24),
        ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                color: const Color(0xFF282233),
                borderRadius: BorderRadius.circular(12),
                    ),
        child: const Icon(
                Icons.person_add_alt_1_rounded,
                color: Colors.white,
                size: 20,
                    ),
                  ),
        title: const Text(
                'Add another account',
                style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                    ),
                  ),
        onTap: () {
            Navigator.of(sheetContext).pop();
            _openAddAccount();
        },
                ),
              ],
            ),
          ),
        );
      },
    );
    }

    void _openAddAccount() {
        Navigator.of(context).push(
                MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
      ),
    );
    }

    void _openBlockedUsersPage() {
        Navigator.of(context).push(
                MaterialPageRoute(
                        builder: (_) => _BlockedUsersScreen(
                blockedUsers: _blockedUsers,
                onUnblock: (index) {
                setState(() {
                _blockedUsers.removeAt(index);
            });
          },
        ),
      ),
    );
    }

    void _confirmLogout() {
        showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                backgroundColor: const Color(0xFF18141F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
                'Log out?',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
                'You will be signed out of @$_handle on this device.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
        ),
        actions: [
        TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFFA1A1AA)),
            ),
          ),
        ElevatedButton(
                style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
            ),
        onPressed: () {
            Navigator.of(dialogContext).pop();
            Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
              );
        },
        child: const Text('Log Out'),
          ),
        ],
      ),
    );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
                backgroundColor: const Color(0xFF0E0B14),
                appBar: AppBar(
                backgroundColor: const Color(0xFF0E0B14),
                foregroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
                'Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
        body: Column(
                children: [
        Expanded(
                child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
        Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                color: const Color(0xFF18141F),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
        child: Row(
                children: [
        CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.primaryPurple,
                backgroundImage:
        (_avatarUrl != null && _avatarUrl!.isNotEmpty)
                                ? NetworkImage(_avatarUrl!)
                                : null,
                child: (_avatarUrl == null || _avatarUrl!.isEmpty)
                            ? Text(
                _name[0].toUpperCase(),
                style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),
        Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
        Text(
                _name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
        Text(
                '@$_handle',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                color: Color(0xFFD8C7FF),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const _SectionLabel('PROFILE'),
                const SizedBox(height: 8),
        _SettingsTile(
                icon: Icons.edit_rounded,
                title: 'Edit Profile',
                subtitle: 'Name, @username, bio, and profile picture',
                onTap: _openEditProfile,
                ),
                const SizedBox(height: 10),
        _SettingsTile(
                icon: Icons.group_remove_rounded,
                title: 'Manage Followers',
                subtitle: '${_followers.length} followers • Tap to remove',
                onTap: _openManageFollowersSheet,
                ),
                const SizedBox(height: 22),
                const _SectionLabel('ACCOUNTS'),
                const SizedBox(height: 8),
        _SettingsTile(
                icon: Icons.switch_account_rounded,
                title: 'Switch Account',
                subtitle: 'Keep current session saved and switch',
                onTap: _openSwitchAccountSheet,
                ),
                const SizedBox(height: 10),
        _SettingsTile(
                icon: Icons.person_add_alt_1_rounded,
                title: 'Add Account',
                subtitle: 'Sign in with another DevUp account',
                onTap: _openAddAccount,
                ),
                const SizedBox(height: 22),
                const _SectionLabel('PREFERENCES'),
                const SizedBox(height: 8),
        Container(
                padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
                  ),
        decoration: BoxDecoration(
                color: const Color(0xFF18141F),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
        child: Row(
                children: [
        Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                color: const Color(0xFF282233),
                borderRadius: BorderRadius.circular(12),
                        ),
        child: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
        Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                            const Text(
                'Notifications',
                style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                              ),
                            ),
        Text(
                _notificationsEnabled
                        ? 'Allowed on device'
                        : 'Muted',
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
        fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
        Switch(
                value: _notificationsEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: AppTheme.primaryPurple,
                inactiveTrackColor: const Color(0xFF2B2436),
                onChanged: (val) =>
                setState(() => _notificationsEnabled = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const _SectionLabel('PRIVACY'),
                const SizedBox(height: 8),
        _SettingsTile(
                icon: Icons.block_rounded,
                title: 'Blocked Users',
                subtitle: _blockedUsers.isEmpty
                ? 'No blocked users'
                : '${_blockedUsers.length} blocked',
                onTap: _openBlockedUsersPage,
                ),
              ],
            ),
          ),
        SafeArea(
                top: false,
                child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2A1619),
                foregroundColor: const Color(0xFFF87171),
                elevation: 0,
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                color: const Color(0xFFEF4444).withValues(alpha: 0.3),
                      ),
                    ),
                  ),
        onPressed: _confirmLogout,
                icon: const Icon(Icons.logout_rounded, size: 19),
        label: const Text(
                'Log Out',
                style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    }
}

class _SectionLabel extends StatelessWidget {
    final String text;
  const _SectionLabel(this.text);

    @override
    Widget build(BuildContext context) {
        return Padding(
                padding: const EdgeInsets.only(left: 4),
        child: Text(
                text,
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
        fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
        ),
      ),
    );
    }
}

class _SettingsTile extends StatelessWidget {
    final IconData icon;
    final String title;
    final String subtitle;
    final VoidCallback onTap;

  const _SettingsTile({
        required this.icon,
                required this.title,
                required this.subtitle,
                required this.onTap,
    });

    @override
    Widget build(BuildContext context) {
        return Material(
                color: const Color(0xFF18141F),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onTap,
                child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
        child: Row(
                children: [
        Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                color: const Color(0xFF282233),
                borderRadius: BorderRadius.circular(12),
                ),
        child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
        Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
        Text(
                title,
                style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
        Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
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
    }
}

class _BlockedUsersScreen extends StatefulWidget {
    final List<BlockedUser> blockedUsers;
    final ValueChanged<int> onUnblock;

  const _BlockedUsersScreen({
        required this.blockedUsers,
                required this.onUnblock,
    });

    @override
    State<_BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<_BlockedUsersScreen> {
    @override
    Widget build(BuildContext context) {
        return Scaffold(
                backgroundColor: const Color(0xFF0E0B14),
                appBar: AppBar(
                backgroundColor: const Color(0xFF0E0B14),
                foregroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
                'Blocked Users',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
        body: widget.blockedUsers.isEmpty
                ? Center(
                child: Text(
                "You haven't blocked anyone.",
                style: TextStyle(
                color: Colors.white.withValues(alpha: 0.62),
        fontSize: 14,
                ),
              ),
            )
          : ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: widget.blockedUsers.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
            final user = widget.blockedUsers[index];
            return Container(
                    padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
            decoration: BoxDecoration(
                    color: const Color(0xFF18141F),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
            child: Row(
                    children: [
            CircleAvatar(
                    backgroundColor: const Color(0xFF282233),
                    child: Text(
                    user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : 'D',
                    style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
            Expanded(
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            Text(
                    user.name,
                    style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                              ),
                            ),
            if (user.username.isNotEmpty)
                Text(
                        '@${user.username}',
                        style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
            TextButton(
                    onPressed: () {
                widget.onUnblock(index);
                setState(() {});
            },
            child: const Text(
                    'Unblock',
                    style: TextStyle(
                    color: Color(0xFFD8C7FF),
                    fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
        },
            ),
    );
    }
}