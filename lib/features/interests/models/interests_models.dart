class InterestOption {
  final String id;
  final String label;

  const InterestOption({
    required this.id,
    required this.label,
  });

  factory InterestOption.fromDynamic(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final id = raw['id']?.toString() ??
          raw['tag_id']?.toString() ??
          raw['key']?.toString() ??
          raw['value']?.toString() ??
          raw['slug']?.toString() ??
          raw['label']?.toString() ??
          '';
      final label = raw['label']?.toString() ??
          raw['name']?.toString() ??
          raw['title']?.toString() ??
          id;
      return InterestOption(id: id, label: label);
    }
    final str = raw?.toString() ?? '';
    final formatted = str
        .split('_')
        .where((s) => s.isNotEmpty)
        .map((s) => '${s[0].toUpperCase()}${s.substring(1)}')
        .join(' ');
    return InterestOption(id: str, label: formatted.isEmpty ? str : formatted);
  }
}

class InterestCategory {
  final String categoryId;
  final String label;
  final List<InterestOption> tags;

  const InterestCategory({
    required this.categoryId,
    required this.label,
    required this.tags,
  });

  factory InterestCategory.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'] as List<dynamic>? ?? const [];
    return InterestCategory(
      categoryId: json['category_id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      tags: rawTags.map(InterestOption.fromDynamic).toList(),
    );
  }
}

class InterestsCatalogModel {
  final int taxonomyVersion;
  final List<InterestCategory> categories;
  final List<InterestOption> activityStyleOptions;
  final List<InterestOption> newActivityFrequencyOptions;
  final List<InterestOption> firstDateActivityOptions;

  const InterestsCatalogModel({
    this.taxonomyVersion = 1,
    this.categories = const [],
    this.activityStyleOptions = const [],
    this.newActivityFrequencyOptions = const [],
    this.firstDateActivityOptions = const [],
  });

  factory InterestsCatalogModel.fromJson(Map<String, dynamic> json) {
    final rawCats = json['categories'] as List<dynamic>? ?? const [];
    final rawStyles =
        json['activity_style_options'] as List<dynamic>? ?? const [];
    final rawFreqs =
        json['new_activity_frequency_options'] as List<dynamic>? ?? const [];
    final rawFirstDates =
        json['first_date_activity_options'] as List<dynamic>? ?? const [];

    return InterestsCatalogModel(
      taxonomyVersion: (json['taxonomy_version'] as num?)?.toInt() ?? 1,
      categories: rawCats
          .whereType<Map<String, dynamic>>()
          .map(InterestCategory.fromJson)
          .toList(),
      activityStyleOptions:
          rawStyles.map(InterestOption.fromDynamic).toList(),
      newActivityFrequencyOptions:
          rawFreqs.map(InterestOption.fromDynamic).toList(),
      firstDateActivityOptions:
          rawFirstDates.map(InterestOption.fromDynamic).toList(),
    );
  }
}

class InterestVisibilityModel {
  final bool showCurrentInterests;
  final bool showWantToTry;
  final bool showActivityStyle;

  const InterestVisibilityModel({
    this.showCurrentInterests = true,
    this.showWantToTry = true,
    this.showActivityStyle = true,
  });

  factory InterestVisibilityModel.fromJson(Map<String, dynamic> json) {
    return InterestVisibilityModel(
      showCurrentInterests: json['show_current_interests'] as bool? ?? true,
      showWantToTry: json['show_want_to_try'] as bool? ?? true,
      showActivityStyle: json['show_activity_style'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'show_current_interests': showCurrentInterests,
        'show_want_to_try': showWantToTry,
        'show_activity_style': showActivityStyle,
      };

  InterestVisibilityModel copyWith({
    bool? showCurrentInterests,
    bool? showWantToTry,
    bool? showActivityStyle,
  }) {
    return InterestVisibilityModel(
      showCurrentInterests: showCurrentInterests ?? this.showCurrentInterests,
      showWantToTry: showWantToTry ?? this.showWantToTry,
      showActivityStyle: showActivityStyle ?? this.showActivityStyle,
    );
  }
}

class UserInterestsModel {
  final int taxonomyVersion;
  final List<String> currentInterests;
  final List<String> wantToTry;
  final String? activityStyle;
  final String? newActivityFrequency;
  final List<String> firstDateActivities;
  final InterestVisibilityModel visibility;
  final String completionStatus;

  const UserInterestsModel({
    this.taxonomyVersion = 1,
    this.currentInterests = const [],
    this.wantToTry = const [],
    this.activityStyle,
    this.newActivityFrequency,
    this.firstDateActivities = const [],
    this.visibility = const InterestVisibilityModel(),
    this.completionStatus = 'not_started',
  });

  factory UserInterestsModel.fromJson(Map<String, dynamic> json) {
    final visJson = json['visibility'];
    return UserInterestsModel(
      taxonomyVersion: (json['taxonomy_version'] as num?)?.toInt() ?? 1,
      currentInterests: (json['current_interests'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      wantToTry: (json['want_to_try'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      activityStyle: json['activity_style']?.toString(),
      newActivityFrequency: json['new_activity_frequency']?.toString(),
      firstDateActivities:
          (json['first_date_activities'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
      visibility: visJson is Map<String, dynamic>
          ? InterestVisibilityModel.fromJson(visJson)
          : const InterestVisibilityModel(),
      completionStatus:
          json['completion_status']?.toString() ?? 'not_started',
    );
  }

  Map<String, dynamic> toJson() => {
        'taxonomy_version': taxonomyVersion,
        'current_interests': currentInterests,
        'want_to_try': wantToTry,
        if (activityStyle != null) 'activity_style': activityStyle,
        if (newActivityFrequency != null)
          'new_activity_frequency': newActivityFrequency,
        'first_date_activities': firstDateActivities,
        'visibility': visibility.toJson(),
        'completion_status': completionStatus,
      };

  UserInterestsModel copyWith({
    int? taxonomyVersion,
    List<String>? currentInterests,
    List<String>? wantToTry,
    String? activityStyle,
    String? newActivityFrequency,
    List<String>? firstDateActivities,
    InterestVisibilityModel? visibility,
    String? completionStatus,
  }) {
    return UserInterestsModel(
      taxonomyVersion: taxonomyVersion ?? this.taxonomyVersion,
      currentInterests: currentInterests ?? this.currentInterests,
      wantToTry: wantToTry ?? this.wantToTry,
      activityStyle: activityStyle ?? this.activityStyle,
      newActivityFrequency: newActivityFrequency ?? this.newActivityFrequency,
      firstDateActivities: firstDateActivities ?? this.firstDateActivities,
      visibility: visibility ?? this.visibility,
      completionStatus: completionStatus ?? this.completionStatus,
    );
  }
}
