import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/helper/snack_bar_helper.dart';
import '../../../core/router/app_router.dart';
import '../../meetly_auth/providers/meetly_auth_provider.dart';
import '../providers/meetly_user_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  Future<void> _refreshProfile(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(meetlyUserProvider.notifier).loadProfile();
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.error(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(meetlyUserProvider);
    final isLoading = ref.watch(profileLoadingProvider);

    return RefreshIndicator(
      color: _coral,
      backgroundColor: Colors.white,
      onRefresh: () => _refreshProfile(context, ref),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoading && user.id.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: _coral,
                  backgroundColor: Color(0xFFE7E0D7),
                ),
              ),
          Row(
            children: [
              const Text(
                'Profile',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE6DFD6)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3C64F),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'C',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF5E3A00),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${user.credits} credits',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Dummy User Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFECE5DC)),
            ),
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: user.avatarGradient,
                    ),
                  ),
                  child: ClipOval(
                    child: user.avatarAsset.isEmpty
                        ? const Icon(
                            Icons.person_outline_rounded,
                            size: 40,
                            color: Colors.white,
                          )
                        : (user.avatarAsset.startsWith('assets/')
                            ? Image.asset(user.avatarAsset, fit: BoxFit.cover)
                            : (user.avatarAsset.startsWith('http://') ||
                                    user.avatarAsset.startsWith('https://') ||
                                    kIsWeb
                                ? Image.network(
                                    user.avatarAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.person_outline_rounded,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  )
                                : Image.file(
                                    File(user.avatarAsset),
                                    fit: BoxFit.cover,
                                  ))),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      user.firstName.isEmpty
                          ? 'Your Profile'
                          : '${user.firstName}, ${user.age}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    if (user.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF2EA3F2),
                        size: 20,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.city.isEmpty && user.phone.isEmpty
                      ? 'Complete your profile details'
                      : '${user.city} · ${user.phone}',
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
                const SizedBox(height: 12),
                Text(
                  user.bio.isEmpty ? 'No bio added yet.' : user.bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: user.interests.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE8E4),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _coral,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          _ProfileActionTile(
            icon: Icons.edit_outlined,
            title: 'Edit profile details',
            subtitle: 'Photos, bio, city & preferences',
            onTap: () => context.push(AppRouter.meetlyProfileSetup),
          ),
          const SizedBox(height: 10),
          _ProfileActionTile(
            icon: Icons.interests_outlined,
            title: 'Interests & hobbies',
            subtitle: 'Select interests, activity style & visibility',
            onTap: () => context.push(AppRouter.interestsSetup),
          ),
          const SizedBox(height: 10),
          _ProfileActionTile(
            icon: Icons.monetization_on_outlined,
            title: 'Buy credits',
            subtitle: 'Choose 25, 50, or 100 credits',
            onTap: () => context.push(AppRouter.buyCredits),
          ),
          const SizedBox(height: 10),
          _ProfileActionTile(
            icon: Icons.logout_rounded,
            title: 'Log out',
            subtitle: 'Return to Welcome screen',
            isDestructive: true,
            onTap: () async {
              await ref.read(meetlyAuthProvider.notifier).logout();
              if (context.mounted) {
                context.go(AppRouter.meetlyWelcome);
              }
            },
          ),
        ],
      ),
    ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isDestructive ? const Color(0xFFD9381E) : const Color(0xFF1B1724);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECE5DC)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF5D5968),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF5D5968),
            ),
          ],
        ),
      ),
    );
  }
}
