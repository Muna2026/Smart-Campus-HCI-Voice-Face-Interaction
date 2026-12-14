import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileService = ProfileService();
  final _nameController = TextEditingController();
  final _photoUrlController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;
  bool _controllersInitialized = false;
  String? _message;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _initializeControllers(UserProfile profile) {
    if (_controllersInitialized) {
      return;
    }

    _nameController.text = profile.name;
    _photoUrlController.text = profile.photoUrl;
    _controllersInitialized = true;
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final photoUrl = _photoUrlController.text.trim();

    if (name.length < 2) {
      setState(() {
        _errorMessage = 'Name must contain at least 2 characters.';
        _message = null;
      });
      return;
    }

    if (photoUrl.isNotEmpty) {
      final uri = Uri.tryParse(photoUrl);

      if (uri == null || !uri.hasAbsolutePath) {
        setState(() {
          _errorMessage = 'Please enter a valid image URL.';
          _message = null;
        });
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _message = null;
    });

    try {
      await _profileService.updateProfile(
        uid: widget.user.uid,
        name: name,
        photoUrl: photoUrl,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isEditing = false;
        _message = 'Profile updated successfully.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'Unable to update your profile.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _initials(UserProfile profile) {
    final name = profile.name.trim();

    if (name.isEmpty) {
      return '?';
    }

    final parts = name.split(RegExp(r'\s+'));
    final first = parts.first[0].toUpperCase();

    if (parts.length == 1) {
      return first;
    }

    return '$first${parts.last[0].toUpperCase()}';
  }

  Widget _profileAvatar(UserProfile profile) {
    final initials = _initials(profile);

    Widget initialsAvatar() {
      return CircleAvatar(
        radius: 48,
        child: Text(
          initials,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
      );
    }

    if (profile.photoUrl.trim().isEmpty) {
      return initialsAvatar();
    }

    return CircleAvatar(
      radius: 48,
      child: ClipOval(
        child: Image.network(
          profile.photoUrl,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return initialsAvatar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _profileService.watchProfile(widget.user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final profile = snapshot.data;

        if (profile == null) {
          return const Center(child: Text('Profile data is not available.'));
        }

        _initializeControllers(profile);

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: _profileAvatar(profile)),
            const SizedBox(height: 16),
            Center(
              child: Text(
                profile.name.isEmpty ? 'Student' : profile.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: Text(profile.email, textAlign: TextAlign.center)),
            const SizedBox(height: 28),
            if (_isEditing) ...[
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _photoUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Profile image URL',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save changes'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSaving
                    ? null
                    : () {
                        setState(() {
                          _isEditing = false;
                          _errorMessage = null;
                          _message = null;
                        });
                      },
                child: const Text('Cancel'),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                    _message = null;
                    _errorMessage = null;
                  });
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit profile'),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(
                _message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 28),
            Card(
              child: SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text(
                  'Save your theme preference on this device.',
                ),
                value: widget.isDarkMode,
                onChanged: widget.onThemeChanged,
                secondary: const Icon(Icons.dark_mode_outlined),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        );
      },
    );
  }
}
