import 'package:flutter/material.dart';

class MeetlyPhotoItem {
  final String photoId;
  final String url;
  final String thumbnailUrl;
  final int order;
  final String moderationStatus;

  const MeetlyPhotoItem({
    required this.photoId,
    required this.url,
    required this.thumbnailUrl,
    required this.order,
    this.moderationStatus = 'pending',
  });

  factory MeetlyPhotoItem.fromJson(Map<String, dynamic> json) {
    final url = json['url']?.toString() ?? '';
    return MeetlyPhotoItem(
      photoId: json['photo_id']?.toString() ?? '',
      url: url,
      thumbnailUrl: json['thumbnail_url']?.toString() ?? url,
      order: (json['order'] as num?)?.toInt() ?? 0,
      moderationStatus: json['moderation_status']?.toString() ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() => {
        'photo_id': photoId,
        'url': url,
        'thumbnail_url': thumbnailUrl,
        'order': order,
      };
}

class DiscoveryPreferencesModel {
  final int minAge;
  final int maxAge;
  final int maxDistanceKm;
  final bool pauseDiscovery;
  final bool incognito;

  const DiscoveryPreferencesModel({
    this.minAge = 21,
    this.maxAge = 32,
    this.maxDistanceKm = 25,
    this.pauseDiscovery = false,
    this.incognito = false,
  });

  factory DiscoveryPreferencesModel.fromJson(Map<String, dynamic> json) {
    return DiscoveryPreferencesModel(
      minAge: (json['min_age'] as num?)?.toInt() ?? 21,
      maxAge: (json['max_age'] as num?)?.toInt() ?? 32,
      maxDistanceKm: (json['max_distance_km'] as num?)?.toInt() ?? 25,
      pauseDiscovery: json['pause_discovery'] as bool? ?? false,
      incognito: json['incognito'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'min_age': minAge,
        'max_age': maxAge,
        'max_distance_km': maxDistanceKm,
        'pause_discovery': pauseDiscovery,
        'incognito': incognito,
      };
}

class MeetlyUserModel {
  final String id;
  final String userId;
  final String firstName;
  final int age;
  final String dateOfBirth;
  final String phone;
  final String city;
  final String gender;
  final String interestedIn;
  final String bio;
  final List<String> interests;
  final int credits;
  final bool isVerified;
  final bool isOnboardingComplete;
  final String avatarAsset;
  final List<String> photos;
  final List<MeetlyPhotoItem> uploadedPhotos;
  final DiscoveryPreferencesModel discoveryPreferences;
  final List<Color> avatarGradient;

  const MeetlyUserModel({
    required this.id,
    this.userId = '',
    required this.firstName,
    required this.age,
    required this.dateOfBirth,
    required this.phone,
    required this.city,
    required this.gender,
    required this.interestedIn,
    required this.bio,
    required this.interests,
    required this.credits,
    required this.isVerified,
    this.isOnboardingComplete = false,
    required this.avatarAsset,
    required this.photos,
    this.uploadedPhotos = const [],
    this.discoveryPreferences = const DiscoveryPreferencesModel(),
    required this.avatarGradient,
  });

  factory MeetlyUserModel.empty() {
    return const MeetlyUserModel(
      id: '',
      userId: '',
      firstName: '',
      age: 18,
      dateOfBirth: '',
      phone: '',
      city: '',
      gender: 'Woman',
      interestedIn: 'Men',
      bio: '',
      interests: [],
      credits: 0,
      isVerified: false,
      isOnboardingComplete: false,
      avatarAsset: '',
      photos: [],
      uploadedPhotos: [],
      discoveryPreferences: DiscoveryPreferencesModel(),
      avatarGradient: [Color(0xFFE79A85), Color(0xFFC34A64)],
    );
  }

  /// Default dummy user for local testing when Appconfig.useDummyData is true.
  factory MeetlyUserModel.dummy() {
    return const MeetlyUserModel(
      id: 'dummy_profile_001',
      userId: 'dummy_user_001',
      firstName: 'Ananya',
      age: 26,
      dateOfBirth: '14 / 03 / 2000',
      phone: '+91 98765 43210',
      city: 'Kolkata',
      gender: 'Woman',
      interestedIn: 'Men',
      bio: 'Filter coffee, long walks, bad puns. Always up for a movie.',
      interests: ['Movies', 'Coffee', 'Trekking'],
      credits: 42,
      isVerified: true,
      isOnboardingComplete: true,
      avatarAsset: 'assets/images/female_ananya.jpg',
      photos: [
        'assets/images/female_ananya.jpg',
        'assets/images/female_priya.jpg',
        'assets/images/female_meera.jpg',
      ],
      uploadedPhotos: [],
      discoveryPreferences: DiscoveryPreferencesModel(),
      avatarGradient: [Color(0xFFE79A85), Color(0xFFC34A64)],
    );
  }

  factory MeetlyUserModel.fromProfileJson(Map<String, dynamic> json) {
    final rawPhotos = (json['photos'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MeetlyPhotoItem.fromJson)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final photoUrls =
        rawPhotos.map((p) => p.url).where((u) => u.isNotEmpty).toList();
    final apiDob = json['date_of_birth']?.toString() ?? '';
    final uiDob = _isoToUiDob(apiDob);
    final age = _ageFromIsoDob(apiDob) ?? (json['age'] as num?)?.toInt() ?? 18;
    final prefsJson = json['discovery_preferences'];

    return MeetlyUserModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      firstName: json['display_name']?.toString() ?? '',
      age: age,
      dateOfBirth: uiDob,
      phone: json['phone']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      gender: _apiGenderToUi(json['gender']?.toString()),
      interestedIn: _apiInterestedInToUi(json['interested_in']),
      bio: json['bio']?.toString() ?? '',
      interests: (json['interests'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      credits: (json['credits'] as num?)?.toInt() ??
          (json['wallet_balance'] as num?)?.toInt() ??
          0,
      isVerified: json['is_selfie_verified'] as bool? ?? false,
      isOnboardingComplete: json['is_onboarding_complete'] as bool? ?? false,
      avatarAsset: photoUrls.isNotEmpty ? photoUrls.first : '',
      photos: photoUrls,
      uploadedPhotos: rawPhotos,
      discoveryPreferences: prefsJson is Map<String, dynamic>
          ? DiscoveryPreferencesModel.fromJson(prefsJson)
          : const DiscoveryPreferencesModel(),
      avatarGradient: const [Color(0xFFE79A85), Color(0xFFC34A64)],
    );
  }

  static String _isoToUiDob(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]} / ${parts[1]} / ${parts[0]}';
  }

  static int? _ageFromIsoDob(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return null;
    final now = DateTime.now();
    var age = now.year - parsed.year;
    if (now.month < parsed.month ||
        (now.month == parsed.month && now.day < parsed.day)) {
      age--;
    }
    return age;
  }

  static String _apiGenderToUi(String? apiGender) {
    switch (apiGender) {
      case 'man':
        return 'Man';
      case 'non_binary':
        return 'More options';
      case 'woman':
      default:
        return 'Woman';
    }
  }

  static String _apiInterestedInToUi(dynamic raw) {
    if (raw is List) {
      final list = raw.map((e) => e.toString()).toList();
      if (list.length > 1) return 'Everyone';
      if (list.contains('man')) return 'Men';
      if (list.contains('woman')) return 'Women';
    }
    return 'Men';
  }

  MeetlyUserModel copyWith({
    String? id,
    String? userId,
    String? firstName,
    int? age,
    String? dateOfBirth,
    String? phone,
    String? city,
    String? gender,
    String? interestedIn,
    String? bio,
    List<String>? interests,
    int? credits,
    bool? isVerified,
    bool? isOnboardingComplete,
    String? avatarAsset,
    List<String>? photos,
    List<MeetlyPhotoItem>? uploadedPhotos,
    DiscoveryPreferencesModel? discoveryPreferences,
    List<Color>? avatarGradient,
  }) {
    return MeetlyUserModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      firstName: firstName ?? this.firstName,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      gender: gender ?? this.gender,
      interestedIn: interestedIn ?? this.interestedIn,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      credits: credits ?? this.credits,
      isVerified: isVerified ?? this.isVerified,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      photos: photos ?? this.photos,
      uploadedPhotos: uploadedPhotos ?? this.uploadedPhotos,
      discoveryPreferences: discoveryPreferences ?? this.discoveryPreferences,
      avatarGradient: avatarGradient ?? this.avatarGradient,
    );
  }
}
