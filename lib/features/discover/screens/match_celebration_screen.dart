import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../home/providers/home_tab_provider.dart';
import '../../profile/providers/meetly_user_provider.dart';
import '../models/discover_profile_model.dart';

class MatchCelebrationScreen extends ConsumerWidget {
  final DiscoverProfileModel matchedProfile;

  const MatchCelebrationScreen({
    super.key,
    required this.matchedProfile,
  });

  static const Color _bg = Color(0xFF1A1625);
  static const Color _coral = Color(0xFFD9381E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(meetlyUserProvider);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                'NEW MATCH',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: Color(0xFFF3C64F),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'It’s a\nmatch',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  height: 1.08,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 36),

              // Overlapping circles with heart badge
              SizedBox(
                height: 160,
                width: 270,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 10,
                      child: _MatchCircle(
                        imageAsset: user.avatarAsset,
                        colors: user.avatarGradient,
                      ),
                    ),
                    Positioned(
                      right: 10,
                      child: _MatchCircle(
                        imageAsset: matchedProfile.imageAsset,
                        colors: matchedProfile.cardGradient,
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _coral,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              Text(
                'You and ${matchedProfile.name} liked each other.\nSay something before the moment passes.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: Color(0xFFD5D1DE),
                ),
              ),

              const Spacer(),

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
                  onPressed: () {
                    ref.read(meetlyUserProvider.notifier).spendCredits(5);
                    ref.read(homeTabProvider.notifier).changeTab(2);
                    context.pop();
                  },
                  child: const Text(
                    'Say hello',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Starting a chat uses 5 credits. Replying is free.',
                style: TextStyle(fontSize: 12, color: Color(0xFF9C96AB)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF474158)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Keep swiping',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchCircle extends StatelessWidget {
  final String imageAsset;
  final List<Color> colors;

  const _MatchCircle({required this.imageAsset, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 136,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: ClipOval(
        child: imageAsset.startsWith('assets/')
            ? Image.asset(imageAsset, fit: BoxFit.cover)
            : (kIsWeb
                ? Image.network(imageAsset, fit: BoxFit.cover)
                : Image.file(File(imageAsset), fit: BoxFit.cover)),
      ),
    );
  }
}
