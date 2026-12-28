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
  late final TextEditingController _avatarController;
  late final TextEditingController _bannerController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _usernameController = TextEditingController(text: widget.username);
    _bioController = TextEditingController(text: widget.bio);
    _avatarController = TextEditingController(text: widget.avatarUrl ?? '');
    _bannerController = TextEditingController(text: widget.bannerUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _avatarController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    final username =
    _usernameController.text.trim().replaceAll('@', '').toLowerCase();
    final bio = _bioController.text.trim();
    final avatarUrl = _avatarController.text.trim();
    final bannerUrl = _bannerController.text.trim();

    if (name.isEmpty || username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and username cannot be empty.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    // Return updated values locally (ready to wire to PUT /api/users/me).
    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop({
      'name': name,
      'username': username,
      'bio': bio,
      'avatarUrl': avatarUrl.isNotEmpty ? avatarUrl : null,
      'bannerUrl': bannerUrl.isNotEmpty ? bannerUrl : null,
    });
  }

  @override
  Widget build(BuildContext context) {
    final previewAvatar = _avatarController.text.trim();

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
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppTheme.primaryPurple,
              backgroundImage: previewAvatar.isNotEmpty
                  ? NetworkImage(previewAvatar)
                  : null,
              child: previewAvatar.isEmpty
                  ? Text(
                _nameController.text.trim().isNotEmpty
                    ? _nameController.text.trim()[0].toUpperCase()
                    : 'D',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              )
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          _InputLabel('Display Name'),
          _DarkInputField(
            controller: _nameController,
            hintText: 'Your full name',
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
          const SizedBox(height: 16),
          _InputLabel('Profile Picture URL'),
          _DarkInputField(
            controller: _avatarController,
            hintText: 'https://...',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _InputLabel('Profile Background URL'),
          _DarkInputField(
            controller: _bannerController,
            hintText: 'https://...',
          ),
          const SizedBox(height: 28),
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