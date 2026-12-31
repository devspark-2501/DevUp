import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_screen.dart';
import 'home_dashboard_screen.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String? username;
  final String? emailOrContact;
  final String? avatarUrl;
  final String? bio;
  final String? targetUserId;
  final String? token;
  final int followersCount;
  final int followingCount;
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
    this.targetUserId,
    this.token,
    this.followersCount = 0,
    this.followingCount = 0,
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
  bool _isFollowBusy = false;

  late String _name;
  late String? _handle;
  late String? _bio;
  late String? _avatarUrl;
  late int _followersCount;
  late int _followingCount;

  final _followersList = [];
  final _followingList = [];

  @override
  void initState() {
    super.initState();
    _name = widget.userName;
    _handle = widget.username;
    _bio = widget.bio;
    _avatarUrl = widget.avatarUrl;
    _followersCount = widget.followersCount;
    _followingCount = widget.followingCount;
    _fetchLiveProfile();
  }

  String? _resolveProfileId() {
    if (widget.targetUserId != null && widget.targetUserId!.trim().isNotEmpty) {
      return widget.targetUserId!.trim();
    }
    if (!widget.isSelf || widget.token == null || widget.token!.isEmpty) {
      return null;
    }
    try {
      final parts = widget.token!.split('.');
      if (parts.length != 3) return null;
      final payload =
      jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      return payload['userId']?.toString();
    } catch (e) {
      debugPrint('Profile token parse error: $e');
      return null;
    }
  }

  Future<void> _fetchLiveProfile() async {
    final id = _resolveProfileId();
    if (id == null || id.isEmpty) return;

    try {
      final headers = <String, String>{};
      if (widget.token != null && widget.token!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${widget.token}';
      }
      final res = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/users/$id/profile'),
        headers: headers,
      );
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        final user = data is Map && data['user'] is Map
            ? Map.from(data['user'])
            : const {};
        setState(() {
          _name = (user['name']?.toString() ?? '').trim().isNotEmpty
              ? user['name'].toString().trim()
              : _name;
          _handle = (user['username']?.toString() ?? '').trim().isNotEmpty
              ? user['username'].toString().trim()
              : _handle;
          _bio = (user['bio']?.toString() ?? '').trim();
          final apiAvatar = (user['avatarUrl']?.toString() ?? '').trim();
          if (apiAvatar.isNotEmpty) _avatarUrl = apiAvatar;
          _followersCount =
              (user['followersCount'] as num?)?.toInt() ?? _followersCount;
          _followingCount =
              (user['followingCount'] as num?)?.toInt() ?? _followingCount;
          _isFollowing = user['isFollowing'] == true;

          final rawFollowers =
          user['followers'] is Iterable ? user['followers'] : const [];
          final rawFollowing =
          user['following'] is Iterable ? user['following'] : const [];
          _followersList.clear();
          for (final f in rawFollowers) {
            if (f is Map) _followersList.add(Map.from(f));
          }
          _followingList.clear();
          for (final f in rawFollowing) {
            if (f is Map) _followingList.add(Map.from(f));
          }
        });
      }
    } catch (e) {
      debugPrint('Fetch profile error: $e');
    }
  }

  Future<void> _toggleFollow() async {
    if (widget.isSelf || _isFollowBusy) return;
    final token = widget.token;
    final targetId = widget.targetUserId?.trim();

    if (token == null ||
        token.isEmpty ||
        targetId == null ||
        targetId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in again so your account token can follow users.'),
        ),
      );
      return;
    }

    setState(() => _isFollowBusy = true);
    try {
      final res = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/users/$targetId/follow'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _isFollowing = data['isFollowing'] == true;
          _followersCount =
              (data['followersCount'] as num?)?.toInt() ?? _followersCount;
          _followingCount =
              (data['followingCount'] as num?)?.toInt() ?? _followingCount;
        });
        _fetchLiveProfile();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update follow status.')),
        );
      }
    } catch (e) {
      debugPrint('Follow toggle error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Network error while following.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isFollowBusy = false);
    }
  }

  void _openConnectionsSheet({required bool showFollowers}) {
    final list = showFollowers ? _followersList : _followingList;
    final title = showFollowers ? 'Followers' : 'Following';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                      color: AppTheme.textDark.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$title (${list.length})',
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No connections yet.',
                        style: TextStyle(
                          color: Color(0xFF6E6E73),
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
                      itemCount: list.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final rawItem = list[index];
                        final item = rawItem is Map ? rawItem : const {};
                        final itemId = (item['_id']?.toString() ?? '').trim();
                        final itemName =
                        (item['name']?.toString() ?? '').trim().isNotEmpty
                            ? item['name'].toString().trim()
                            : 'Developer';
                        final itemHandle =
                        (item['username']?.toString() ?? '').trim();
                        final itemAvatar =
                        (item['avatarUrl']?.toString() ?? '').trim();

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryPurple,
                            backgroundImage: itemAvatar.isNotEmpty
                                ? NetworkImage(itemAvatar)
                                : null,
                            child: itemAvatar.isEmpty
                                ? Text(
                              itemName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                                : null,
                          ),
                          title: Text(
                            itemName,
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: itemHandle.isNotEmpty
                              ? Text(
                            '@$itemHandle',
                            style: const TextStyle(
                              color: AppTheme.primaryPurple,
                              fontSize: 12,
                            ),
                          )
                              : null,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            if (itemId.isNotEmpty) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(
                                    userName: itemName,
                                    username: itemHandle,
                                    avatarUrl:
                                    itemAvatar.isNotEmpty ? itemAvatar : null,
                                    targetUserId: itemId,
                                    token: widget.token,
                                    isSelf: false,
                                    navUserName: widget.navUserName ?? _cleanName,
                                    navTabIndex: widget.navTabIndex,
                                  ),
                                ),
                              );
                            }
                          },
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
  }

  String get _cleanName =>
      _name.trim().isNotEmpty ? _name.trim() : 'Developer';

  String get _cleanHandle {
    if (_handle != null && _handle!.trim().isNotEmpty) {
      return _handle!.trim().replaceAll('@', '');
    }
    final sanitized =
    _cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');
    return sanitized.isNotEmpty ? sanitized : 'devup_user';
  }

  String? get _resolvedPhotoUrl {
    if (_bgImageFailed) return null;
    if (_avatarUrl != null && _avatarUrl!.trim().isNotEmpty) {
      return _avatarUrl!.trim();
    }
    final contact = widget.emailOrContact?.trim().toLowerCase() ?? '';
    if (contact.contains('@')) {
      final hash = md5.convert(utf8.encode(contact)).toString();
      return 'https://www.gravatar.com/avatar/$hash?d=404&s=600';
    }
    return null;
  }

  void _openSettings() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => ProfileSettingsScreen(
          userName: _cleanName,
          username: _cleanHandle,
          emailOrContact: widget.emailOrContact,
          bio: _bio,
          avatarUrl: _avatarUrl,
          token: widget.token,
        ),
      ),
    )
        .then((_) => _fetchLiveProfile());
  }

  void _openChat() {
    final token = widget.token;
    final targetId = widget.targetUserId;
    if (token == null ||
        token.isEmpty ||
        targetId == null ||
        targetId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Sign in again so your session token is active for chat.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          token: token,
          targetUserId: targetId,
          targetUserName: _cleanName,
          targetUsername: _cleanHandle,
          targetAvatarUrl: _avatarUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bioText =
    (_bio != null && _bio!.trim().isNotEmpty) ? _bio!.trim() : '';
    final photoUrl = _resolvedPhotoUrl;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF6F3FC),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _LightProfileBackdrop(
            photoUrl: photoUrl,
            initial: _cleanName[0].toUpperCase(),
            onImageError: () {
              if (!_bgImageFailed && mounted) {
                setState(() => _bgImageFailed = true);
              }
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.isSelf)
                    _LightCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    )
                  else
                    const SizedBox(width: 1),
                  Material(
                    color: Colors.white,
                    elevation: 1,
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
                            color: AppTheme.primaryPurple.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.settings_rounded,
                              size: 15,
                              color: AppTheme.textDark,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Settings',
                              style: TextStyle(
                                color: AppTheme.textDark,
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
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    color: Colors.white,
                    border: Border.all(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _cleanName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textDark,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '@$_cleanHandle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.primaryPurple,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ActionCircle(
                            filled: _isStarred,
                            onTap: () =>
                                setState(() => _isStarred = !_isStarred),
                            child: Icon(
                              _isStarred
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: _isStarred
                                  ? Colors.white
                                  : AppTheme.textDark,
                              size: 20,
                            ),
                          ),
                          if (!widget.isSelf) ...[
                            const SizedBox(width: 10),
                            _ActionCircle(
                              filled: true,
                              onTap: _openChat,
                              child: const Icon(
                                Icons.mail_outline_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (bioText.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          bioText,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF4B5563),
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _openConnectionsSheet(showFollowers: true),
                              child: _StatBlock(
                                value: '$_followersCount',
                                label: 'Followers',
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _openConnectionsSheet(showFollowers: false),
                              child: _StatBlock(
                                value: '$_followingCount',
                                label: 'Following',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!widget.isSelf) ...[
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isFollowing
                                  ? const Color(0xFFEDE9FE)
                                  : AppTheme.primaryPurple,
                              foregroundColor: _isFollowing
                                  ? AppTheme.primaryPurple
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _toggleFollow,
                            child: Text(
                              _isFollowing ? 'Following' : 'Follow',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
                  username: _handle,
                  token: widget.token,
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

class _LightProfileBackdrop extends StatelessWidget {
  final String? photoUrl;
  final String initial;
  final VoidCallback onImageError;

  const _LightProfileBackdrop({
    required this.photoUrl,
    required this.initial,
    required this.onImageError,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: const Color(0xFFF6F3FC),
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 168,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                height: 1.0,
              ),
            ),
          ),
        ),
        if (photoUrl != null)
          Image.network(
            photoUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onImageError());
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}

class _LightCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _LightCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      shape: CircleBorder(
        side: BorderSide(color: AppTheme.primaryPurple.withValues(alpha: 0.16)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: AppTheme.textDark, size: 18),
        ),
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  final bool filled;
  final Widget child;
  final VoidCallback onTap;

  const _ActionCircle({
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
          color: filled ? AppTheme.primaryPurple : const Color(0xFFF3F0FA),
          border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.2),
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
            color: AppTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6E6E73),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/screens/chat_screen.dart';
import 'home_dashboard_screen.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String? username;
  final String? emailOrContact;
  final String? avatarUrl;
  final String? bio;
  final String? targetUserId;
  final String? token;
  final int followersCount;
  final int followingCount;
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
    this.targetUserId,
    this.token,
    this.followersCount = 0,
    this.followingCount = 0,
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
  bool _isFollowBusy = false;

  late String _name;
  late String? _handle;
  late String? _bio;
  late String? _avatarUrl;
  late int _followersCount;
  late int _followingCount;

  final List _followersList = [];
  final List _followingList = [];

  @override
  void initState() {
    super.initState();
    _name = widget.userName;
    _handle = widget.username;
    _bio = widget.bio;
    _avatarUrl = widget.avatarUrl;
    _followersCount = widget.followersCount;
    _followingCount = widget.followingCount;
    _fetchLiveProfile();
  }

  String? _resolveProfileId() {
    if (widget.targetUserId != null && widget.targetUserId!.trim().isNotEmpty) {
      return widget.targetUserId!.trim();
    }
    if (!widget.isSelf || widget.token == null || widget.token!.isEmpty) {
      return null;
    }
    try {
      final parts = widget.token!.split('.');
      if (parts.length != 3) return null;
      final payload =
      jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      return payload['userId']?.toString();
    } catch (e) {
      debugPrint('Profile token parse error: $e');
      return null;
    }
  }

  Future<void> _fetchLiveProfile() async {
    final id = _resolveProfileId();
    if (id == null || id.isEmpty) return;

    try {
      final headers = <String, String>{};
      if (widget.token != null && widget.token!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${widget.token}';
      }
      final res = await http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/users/$id/profile'),
        headers: headers,
      )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        final user = data is Map && data['user'] is Map
            ? Map.from(data['user'])
            : const {};
        setState(() {
          _name = (user['name']?.toString() ?? '').trim().isNotEmpty
              ? user['name'].toString().trim()
              : _name;
          _handle = (user['username']?.toString() ?? '').trim().isNotEmpty
              ? user['username'].toString().trim()
              : _handle;
          _bio = (user['bio']?.toString() ?? '').trim();
          final apiAvatar = (user['avatarUrl']?.toString() ?? '').trim();
          if (apiAvatar.isNotEmpty) _avatarUrl = apiAvatar;
          _followersCount =
              (user['followersCount'] as num?)?.toInt() ?? _followersCount;
          _followingCount =
              (user['followingCount'] as num?)?.toInt() ?? _followingCount;
          _isFollowing = user['isFollowing'] == true;

          final rawFollowers =
          user['followers'] is Iterable ? user['followers'] : const [];
          final rawFollowing =
          user['following'] is Iterable ? user['following'] : const [];
          _followersList.clear();
          for (final f in rawFollowers) {
            if (f is Map) _followersList.add(Map.from(f));
          }
          _followingList.clear();
          for (final f in rawFollowing) {
            if (f is Map) _followingList.add(Map.from(f));
          }
        });
      }
    } catch (e) {
      debugPrint('Fetch profile error: $e');
    }
  }

  Future<void> _toggleFollow() async {
    if (widget.isSelf || _isFollowBusy) return;
    final token = widget.token;
    final targetId = widget.targetUserId?.trim();

    if (token == null ||
        token.isEmpty ||
        targetId == null ||
        targetId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in again so your account token can follow users.'),
        ),
      );
      return;
    }

    setState(() => _isFollowBusy = true);
    try {
      final res = await http
          .post(
        Uri.parse('${ApiConstants.baseUrl}/users/$targetId/follow'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _isFollowing = data['isFollowing'] == true;
          _followersCount =
              (data['followersCount'] as num?)?.toInt() ?? _followersCount;
          _followingCount =
              (data['followingCount'] as num?)?.toInt() ?? _followingCount;
        });
        _fetchLiveProfile();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update follow status.')),
        );
      }
    } catch (e) {
      debugPrint('Follow toggle error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Network error while following.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isFollowBusy = false);
    }
  }

  void _openConnectionsSheet({required bool showFollowers}) {
    final list = showFollowers ? _followersList : _followingList;
    final title = showFollowers ? 'Followers' : 'Following';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                      color: AppTheme.textDark.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$title (${list.length})',
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No connections yet.',
                        style: TextStyle(
                          color: Color(0xFF6E6E73),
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
                      itemCount: list.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final itemId = (item['_id']?.toString() ?? '').trim();
                        final itemName =
                        (item['name']?.toString() ?? '').trim().isNotEmpty
                            ? item['name'].toString().trim()
                            : 'Developer';
                        final itemHandle =
                        (item['username']?.toString() ?? '').trim();
                        final itemAvatar =
                        (item['avatarUrl']?.toString() ?? '').trim();

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryPurple,
                            backgroundImage: itemAvatar.isNotEmpty
                                ? NetworkImage(itemAvatar)
                                : null,
                            child: itemAvatar.isEmpty
                                ? Text(
                              itemName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                                : null,
                          ),
                          title: Text(
                            itemName,
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: itemHandle.isNotEmpty
                              ? Text(
                            '@$itemHandle',
                            style: const TextStyle(
                              color: AppTheme.primaryPurple,
                              fontSize: 12,
                            ),
                          )
                              : null,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            if (itemId.isNotEmpty) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(
                                    userName: itemName,
                                    username: itemHandle,
                                    avatarUrl:
                                    itemAvatar.isNotEmpty ? itemAvatar : null,
                                    targetUserId: itemId,
                                    token: widget.token,
                                    isSelf: false,
                                    navUserName: widget.navUserName ?? _cleanName,
                                    navTabIndex: widget.navTabIndex,
                                  ),
                                ),
                              );
                            }
                          },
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
  }

  String get _cleanName =>
      _name.trim().isNotEmpty ? _name.trim() : 'Developer';

  String get _cleanHandle {
    if (_handle != null && _handle!.trim().isNotEmpty) {
      return _handle!.trim().replaceAll('@', '');
    }
    final sanitized =
    _cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '_');
    return sanitized.isNotEmpty ? sanitized : 'devup_user';
  }

  String? get _resolvedPhotoUrl {
    if (_bgImageFailed) return null;
    if (_avatarUrl != null && _avatarUrl!.trim().isNotEmpty) {
      return _avatarUrl!.trim();
    }
    final contact = widget.emailOrContact?.trim().toLowerCase() ?? '';
    if (contact.contains('@')) {
      final hash = md5.convert(utf8.encode(contact)).toString();
      return 'https://www.gravatar.com/avatar/$hash?d=404&s=600';
    }
    return null;
  }

  void _openSettings() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => ProfileSettingsScreen(
          userName: _cleanName,
          username: _cleanHandle,
          emailOrContact: widget.emailOrContact,
          bio: _bio,
          avatarUrl: _avatarUrl,
          token: widget.token,
        ),
      ),
    )
        .then((_) => _fetchLiveProfile());
  }

  void _openChat() {
    final token = widget.token;
    final targetId = widget.targetUserId;
    if (token == null ||
        token.isEmpty ||
        targetId == null ||
        targetId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Sign in again so your session token is active for chat.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          token: token,
          targetUserId: targetId,
          targetUserName: _cleanName,
          targetUsername: _cleanHandle,
          targetAvatarUrl: _avatarUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bioText =
    (_bio != null && _bio!.trim().isNotEmpty) ? _bio!.trim() : '';
    final photoUrl = _resolvedPhotoUrl;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF6F3FC),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _LightProfileBackdrop(
            photoUrl: photoUrl,
            initial: _cleanName[0].toUpperCase(),
            onImageError: () {
              if (!_bgImageFailed && mounted) {
                setState(() => _bgImageFailed = true);
              }
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.isSelf)
                    _LightCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    )
                  else
                    const SizedBox(width: 1),
                  Material(
                    color: Colors.white,
                    elevation: 1,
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
                            color: AppTheme.primaryPurple.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.settings_rounded,
                              size: 15,
                              color: AppTheme.textDark,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Settings',
                              style: TextStyle(
                                color: AppTheme.textDark,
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
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    color: Colors.white,
                    border: Border.all(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _cleanName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textDark,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '@$_cleanHandle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.primaryPurple,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ActionCircle(
                            filled: _isStarred,
                            onTap: () =>
                                setState(() => _isStarred = !_isStarred),
                            child: Icon(
                              _isStarred
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: _isStarred
                                  ? Colors.white
                                  : AppTheme.textDark,
                              size: 20,
                            ),
                          ),
                          if (!widget.isSelf) ...[
                            const SizedBox(width: 10),
                            _ActionCircle(
                              filled: true,
                              onTap: _openChat,
                              child: const Icon(
                                Icons.mail_outline_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (bioText.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          bioText,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF4B5563),
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _openConnectionsSheet(showFollowers: true),
                              child: _StatBlock(
                                value: '$_followersCount',
                                label: 'Followers',
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _openConnectionsSheet(showFollowers: false),
                              child: _StatBlock(
                                value: '$_followingCount',
                                label: 'Following',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!widget.isSelf) ...[
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isFollowing
                                  ? const Color(0xFFEDE9FE)
                                  : AppTheme.primaryPurple,
                              foregroundColor: _isFollowing
                                  ? AppTheme.primaryPurple
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _toggleFollow,
                            child: Text(
                              _isFollowing ? 'Following' : 'Follow',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
                  username: _handle,
                  token: widget.token,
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

class DevUpFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final String userName;
  final int unreadChatsCount;
  final ValueChanged<int> onTap;

  const DevUpFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.userName,
    this.unreadChatsCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, 'Home'),
      (Icons.chat_bubble_rounded, 'Chats'),
      (Icons.explore_rounded, 'Explore'),
      (Icons.bookmark_rounded, 'Saved'),
      (Icons.person_rounded, 'Profile'),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final active = index == currentIndex;
              final icon = items[index].$1;
              final label = items[index].$2;
              final showBadge = index == 1 && unreadChatsCount > 0;

              return GestureDetector(
                onTap: () => onTap(index),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: active
                        ? AppTheme.primaryPurple.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 20,
                            color: active
                                ? AppTheme.primaryPurple
                                : const Color(0xFF6E6E73),
                          ),
                          if (active) ...[
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: const TextStyle(
                                color: AppTheme.primaryPurple,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (showBadge)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFDC2626),
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              unreadChatsCount > 99
                                  ? '99+'
                                  : '$unreadChatsCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _LightProfileBackdrop extends StatelessWidget {
  final String? photoUrl;
  final String initial;
  final VoidCallback onImageError;

  const _LightProfileBackdrop({
    required this.photoUrl,
    required this.initial,
    required this.onImageError,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: const Color(0xFFF6F3FC),
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 168,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                height: 1.0,
              ),
            ),
          ),
        ),
        if (photoUrl != null)
          Image.network(
            photoUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onImageError());
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}

class _LightCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _LightCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      shape: CircleBorder(
        side: BorderSide(color: AppTheme.primaryPurple.withValues(alpha: 0.16)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: AppTheme.textDark, size: 18),
        ),
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  final bool filled;
  final Widget child;
  final VoidCallback onTap;

  const _ActionCircle({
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
          color: filled ? AppTheme.primaryPurple : const Color(0xFFF3F0FA),
          border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.2),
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
            color: AppTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6E6E73),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}