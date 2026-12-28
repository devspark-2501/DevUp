import 'package:flutter/material.dart';

enum ChatMetalTheme { purple, red, blue, pink }

class ChatThemePalette {
  final ChatMetalTheme theme;
  final String label;
  final Color myBubble;
  final Color myBubbleSoft;
  final Color otherBubble;
  final Color accent;

  const ChatThemePalette({
    required this.theme,
    required this.label,
    required this.myBubble,
    required this.myBubbleSoft,
    required this.otherBubble,
    required this.accent,
  });

  static const List<ChatThemePalette> presets = [
    ChatThemePalette(
      theme: ChatMetalTheme.purple,
      label: 'Violet Metal',
      myBubble: Color(0xFF7C3AED),
      myBubbleSoft: Color(0xFF4C1D95),
      otherBubble: Color(0xFF231C30),
      accent: Color(0xFFD8C7FF),
    ),
    ChatThemePalette(
      theme: ChatMetalTheme.red,
      label: 'Crimson Metal',
      myBubble: Color(0xFFDC2626),
      myBubbleSoft: Color(0xFF7F1D1D),
      otherBubble: Color(0xFF281A20),
      accent: Color(0xFFFCA5A5),
    ),
    ChatThemePalette(
      theme: ChatMetalTheme.blue,
      label: 'Cobalt Metal',
      myBubble: Color(0xFF2563EB),
      myBubbleSoft: Color(0xFF1E3A8A),
      otherBubble: Color(0xFF1A2234),
      accent: Color(0xFF93C5FD),
    ),
    ChatThemePalette(
      theme: ChatMetalTheme.pink,
      label: 'Rose Metal',
      myBubble: Color(0xFFDB2777),
      myBubbleSoft: Color(0xFF831843),
      otherBubble: Color(0xFF2A1A26),
      accent: Color(0xFFF9A8D4),
    ),
  ];

  static ChatThemePalette fromTheme(ChatMetalTheme? theme) {
    return presets.firstWhere(
          (p) => p.theme == theme,
      orElse: () => presets.first,
    );
  }
}

class ChatOptionsSheet extends StatefulWidget {
  final String targetUserId;
  final String targetUserName;
  final String targetUsername;
  final String? avatarUrl;
  final bool isSavedContact;
  final ChatMetalTheme selectedTheme;
  final ValueChanged<bool> onToggleSaved;
  final ValueChanged<ChatMetalTheme> onSelectTheme;

  const ChatOptionsSheet({
    super.key,
    required this.targetUserId,
    required this.targetUserName,
    required this.targetUsername,
    this.avatarUrl,
    required this.isSavedContact,
    required this.selectedTheme,
    required this.onToggleSaved,
    required this.onSelectTheme,
  });

  @override
  State<ChatOptionsSheet> createState() => _ChatOptionsSheetState();
}

class _ChatOptionsSheetState extends State<ChatOptionsSheet> {
  late bool _saved;
  late ChatMetalTheme _theme;

  @override
  void initState() {
    super.initState();
    _saved = widget.isSavedContact;
    _theme = widget.selectedTheme;
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.targetUserName.trim().isNotEmpty
        ? widget.targetUserName.trim()[0].toUpperCase()
        : 'D';
    final hasAvatar =
        widget.avatarUrl != null && widget.avatarUrl!.trim().isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
            const SizedBox(height: 18),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: ChatThemePalette.fromTheme(_theme).myBubble,
                  backgroundImage:
                  hasAvatar ? NetworkImage(widget.avatarUrl!) : null,
                  child: !hasAvatar
                      ? Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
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
                        widget.targetUserName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${widget.targetUsername}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF231C30),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.bookmark_rounded,
                    color: Color(0xFFD8C7FF),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Save as Important Contact',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Shows up in your Saved contacts sidebar tab',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _saved,
                    activeThumbColor: Colors.white,
                    activeTrackColor: const Color(0xFF7C3AED),
                    inactiveTrackColor: const Color(0xFF14111A),
                    onChanged: (val) {
                      setState(() => _saved = val);
                      widget.onToggleSaved(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Change Chat Metal Theme',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ChatThemePalette.presets.map((palette) {
                final active = palette.theme == _theme;
                return GestureDetector(
                  onTap: () {
                    setState(() => _theme = palette.theme);
                    widget.onSelectTheme(palette.theme);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? palette.myBubbleSoft
                          : const Color(0xFF231C30),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active
                            ? palette.accent
                            : Colors.white.withValues(alpha: 0.1),
                        width: active ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.myBubble,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          palette.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}