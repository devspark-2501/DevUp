import 'dart:async';
import 'dart:convert';
import 'dart:io';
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

  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'fromUserId': fromUserId,
    'fromUserName': fromUserName,
    'fromUsername': fromUsername,
    'toUserId': toUserId,
    'status': status,
  };

  factory SavedContactRequest.fromJson(Map json) => SavedContactRequest(
    requestId: json['requestId']?.toString() ?? '',
    fromUserId: json['fromUserId']?.toString() ?? '',
    fromUserName: json['fromUserName']?.toString() ?? 'Developer',
    fromUsername: json['fromUsername']?.toString() ?? '',
    toUserId: json['toUserId']?.toString() ?? '',
    status: json['status']?.toString() ?? 'pending',
  );
}

class LocalChatStore extends ChangeNotifier {
  static final LocalChatStore instance = LocalChatStore._();
  LocalChatStore._();

  final Map _conversationsByToken = {};
  final Map _messagesByKey = {};
  final List _contactRequests = [];
  bool _loadedFromDisk = false;
  Future<void>? _loadingFuture;

  File _storageFile() {
    return File('${Directory.systemTemp.path}/devup_chat_store_v1.json');
  }

  Future<void> ensureLoaded() async {
    if (_loadedFromDisk) return;
    if (_loadingFuture != null) {
      await _loadingFuture;
      return;
    }
    _loadingFuture = _readFromDisk();
    try {
      await _loadingFuture;
    } finally {
      _loadingFuture = null;
    }
  }

  Future<void> _readFromDisk() async {
    try {
      final file = _storageFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            final rawConvs = decoded['conversations'];
            if (rawConvs is Map) {
              _conversationsByToken.clear();
              rawConvs.forEach((k, v) {
                if (v is List) {
                  final items = [];
                  for (final item in v) {
                    if (item is Map) items.add(Map.from(item));
                  }
                  _conversationsByToken[k.toString()] = items;
                }
              });
            }

            final rawMsgs = decoded['messages'];
            if (rawMsgs is Map) {
              _messagesByKey.clear();
              rawMsgs.forEach((k, v) {
                if (v is List) {
                  final items = [];
                  for (final item in v) {
                    if (item is Map) items.add(Map.from(item));
                  }
                  _messagesByKey[k.toString()] = items;
                }
              });
            }

            final rawReqs = decoded['requests'];
            if (rawReqs is List) {
              _contactRequests.clear();
              for (final r in rawReqs) {
                if (r is Map) {
                  _contactRequests.add(SavedContactRequest.fromJson(r));
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('LocalChatStore read error: $e');
    } finally {
      _loadedFromDisk = true;
      notifyListeners();
    }
  }

  void _saveToDisk() {
    unawaited(_writeToDiskNow());
  }

  Future<void> _writeToDiskNow() async {
    try {
      final serializedConvs = {};
      _conversationsByToken.forEach((k, v) {
        if (v is List) {
          serializedConvs[k.toString()] = v;
        }
      });

      final serializedMsgs = {};
      _messagesByKey.forEach((k, v) {
        if (v is List) {
          serializedMsgs[k.toString()] = v;
        }
      });

      final serializedReqs = [];
      for (final r in _contactRequests) {
        if (r is SavedContactRequest) {
          serializedReqs.add(r.toJson());
        }
      }

      final payload = {
        'conversations': serializedConvs,
        'messages': serializedMsgs,
        'requests': serializedReqs,
      };

      await _storageFile().writeAsString(jsonEncode(payload));
    } catch (e) {
      debugPrint('LocalChatStore write error: $e');
    }
  }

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
    _saveToDisk();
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
    _saveToDisk();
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
        _saveToDisk();
        notifyListeners();
        break;
      }
    }
  }
}