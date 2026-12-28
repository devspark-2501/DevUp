import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';
import 'chat_options_sheet.dart';

class ChatScreen extends StatefulWidget {
  final String token;
  final String targetUserId;
  final String targetUserName;
  final String targetUsername;
  final String? targetAvatarUrl;
  final bool initialSaved;
  final ChatMetalTheme initialTheme;
  final void Function(String userId, bool saved)? onSavedChanged;
  final void Function(String userId, ChatMetalTheme theme)? onThemeChanged;

  const ChatScreen({
    super.key,
    required this.token,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUsername,
    this.targetAvatarUrl,
    this.initialSaved = false,
    this.initialTheme = ChatMetalTheme.purple,
    this.onSavedChanged,
    this.onThemeChanged,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  io.Socket? _socket;
  String? _conversationId;
  String? _myUserId;
  final List _messages = [];
  final Set<int> _revealedTimelines = {};
  bool _isLoading = true;
  late bool _isSavedContact;
  late ChatMetalTheme _selectedTheme;

  @override
  void initState() {
    super.initState();
    _isSavedContact = widget.initialSaved;
    _selectedTheme = widget.initialTheme;
    _myUserId = _extractUserIdFromJwt(widget.token);
    _initChat();
  }

  @override
  void dispose() {
    _socket?.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String? _extractUserIdFromJwt(String token) {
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

  Future<void> _initChat() async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/chats/open'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({'targetUserId': widget.targetUserId}),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        _conversationId = data['conversationId']?.toString();
        final rawMessages = data['messages'] as List<dynamic>? ?? [];
        setState(() {
          _messages
            ..clear()
            ..addAll(
              rawMessages.map((m) => Map<String, dynamic>.from(m as Map)),
            );
          _isLoading = false;
        });
        _connectSocket();
        _emitMarkSeen();
        _scrollToBottom();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _emitMarkSeen() {
    if (_socket != null && _conversationId != null) {
      _socket!.emit('mark_seen', {'conversationId': _conversationId});
    }
  }

  void _connectSocket() {
    final socketUrl = ApiConstants.baseUrl.replaceAll('/api', '');
    _socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': widget.token})
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      if (_conversationId != null) {
        _socket!.emit('join_conversation', _conversationId);
        _socket!.emit('mark_seen', {'conversationId': _conversationId});
      }
    });

    _socket!.on('new_message', (data) {
      if (!mounted || data is! Map) return;
      final map = Map<String, dynamic>.from(data);
      setState(() {
        _messages.add(map);
      });
      if (map['senderId']?.toString() != _myUserId) {
        _emitMarkSeen();
      }
      _scrollToBottom();
    });

    _socket!.on('messages_seen', (data) {
      if (!mounted || data is! Map) return;
      final readerId = data['readerId']?.toString();
      if (readerId == null || readerId == _myUserId) return;
      setState(() {
        for (final msg in _messages) {
          if (msg is Map && msg['senderId']?.toString() == _myUserId) {
            msg['seen'] = true;
          }
        }
      });
    });

    _socket!.connect();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || _conversationId == null || _socket == null) return;

    _socket!.emit('send_message', {
      'conversationId': _conversationId,
      'text': text,
    });
    _controller.clear();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  DateTime? _parseTimestamp(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString())?.toLocal();
  }

  String _formatFullTimeline(DateTime? dt) {
    if (dt == null) return 'Time unavailable';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} • $hour12:$minute $period';
  }

  void _openUserChatOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF18141F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ChatOptionsSheet(
        targetUserId: widget.targetUserId,
        targetUserName: widget.targetUserName,
        targetUsername: widget.targetUsername,
        avatarUrl: widget.targetAvatarUrl,
        isSavedContact: _isSavedContact,
        selectedTheme: _selectedTheme,
        onToggleSaved: (saved) {
          setState(() => _isSavedContact = saved);
          widget.onSavedChanged?.call(widget.targetUserId, saved);
        },
        onSelectTheme: (theme) {
          setState(() => _selectedTheme = theme);
          widget.onThemeChanged?.call(widget.targetUserId, theme);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemePalette.fromTheme(_selectedTheme);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF18141F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openUserChatOptions,
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: palette.myBubble,
                child: Text(
                  widget.targetUserName.isNotEmpty
                      ? widget.targetUserName[0].toUpperCase()
                      : 'D',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            widget.targetUserName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 16,
                          color: Color(0xFFA1A1AA),
                        ),
                      ],
                    ),
                    Text(
                      '@${widget.targetUsername}',
                      style: TextStyle(fontSize: 11.5, color: palette.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(
              child: CircularProgressIndicator(
                color: palette.myBubble,
              ),
            )
                : _messages.isEmpty
                ? const Center(
              child: Text(
                'Say hi to start the conversation.',
                style: TextStyle(color: Color(0xFFA1A1AA)),
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index] is Map
                    ? _messages[index] as Map
                    : const {};
                final isMe =
                    msg['senderId']?.toString() == _myUserId;
                final dt = _parseTimestamp(msg['createdAt']);
                final prevDt = index > 0
                    ? _parseTimestamp(
                  (_messages[index - 1] as Map)['createdAt'],
                )
                    : null;

                final show48hBanner = dt != null &&
                    prevDt != null &&
                    dt.difference(prevDt).inHours >= 48;

                final isSeen = msg['seen'] == true;
                final showTimeline =
                _revealedTimelines.contains(index);

                return Column(
                  crossAxisAlignment: isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (show48hBanner)
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F1929),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white
                                  .withValues(alpha: 0.1),
                            ),
                          ),
                          child: Text(
                            _formatFullTimeline(dt),
                            style: TextStyle(
                              color:
                              Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        final vx = details.primaryVelocity ?? 0;
                        if (vx < -120) {
                          setState(() {
                            if (showTimeline) {
                              _revealedTimelines.remove(index);
                            } else {
                              _revealedTimelines.add(index);
                            }
                          });
                        }
                      },
                      child: Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: const BoxConstraints(
                            maxWidth: 280,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? palette.myBubble
                                : palette.otherBubble,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isMe
                                  ? Colors.white
                                  .withValues(alpha: 0.14)
                                  : Colors.white
                                  .withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            msg['text']?.toString() ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (showTimeline)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          _formatFullTimeline(dt),
                          style: TextStyle(
                            color: palette.accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (isMe)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: 8,
                          right: 4,
                        ),
                        child: Text(
                          isSeen ? 'Seen' : 'Sent',
                          style: TextStyle(
                            color: isSeen
                                ? palette.accent
                                : const Color(0xFF8E8E93),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 6),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Message @${widget.targetUsername}...',
                        hintStyle: const TextStyle(color: Color(0xFF8E8E93)),
                        filled: true,
                        fillColor: const Color(0xFF1F1929),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: palette.myBubble,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}