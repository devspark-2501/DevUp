class DevPost {
  final String id;
  final String authorName;
  final String? authorHandle;
  final String text;
  final List<String> imagePaths;
  final DateTime createdAt;

  const DevPost({
    required this.id,
    required this.authorName,
    this.authorHandle,
    required this.text,
    this.imagePaths = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'authorHandle': authorHandle,
    'text': text,
    'imagePaths': imagePaths,
    'createdAt': createdAt.toIso8601String(),
  };

  factory DevPost.fromJson(Map<String, dynamic> json) {
    final rawImages = json['imagePaths'];
    final paths = <String>[];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item != null && item.toString().trim().isNotEmpty) {
          paths.add(item.toString().trim());
        }
      }
    }

    return DevPost(
      id: json['id']?.toString() ?? '',
      authorName: json['authorName']?.toString() ?? 'Developer',
      authorHandle: json['authorHandle']?.toString(),
      text: json['text']?.toString() ?? '',
      imagePaths: paths,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}