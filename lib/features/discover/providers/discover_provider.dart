import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/discover_profile_model.dart';
import '../repo/discover_repo.dart';

class DiscoverState {
  final List<DiscoverProfileModel> profiles;
  final int currentIndex;
  final int swipesLeftInPack;
  final int activePhotoIndex;

  const DiscoverState({
    required this.profiles,
    this.currentIndex = 0,
    this.swipesLeftInPack = 7,
    this.activePhotoIndex = 0,
  });

  DiscoverProfileModel? get currentProfile {
    if (currentIndex >= profiles.length) return null;
    return profiles[currentIndex];
  }

  DiscoverState copyWith({
    List<DiscoverProfileModel>? profiles,
    int? currentIndex,
    int? swipesLeftInPack,
    int? activePhotoIndex,
  }) {
    return DiscoverState(
      profiles: profiles ?? this.profiles,
      currentIndex: currentIndex ?? this.currentIndex,
      swipesLeftInPack: swipesLeftInPack ?? this.swipesLeftInPack,
      activePhotoIndex: activePhotoIndex ?? this.activePhotoIndex,
    );
  }
}

final discoverRepoProvider = Provider<DiscoverRepo>((ref) => DiscoverRepo());

final discoverProvider =
    StateNotifierProvider<DiscoverNotifier, DiscoverState>((ref) {
  final repo = ref.read(discoverRepoProvider);
  return DiscoverNotifier(repo.getDummyProfiles());
});

class DiscoverNotifier extends StateNotifier<DiscoverState> {
  DiscoverNotifier(List<DiscoverProfileModel> initial)
      : super(DiscoverState(profiles: initial));

  void nextPhoto() {
    final profile = state.currentProfile;
    if (profile == null) return;
    state = state.copyWith(
      activePhotoIndex: (state.activePhotoIndex + 1) % profile.photoCount,
    );
  }

  DiscoverProfileModel? swipe({required bool liked}) {
    final current = state.currentProfile;
    if (current == null) return null;
    final nextSwipes =
        state.swipesLeftInPack > 0 ? state.swipesLeftInPack - 1 : 0;
    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      swipesLeftInPack: nextSwipes,
      activePhotoIndex: 0,
    );
    return (liked && current.willMatch) ? current : null;
  }

  void rewind() {
    if (state.currentIndex <= 0) return;
    state = state.copyWith(
      currentIndex: state.currentIndex - 1,
      activePhotoIndex: 0,
    );
  }

  void resetDeck() {
    state = state.copyWith(
      currentIndex: 0,
      swipesLeftInPack: 7,
      activePhotoIndex: 0,
    );
  }
}
