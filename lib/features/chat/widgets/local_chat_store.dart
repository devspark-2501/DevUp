import 'package:flutter/material.dart';

class SavedContactRequest {
  final String requestId;
  final String fromUserId;
  final String fromUserName;
  final String fromUsername;
  final String toUserId;
  String status;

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

  final Map _conversationsByToken = {};
  final Map _messagesByKey = {};
  final List _contactRequests = [];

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
    List memberIds = const [],
  }) {
    final tKey = _tokenKey(token);
    final rawList = _conversationsByToken[tKey];
    final List list = rawList is List ? rawList : [];
    _conversationsByToken[tKey] = list;

    int foundIdx = -1;
    for (int i = 0; i < list.length; i++) {
      final c = list[i];
      if (c is Map) {
        final target = c['targetUser'];
        final id = target is Map ? (target['_id']?.toString() ?? '') : '';
        if (id == targetUserId) {
          foundIdx = i;
          break;
        }
      }
    }

    final prevLast = foundIdx != -1 && list[foundIdx] is Map
        ? (list[foundIdx]['lastMessage']?.toString() ?? '')
        : '';

    final entry = {
      'isGroup': isGroup,
      'memberIds': memberIds,
      'targetUser': {
        '_id': targetUserId,
        'name': targetUserName,
        'username': targetUsername,
      },
      'lastMessage': lastMessage ?? prevLast,
      'unreadCount': unreadCount,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (foundIdx != -1) {
      list[foundIdx] = entry;
    } else {
      list.insert(0, entry);
    }
    notifyListeners();
  }

  List getConversations(String? token) {
    final raw = _conversationsByToken[_tokenKey(token)];
    return raw is List ? List.from(raw) : [];
  }

  void appendMessage({
    required String? token,
    required String targetUserId,
    required String targetUserName,
    required String targetUsername,
    required Map message,
    int unreadCount = 0,
  }) {
    final key = _convKey(token, targetUserId);
    final rawMsgs = _messagesByKey[key];
    final List msgs = rawMsgs is List ? rawMsgs : [];
    _messagesByKey[key] = msgs;

    final text = message['text']?.toString() ?? '';
    final createdAt = message['createdAt']?.toString() ?? '';
    final alreadyExists = msgs.any(
          (m) =>
      m is Map &&
          (m['text']?.toString() ?? '') == text &&
          (m['createdAt']?.toString() ?? '') == createdAt &&
          text.isNotEmpty,
    );
    if (!alreadyExists) {
      msgs.add(Map.from(message));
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

  List getMessages(String? token, String targetUserId) {
    final raw = _messagesByKey[_convKey(token, targetUserId)];
    return raw is List ? List.from(raw) : [];
  }

  void sendContactRequest({
    required String fromUserId,
    required String fromUserName,
    required String fromUsername,
    required String toUserId,
  }) {
    final exists = _contactRequests.any(
          (r) =>
      r is SavedContactRequest &&
          r.fromUserId == fromUserId &&
          r.toUserId == toUserId &&
          r.status == 'pending',
    );
    if (exists) return;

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
    final result = <SavedContactRequest>[];
    for (final r in _contactRequests) {
      if (r is SavedContactRequest && r.status == 'pending') {
        if (userId.isEmpty || r.toUserId == userId) {
          result.add(r);
        }
      }
    }
    return result;
  }

  void respondToRequest(String requestId, {required bool accept}) {
    for (final r in _contactRequests) {
      if (r is SavedContactRequest && r.requestId == requestId) {
        r.status = accept ? 'accepted' : 'denied';
        notifyListeners();
        break;
      }
    }
  }
}