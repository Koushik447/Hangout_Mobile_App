import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/appConfig.dart';
import '../../../core/router/app_router.dart';
import '../../home/providers/home_tab_provider.dart';
import '../../profile/providers/meetly_user_provider.dart';
import '../models/discover_profile_model.dart';
import '../providers/discover_provider.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoverState = ref.watch(discoverProvider);
    final user = ref.watch(meetlyUserProvider);
    final profile = discoverState.currentProfile;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        children: [
          // Top Header: meetly + Credits Pill + Filter
          Row(
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: const BoxDecoration(
                  color: _coral,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'meetly',
                style: TextStyle(
                  fontSize: 22,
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
                      '${user.credits}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Discovery filters coming with API!'),
                    ),
                  );
                },
                icon: const Icon(Icons.tune_rounded, color: _ink),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Main Profile Card
          Expanded(
            child: profile == null
                ? _EmptyDeckCard(
                    onReload: () =>
                        ref.read(discoverProvider.notifier).resetDeck(),
                  )
                : _ProfileCard(
                    profile: profile,
                    activePhotoIndex: discoverState.activePhotoIndex,
                    onTapPhoto: () =>
                        ref.read(discoverProvider.notifier).nextPhoto(),
                  ),
          ),
          const SizedBox(height: 16),

          // Action buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SmallCircleBtn(
                icon: Icons.undo_rounded,
                onTap: () => ref.read(discoverProvider.notifier).rewind(),
              ),
              const SizedBox(width: 16),
              _LargeCircleBtn(
                icon: Icons.close_rounded,
                bgColor: Colors.white,
                iconColor: _ink,
                hasBorder: true,
                onTap: () =>
                    ref.read(discoverProvider.notifier).swipe(liked: false),
              ),
              const SizedBox(width: 16),
              _LargeCircleBtn(
                icon: Icons.favorite_rounded,
                bgColor: _coral,
                iconColor: Colors.white,
                onTap: () {
                  final matched =
                      ref.read(discoverProvider.notifier).swipe(liked: true);
                  if (matched != null && context.mounted) {
                    context.push(AppRouter.matchCelebration, extra: matched);
                  }
                },
              ),
              const SizedBox(width: 16),
              _SmallCircleBtn(
                icon: Icons.people_outline_rounded,
                onTap: () => ref.read(homeTabProvider.notifier).changeTab(1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${discoverState.swipesLeftInPack} swipes left in this pack · next pack uses 5 credits',
            style: const TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final DiscoverProfileModel profile;
  final int activePhotoIndex;
  final VoidCallback onTapPhoto;

  const _ProfileCard({
    required this.profile,
    required this.activePhotoIndex,
    required this.onTapPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapPhoto,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: profile.cardGradient,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  profile.imageAsset,
                  fit: BoxFit.cover,
                ),
              ),
              // Bottom dark scrim for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.45, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),

            // Top photo progress bars & report button
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: List.generate(profile.photoCount, (index) {
                      return Expanded(
                        child: Container(
                          height: 3,
                          margin: EdgeInsets.only(
                            right: index < profile.photoCount - 1 ? 6 : 0,
                          ),
                          decoration: BoxDecoration(
                            color: index == activePhotoIndex
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.outlined_flag_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),

            // Profile details at bottom
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${profile.name}, ${profile.age}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (profile.isVerified) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF2EA3F2),
                          size: 22,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${profile.city} · ${profile.distanceKm} km away',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile.bio,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: profile.interests.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _EmptyDeckCard extends StatelessWidget {
  final VoidCallback onReload;

  const _EmptyDeckCard({required this.onReload});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6DFD6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.explore_off_outlined,
            size: 48,
            color: Color(0xFF5D5968),
          ),
          const SizedBox(height: 12),
          Text(
            Appconfig.useDummyData
                ? 'You’ve seen everyone nearby'
                : 'No profiles available yet',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B1724),
            ),
          ),
          if (Appconfig.useDummyData) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD9381E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: onReload,
              child: const Text('Reload dummy deck'),
            ),
          ] else ...[
            const SizedBox(height: 6),
            const Text(
              'Connect your backend API to load nearby profiles.',
              style: TextStyle(fontSize: 13, color: Color(0xFF5D5968)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2DBD2)),
        ),
        child: Icon(icon, color: const Color(0xFF5D5968), size: 22),
      ),
    );
  }
}

class _LargeCircleBtn extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final bool hasBorder;
  final VoidCallback onTap;

  const _LargeCircleBtn({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    this.hasBorder = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: hasBorder
              ? Border.all(color: const Color(0xFFE2DBD2))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 30),
      ),
    );
  }
}
