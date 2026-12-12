import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/router/app_router.dart';
import '../../profile/providers/meetly_user_provider.dart';

class MeetlyProfileSetupScreen extends ConsumerStatefulWidget {
  const MeetlyProfileSetupScreen({super.key});

  @override
  ConsumerState<MeetlyProfileSetupScreen> createState() =>
      _MeetlyProfileSetupScreenState();
}

class _MeetlyProfileSetupScreenState
    extends ConsumerState<MeetlyProfileSetupScreen> {
  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _dobController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;

  late String _gender;
  late String _interestedIn;
  late List<String> _selectedInterests;
  late List<String> _photos;
  bool _isSaving = false;

  final List<String> _availableInterests = const [
    'Movies',
    'Coffee',
    'Trekking',
    'Music',
    'Cooking',
    'Travel',
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(meetlyUserProvider);
    _nameController = TextEditingController(text: user.firstName);
    _dobController = TextEditingController(text: user.dateOfBirth);
    _cityController = TextEditingController(text: user.city);
    _bioController = TextEditingController(text: user.bio);
    _gender = user.gender;
    _interestedIn = user.interestedIn;
    _selectedInterests = List<String>.from(user.interests);
    _photos = List<String>.from(user.photos);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotoFromGallery({int? replaceIndex}) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (picked == null) return;

      setState(() {
        if (replaceIndex != null && replaceIndex < _photos.length) {
          _photos[replaceIndex] = picked.path;
        } else if (_photos.length < 6) {
          _photos.add(picked.path);
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open gallery: $e')),
      );
    }
  }

  void _removePhoto(int index) {
    if (_photos.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keep at least 1 profile photo.')),
      );
      return;
    }
    setState(() => _photos.removeAt(index));
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final maxDate = DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 3, 14),
      firstDate: DateTime(1950),
      lastDate: maxDate,
    );
    if (picked == null) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    final yyyy = picked.year.toString();
    setState(() {
      _dobController.text = '$dd / $mm / $yyyy';
    });
  }

  Future<void> _saveAndContinue() async {
    final name = _nameController.text.trim();
    final dob = _dobController.text.trim();
    final city = _cityController.text.trim();
    final bio = _bioController.text.trim();

    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('First name must be at least 2 characters.')),
      );
      return;
    }
    if (dob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(meetlyUserProvider.notifier).submitOnboarding(
            firstName: name,
            dateOfBirth: dob,
            gender: _gender,
            interestedIn: _interestedIn,
            bio: bio,
            city: city,
            photos: _photos,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile & photos saved!')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRouter.home);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditingExisting = context.canPop();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // Progress header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditingExisting ? 'Edit Profile' : 'Step 2 of 4',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _muted,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => isEditingExisting
                            ? context.pop()
                            : context.go(AppRouter.home),
                        child: Text(
                          isEditingExisting ? 'Cancel' : 'Profile · Skip',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _coral,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 0.5,
                      minHeight: 4,
                      backgroundColor: Color(0xFFE7E0D7),
                      valueColor: AlwaysStoppedAnimation<Color>(_coral),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Show us who you are',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Photos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Add 2 to 6. Tap + to choose from your gallery.',
                      style: TextStyle(fontSize: 13, color: _muted),
                    ),
                    const SizedBox(height: 12),

                    // 6 photo slots
                    GridView.builder(
                      itemCount: 6,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.78,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        if (index < _photos.length) {
                          final path = _photos[index];
                          final isMain = index == 0;
                          final isLocalGalleryPhoto =
                              !path.startsWith('assets/');
                          return _PhotoSlot(
                            imagePath: path,
                            badge: isMain
                                ? 'Main'
                                : (isLocalGalleryPhoto ? 'New' : null),
                            lightBadge: !isMain && isLocalGalleryPhoto,
                            onTap: () =>
                                _pickPhotoFromGallery(replaceIndex: index),
                            onRemove: () => _removePhoto(index),
                          );
                        }
                        return _EmptyPhotoSlot(
                          onTap: () => _pickPhotoFromGallery(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // First name & DOB
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledField(
                            label: 'First name',
                            hintText: 'Enter name',
                            controller: _nameController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LabeledField(
                            label: 'Date of birth',
                            hintText: 'DD / MM / YYYY',
                            controller: _dobController,
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: _muted,
                            ),
                            onSuffixTap: _pickDateOfBirth,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _LabeledField(
                      label: 'City / Area',
                      hintText: 'e.g. Indiranagar',
                      controller: _cityController,
                    ),
                    const SizedBox(height: 18),

                    // I am
                    const Text(
                      'I am',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Woman', 'Man', 'More options'].map((opt) {
                        return _ChoicePill(
                          label: opt,
                          selected: _gender == opt,
                          onTap: () => setState(() => _gender = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Interested in
                    const Text(
                      'Interested in',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Women', 'Men', 'Everyone'].map((opt) {
                        return _ChoicePill(
                          label: opt,
                          selected: _interestedIn == opt,
                          onTap: () => setState(() => _interestedIn = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Bio
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bio',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _bioController,
                          builder: (_, val, _) => Text(
                            '${val.text.length} / 300',
                            style: const TextStyle(fontSize: 12, color: _muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bioController,
                      maxLines: 3,
                      maxLength: 300,
                      cursorColor: _coral,
                      style: const TextStyle(
                        fontSize: 15,
                        color: _ink,
                        height: 1.4,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2DBD2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2DBD2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Interests
                    const Text(
                      'Interests',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableInterests.map((interest) {
                        final selected = _selectedInterests.contains(interest);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedInterests.remove(interest);
                              } else {
                                _selectedInterests.add(interest);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFFCE8E4)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFF5C2B8)
                                    : const Color(0xFFE2DBD2),
                              ),
                            ),
                            child: Text(
                              interest,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? _coral : _ink,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _coral,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isSaving ? null : _saveAndContinue,
                        child: _isSaving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                isEditingExisting ? 'Save changes' : 'Continue',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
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

class _PhotoSlot extends StatelessWidget {
  final String imagePath;
  final String? badge;
  final bool lightBadge;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _PhotoSlot({
    required this.imagePath,
    this.badge,
    this.lightBadge = false,
    required this.onTap,
    required this.onRemove,
  });

  Widget _buildImage() {
    if (imagePath.startsWith('assets/')) {
      return Image.asset(imagePath, fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://') ||
        kIsWeb) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Color(0xFF5D5968),
          ),
        ),
      );
    }
    return Image.file(File(imagePath), fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0xFFEFE8DF),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildImage(),
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (badge != null)
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: lightBadge ? Colors.white : const Color(0xFF1B1724),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: lightBadge
                          ? const Color(0xFF1B1724)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPhotoSlot extends StatelessWidget {
  final VoidCallback onTap;

  const _EmptyPhotoSlot({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9D2C8)),
        ),
        child: const Center(
          child: Icon(Icons.add, color: Color(0xFF5D5968)),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController controller;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixTap;

  const _LabeledField({
    required this.label,
    required this.controller,
    this.hintText,
    this.suffixIcon,
    this.onSuffixTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B1724),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          cursorColor: const Color(0xFFD9381E),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1B1724),
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontSize: 14,
              color: Color(0xFF9A94A3),
            ),
            suffixIcon: suffixIcon != null
                ? IconButton(
                    onPressed: onSuffixTap,
                    icon: suffixIcon!,
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFD9381E),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1B1724) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? const Color(0xFF1B1724) : const Color(0xFFE2DBD2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF1B1724),
          ),
        ),
      ),
    );
  }
}
