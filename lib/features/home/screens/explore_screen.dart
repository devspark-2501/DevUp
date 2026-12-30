import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import 'profile_screen.dart';

class ExploreScreen extends StatefulWidget {
  final String? token;
  final String currentUserName;
  final String? currentUsername;
  final int currentTabIndex;
  final ValueChanged<int>? onSelectTab;

  const ExploreScreen({
    super.key,
    this.token,
    this.currentUserName = 'Developer',
    this.currentUsername,
    this.currentTabIndex = 2,
    this.onSelectTab,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  final _authService = AuthService();

  List<dynamic> _users = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    _debounce?.cancel();

    if (query.isEmpty) {
      setState(() {
        _users = [];
        _isLoading = false;
        _hasSearched = false;
        _error = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () {
      _runSearch(_searchController.text);
    });
  }

  Future<void> _runSearch(String query) async {
    final clean = query.trim().replaceAll('@', '');
    if (clean.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _error = null;
    });

    try {
      final results = await _authService
          .searchUsers(clean)
          .timeout(const Duration(seconds: 8));
      if (!mounted) return;
      setState(() {
        _users = results;
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Search timed out. Check your connection.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Could not search developers.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final queryText = _searchController.text.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FB),
      body: Stack(
        children: [
          // Soft purple glow matching the login screen
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.primaryPurple.withValues(alpha: 0.24),
                      AppTheme.primaryPurple.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Text(
                    'Explore',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.primaryPurple.withValues(alpha: 0.18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.07),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(color: AppTheme.textDark),
                      decoration: InputDecoration(
                        hintText: 'Search @username or name...',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9CA3AF),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: AppTheme.primaryPurple.withValues(alpha: 0.85),
                        ),
                        suffixIcon: queryText.isNotEmpty
                            ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Color(0xFF8E8E93),
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _users = [];
                              _hasSearched = false;
                              _error = null;
                            });
                          },
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: !_hasSearched
                      ? const Center(
                    child: Text(
                      'Type a @username or name to search.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF8E8E93),
                      ),
                    ),
                  )
                      : _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryPurple,
                    ),
                  )
                      : _error != null
                      ? Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  )
                      : _users.isEmpty
                      ? const Center(
                    child: Text(
                      'No matching developers found.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      4,
                      20,
                      100,
                    ),
                    itemCount: _users.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final raw = _users[index];
                      final user = raw is Map
                          ? Map<String, dynamic>.from(raw)
                          : <String, dynamic>{};
                      final targetId =
                      (user['_id'] ?? user['id'])
                          ?.toString()
                          .trim();
                      final name =
                          (user['name'] as String?)?.trim() ??
                              'Developer';
                      final username =
                          (user['username'] as String?)
                              ?.trim() ??
                              '';
                      final email =
                      (user['email'] as String?)?.trim();
                      final initial = name.isNotEmpty
                          ? name[0].toUpperCase()
                          : 'D';

                      return Material(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius:
                          BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProfileScreen(
                                  userName: name,
                                  username: username,
                                  emailOrContact: email,
                                  targetUserId: targetId,
                                  token: widget.token,
                                  isSelf: false,
                                  navUserName:
                                  widget.currentUserName,
                                  navTabIndex:
                                  widget.currentTabIndex,
                                  onSelectNavTab: (tabIndex) {
                                    Navigator.of(context)
                                        .pop();
                                    widget.onSelectTab
                                        ?.call(tabIndex);
                                  },
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(18),
                              border: Border.all(
                                color: AppTheme.primaryPurple
                                    .withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow
                                            .ellipsis,
                                        style:
                                        const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight:
                                          FontWeight.w700,
                                          color: AppTheme
                                              .textDark,
                                        ),
                                      ),
                                      const SizedBox(
                                          height: 2),
                                      Text(
                                        username.isNotEmpty
                                            ? '@$username'
                                            : 'Developer',
                                        maxLines: 1,
                                        overflow: TextOverflow
                                            .ellipsis,
                                        style:
                                        const TextStyle(
                                          fontSize: 13,
                                          fontWeight:
                                          FontWeight.w600,
                                          color: AppTheme
                                              .primaryPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration:
                                  const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme
                                        .primaryPurple,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight:
                                      FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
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
        ],
      ),
    );
  }
}