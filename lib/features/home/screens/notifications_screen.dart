import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../chat/widgets/local_chat_store.dart';

class NotificationsScreen extends StatefulWidget {
  final String? token;

  const NotificationsScreen({
    super.key,
    required this.token,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List _items = [];
  bool _loading = true;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    _myUserId = _extractUserIdFromJwt(widget.token);
    LocalChatStore.instance.addListener(_onStoreChanged);
    _loadNotifications();
  }

  @override
  void dispose() {
    LocalChatStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  String? _extractUserIdFromJwt(String? token) {
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      return payload['userId']?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadNotifications() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final res = await http
          .get(
        Uri.parse('${ApiConstants.baseUrl}/users/me/notifications'),
        headers: {'Authorization': 'Bearer $token'},
      )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
        final decoded = jsonDecode(res.body);
        final list = decoded is Map && decoded['notifications'] is List
            ? decoded['notifications'] as List
            : const [];
        setState(() {
          _items
            ..clear()
            ..addAll(list);
          _loading = false;
        });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingRequests =
    LocalChatStore.instance.pendingRequestsForUser(_myUserId ?? '');

    return Scaffold(
      backgroundColor: const Color(0xFFF6F3FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textDark,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryPurple,
        backgroundColor: Colors.white,
        onRefresh: _loadNotifications,
        child: _loading
            ? const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryPurple),
        )
            : (pendingRequests.isEmpty && _items.isEmpty)
            ? const Center(
          child: Text(
            'No notifications yet.',
            style: TextStyle(
              color: Color(0xFF6E6E73),
              fontSize: 14,
            ),
          ),
        )
            : ListView(
          padding: const EdgeInsets.all(18),
          children: [
            for (final req in pendingRequests)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.primaryPurple
                        .withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${req.fromUserName} (@${req.fromUsername}) wants to add you as a saved contact.',
                      style: const TextStyle(
                        color: AppTheme.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.textDark,
                              side: BorderSide(
                                color: AppTheme.primaryPurple
                                    .withValues(alpha: 0.25),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              LocalChatStore.instance
                                  .respondToRequest(
                                req.requestId,
                                accept: false,
                              );
                            },
                            child: const Text('Deny'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryPurple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              LocalChatStore.instance
                                  .respondToRequest(
                                req.requestId,
                                accept: true,
                              );
                            },
                            child: const Text('Accept'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            for (final raw in _items) ...[
              Builder(
                builder: (context) {
                  final n = raw is Map ? raw : const {};
                  final message =
                  (n['message']?.toString() ?? 'Activity update')
                      .trim();
                  final isFollow = n['type']?.toString() == 'follow';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.primaryPurple
                            .withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F0FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isFollow
                                ? Icons.person_add_alt_1_rounded
                                : Icons.forum_rounded,
                            color: AppTheme.primaryPurple,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}