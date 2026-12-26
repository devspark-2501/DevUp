import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_theme.dart';

class ChatScreen extends StatefulWidget {
  final String token;
  final String targetUserId;
  final String targetUserName;
  final String targetUsername;

  const ChatScreen({
    super.key,
    required this.token,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUsername,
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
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
          _messages.addAll(
            rawMessages.map((m) => Map<String, dynamic>.from(m as Map)),
          );
          _isLoading = false;
        });
        _connectSocket();
        _scrollToBottom();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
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
      }
    });

    _socket!.on('new_message', (data) {
      if (!mounted || data is! Map) return;
      setState(() {
        _messages.add(Map<String, dynamic>.from(data));
      });
      _scrollToBottom();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF18141F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.targetUserName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              '@${widget.targetUsername}',
              style: const TextStyle(fontSize: 12, color: Color(0xFFD8C7FF)),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryPurple,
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
                final msg = _messages[index];
                final isMe =
                    msg['senderId']?.toString() == _myUserId;
                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppTheme.primaryPurple
                          : const Color(0xFF231C30),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      msg['text']?.toString() ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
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
                    backgroundColor: AppTheme.primaryPurple,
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