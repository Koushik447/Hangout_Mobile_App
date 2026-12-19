import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/config/appConfig.dart';
import '../models/meetly_user_model.dart';
import '../repo/profile_repo.dart';

final profileLoadingProvider = StateProvider<bool>((ref) => false);

final meetlyUserProvider =
    StateNotifierProvider<MeetlyUserNotifier, MeetlyUserModel>(
  (ref) => MeetlyUserNotifier(ref),
);

class MeetlyUserNotifier extends StateNotifier<MeetlyUserModel> {
  final Ref _ref;

  MeetlyUserNotifier(this._ref)
      : super(
          Appconfig.useDummyData
              ? MeetlyUserModel.dummy()
              : MeetlyUserModel.empty(),
        );

  Future<MeetlyUserModel> loadProfile() async {
    _ref.read(profileLoadingProvider.notifier).state = true;
    try {
      final profile = await _ref.read(profileRepoProvider).fetchCurrentUser();
      state = profile;
      return profile;
    } finally {
      _ref.read(profileLoadingProvider.notifier).state = false;
    }
  }

  /// Step 2 One-Shot Onboarding:
  /// 1. Uploads any local gallery photos via presigned URL + PUT.
  /// 2. Submits profile, city/location, and photos via `PATCH /profiles/me`.
  Future<void> submitOnboarding({
    required String firstName,
    required String dateOfBirth,
    required String gender,
    required String interestedIn,
    required String bio,
    required String city,
    required List<String> photos,
  }) async {
    if (Appconfig.useDummyData) {
      updateProfile(
        firstName: firstName,
        dateOfBirth: dateOfBirth,
        gender: gender,
        interestedIn: interestedIn,
        bio: bio,
        city: city,
        photos: photos,
      );
      return;
    }

    final repo = _ref.read(profileRepoProvider);
    final existingByUrl = {
      for (final p in state.uploadedPhotos) p.url: p,
    };

    final uploadedItems = <MeetlyPhotoItem>[];
    for (int i = 0; i < photos.length; i++) {
      final pathOrUrl = photos[i];
      if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
        final existing = existingByUrl[pathOrUrl];
        uploadedItems.add(
          MeetlyPhotoItem(
            photoId: existing?.photoId ?? 'existing_$i',
            url: pathOrUrl,
            thumbnailUrl: existing?.thumbnailUrl ?? pathOrUrl,
            order: i,
          ),
        );
      } else if (!pathOrUrl.startsWith('assets/')) {
        final uploaded = await repo.uploadPhoto(
          localPath: pathOrUrl,
          order: i,
        );
        uploadedItems.add(uploaded);
      }
    }

    final updated = await repo.submitProfileOnboarding(
      displayName: firstName,
      dateOfBirthUi: dateOfBirth,
      genderUi: gender,
      interestedInUi: interestedIn,
      bio: bio,
      city: city,
      photos: uploadedItems,
    );

    state = updated.copyWith(
      phone: updated.phone.isEmpty ? state.phone : updated.phone,
      credits: updated.credits == 0 ? state.credits : updated.credits,
    );
  }

  void updateProfile({
    String? firstName,
    String? dateOfBirth,
    String? gender,
    String? interestedIn,
    String? bio,
    String? city,
    List<String>? interests,
    List<String>? photos,
  }) {
    final updatedAvatar =
        (photos != null && photos.isNotEmpty) ? photos.first : state.avatarAsset;
    final parsedAge = _calculateAge(dateOfBirth) ?? state.age;
    state = state.copyWith(
      firstName: firstName,
      age: parsedAge,
      dateOfBirth: dateOfBirth,
      gender: gender,
      interestedIn: interestedIn,
      bio: bio,
      city: city,
      interests: interests,
      photos: photos,
      avatarAsset: updatedAvatar,
    );
  }

  int? _calculateAge(String? dobText) {
    if (dobText == null) return null;
    final parts = dobText.split('/').map((s) => int.tryParse(s.trim())).toList();
    if (parts.length != 3 || parts.any((p) => p == null)) return null;
    final day = parts[0]!;
    final month = parts[1]!;
    final year = parts[2]!;
    if (year < 1900 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final now = DateTime.now();
    var age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age >= 18 ? age : null;
  }

  bool spendCredits(int amount) {
    if (state.credits < amount) return false;
    state = state.copyWith(credits: state.credits - amount);
    return true;
  }

  void addCredits(int amount) {
    if (amount <= 0) return;
    state = state.copyWith(credits: state.credits + amount);
  }

  void resetDummyUser() {
    state = Appconfig.useDummyData
        ? MeetlyUserModel.dummy()
        : MeetlyUserModel.empty();
  }
}
