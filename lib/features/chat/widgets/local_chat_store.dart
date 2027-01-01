import 'package:flutter/material.dart';

class SavedContactRequest {
  final String requestId;
  final String fromUserId;
  final String fromUserName;
  final String fromUsername;
  final String toUserId;
  String status; // 'pending', 'accepted', 'denied'

  SavedContactRequest({
    required this.requestId,
    required this.fromUserId,
    required this.fromUserName,
    required this.fromUsername,
    required this.toUserId,
    this.status = 'pending',
  });
}

class LocalChatStore extends ChangeNotifier {
  static final LocalChatStore instance = LocalChatStore._();
  LocalChatStore._();

  final Map<String, List>> _conversationsByToken = {};
  final Map<String, List>> _messagesByKey = {};
  final List<SavedContactRequest> _contactRequests = [];

  String _tokenKey(String? token) =>
      (token == null || token.trim().isEmpty) ? 'default' : token.trim();

  String _convKey(String? token, String targetUserId) =>
      '${_tokenKey(token)}::$targetUserId';

  void recordConversation({
    required String? token,
    required String targetUserId,
    required String targetUserName,
    required String targetUsername,
    String? lastMessage,
    int unreadCount = 0,
    bool isGroup = false,
    List<String> memberIds = const [],
  }) {
    final tKey = _tokenKey(token);
    final list = _conversationsByToken.putIfAbsent(tKey, () => []);
    final idx = list.indexWhere(
          (c) => (c['targetUser']?['_id']?.toString() ?? '') == targetUserId,
    );

    final entry = <String, dynamic>{
      'isGroup': isGroup,
      'memberIds': memberIds,
      'targetUser': {
        '_id': targetUserId,
        'name': targetUserName,
        'username': targetUsername,
      },
      'lastMessage':
      lastMessage ?? (idx != -1 ? (list[idx]['lastMessage'] ?? '') : ''),
      'unreadCount': unreadCount,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (idx != -1) {
      list[idx] = entry;
    } else {
      list.insert(0, entry);
    }
    notifyListeners();
  }

  List> getConversations(String? token) {
    return List>.from(
      _conversationsByToken[_tokenKey(token)] ?? const [],
    );
  }

  void appendMessage({
    required String? token,
    required String targetUserId,
    required String targetUserName,
    required String targetUsername,
    required Map<String, dynamic> message,
    int unreadCount = 0,
  }) {
    final key = _convKey(token, targetUserId);
    final msgs = _messagesByKey.putIfAbsent(key, () => []);
    final text = message['text']?.toString() ?? '';
    final createdAt = message['createdAt']?.toString() ?? '';
    final alreadyExists = msgs.any(
          (m) =>
      (m['text']?.toString() ?? '') == text &&
          (m['createdAt']?.toString() ?? '') == createdAt &&
          text.isNotEmpty,
    );
    if (!alreadyExists) {
      msgs.add(Map<String, dynamic>.from(message));
    }

    recordConversation(
      token: token,
      targetUserId: targetUserId,
      targetUserName: targetUserName,
      targetUsername: targetUsername,
      lastMessage: text,
      unreadCount: unreadCount,
    );
  }

  List> getMessages(String? token, String targetUserId) {
    return List>.from(
      _messagesByKey[_convKey(token, targetUserId)] ?? const [],
    );
  }

  void sendContactRequest({
    required String fromUserId,
    required String fromUserName,
    required String fromUsername,
    required String toUserId,
  }) {
    final existingIdx = _contactRequests.indexWhere(
          (r) =>
      r.fromUserId == fromUserId &&
          r.toUserId == toUserId &&
          r.status == 'pending',
    );
    if (existingIdx != -1) return;

    _contactRequests.insert(
      0,
      SavedContactRequest(
        requestId: 'req_${DateTime.now().microsecondsSinceEpoch}',
        fromUserId: fromUserId,
        fromUserName: fromUserName,
        fromUsername: fromUsername,
        toUserId: toUserId,
        status: 'pending',
      ),
    );
    notifyListeners();
  }

  List<SavedContactRequest> pendingRequestsForUser(String userId) {
    if (userId.isEmpty) return List<SavedContactRequest>.from(_contactRequests);
    return _contactRequests
        .where((r) => r.toUserId == userId && r.status == 'pending')
        .toList();
  }

  void respondToRequest(String requestId, {required bool accept}) {
    final idx = _contactRequests.indexWhere((r) => r.requestId == requestId);
    if (idx == -1) return;
    _contactRequests[idx].status = accept ? 'accepted' : 'denied';
    notifyListeners();
  }
}