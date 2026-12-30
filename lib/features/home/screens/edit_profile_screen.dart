import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final String name;
  final String username;
  final String bio;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? token;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.username,
    required this.bio,
    this.avatarUrl,
    this.bannerUrl,
    this.token,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;

  Uint8List? _pickedAvatarBytes;
  String? _pickedAvatarName;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _usernameController = TextEditingController(text: widget.username);
    _bioController = TextEditingController(text: widget.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      Uint8List? bytes = file.bytes;
      if (bytes == null && file.path != null && file.path!.isNotEmpty) {
        bytes = await File(file.path!).readAsBytes();
      }
      if (!mounted || bytes == null) return;

      setState(() {
        _pickedAvatarBytes = bytes;
        _pickedAvatarName = file.name;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open desktop gallery.')),
      );
    }
  }

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    final username =
    _usernameController.text.trim().replaceAll('@', '').toLowerCase();
    final bio = _bioController.text.trim();

    if (name.isEmpty || username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and username cannot be empty.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    String? resolvedAvatar = widget.avatarUrl;
    if (_pickedAvatarBytes != null) {
      final ext = (_pickedAvatarName ?? 'png').split('.').last.toLowerCase();
      final mime = ext == 'jpg' || ext == 'jpeg' ? 'image/jpeg' : 'image/png';
      resolvedAvatar = 'data:$mime;base64,${base64Encode(_pickedAvatarBytes!)}';
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop({
      'name': name,
      'username': username,
      'bio': bio,
      'avatarUrl': resolvedAvatar,
    });
  }

  ImageProvider? _avatarImage() {
    if (_pickedAvatarBytes != null) {
      return MemoryImage(_pickedAvatarBytes!);
    }
    final existing = widget.avatarUrl?.trim() ?? '';
    if (existing.startsWith('data:image')) {
      final base64Part = existing.split(',').last;
      try {
        return MemoryImage(base64Decode(base64Part));
      } catch (_) {
        return null;
      }
    }
    if (existing.isNotEmpty) {
      return NetworkImage(existing);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final avatarProvider = _avatarImage();
    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()[0].toUpperCase()
        : 'D';

    return Scaffold(
      backgroundColor: const Color(0xFF0E0B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0B14),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveChanges,
            child: _isSaving
                ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primaryPurple,
              ),
            )
                : const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFFD8C7FF),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickProfilePhoto,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: AppTheme.primaryPurple,
                        backgroundImage: avatarProvider,
                        child: avatarProvider == null
                            ? Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                            : null,
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1929),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(
                          Icons.photo_library_rounded,
                          size: 16,
                          color: Color(0xFFD8C7FF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: _pickProfilePhoto,
                  icon: const Icon(Icons.folder_open_rounded, size: 18),
                  label: Text(
                    _pickedAvatarName != null
                        ? 'Change photo ($_pickedAvatarName)'
                        : 'Choose from gallery',
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFD8C7FF),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InputLabel('Display Name'),
          _DarkInputField(
            controller: _nameController,
            hintText: 'Your full name',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _InputLabel('Username'),
          _DarkInputField(
            controller: _usernameController,
            hintText: 'username',
            prefixText: '@',
          ),
          const SizedBox(height: 16),
          _InputLabel('Bio'),
          _DarkInputField(
            controller: _bioController,
            hintText: 'Tell developers what you build...',
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _isSaving ? null : _saveChanges,
              child: const Text(
                'Save Changes',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String label;
  const _InputLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DarkInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? prefixText;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _DarkInputField({
    required this.controller,
    required this.hintText,
    this.prefixText,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 14.5),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF71717A)),
        prefixText: prefixText,
        prefixStyle: const TextStyle(
          color: Color(0xFFD8C7FF),
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFF18141F),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppTheme.primaryPurple,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}