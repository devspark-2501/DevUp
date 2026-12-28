import 'package:flutter/material.dart';
import '../../home/models/snap_story.dart';

class SnapViewerScreen extends StatelessWidget {
  final SnapStory snap;

  const SnapViewerScreen({
    super.key,
    required this.snap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = snap.authorName.trim().isNotEmpty
        ? snap.authorName.trim()[0].toUpperCase()
        : 'D';

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: snap.canvasColor),
            if (snap.imageBytes != null)
              Image.memory(
                snap.imageBytes!,
                fit: BoxFit.cover,
              ),
            if (snap.caption.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      snap.caption,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: snap.textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFF7C3AED),
                      backgroundImage: snap.imageProvider,
                      child: snap.imageBytes == null
                          ? Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            snap.authorName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          if (snap.authorHandle.isNotEmpty)
                            Text(
                              '@${snap.authorHandle}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}