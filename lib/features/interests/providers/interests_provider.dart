import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../profile/providers/meetly_user_provider.dart';
import '../models/interests_models.dart';
import '../repo/interests_repo.dart';

class InterestsState {
  final bool isLoading;
  final bool isSaving;
  final InterestsCatalogModel catalog;
  final UserInterestsModel userInterests;
  final String searchQuery;
  final String? error;

  const InterestsState({
    this.isLoading = false,
    this.isSaving = false,
    this.catalog = const InterestsCatalogModel(),
    this.userInterests = const UserInterestsModel(),
    this.searchQuery = '',
    this.error,
  });

  InterestsState copyWith({
    bool? isLoading,
    bool? isSaving,
    InterestsCatalogModel? catalog,
    UserInterestsModel? userInterests,
    String? searchQuery,
    String? error,
  }) {
    return InterestsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      catalog: catalog ?? this.catalog,
      userInterests: userInterests ?? this.userInterests,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

final interestsProvider =
    StateNotifierProvider<InterestsNotifier, InterestsState>((ref) {
  return InterestsNotifier(ref, ref.read(interestsRepoProvider));
});

class InterestsNotifier extends StateNotifier<InterestsState> {
  static const int maxCurrentInterests = 10;
  static const int maxWantToTry = 5;
  static const int maxFirstDateActivities = 3;

  final Ref _ref;
  final InterestsRepo _repo;

  InterestsNotifier(this._ref, this._repo) : super(const InterestsState());

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final catalogFuture = _repo.fetchCatalog(search: state.searchQuery);
      UserInterestsModel saved = state.userInterests;
      try {
        saved = await _repo.fetchMyInterests();
      } catch (_) {
        // User may not have saved interests yet.
      }
      final catalog = await catalogFuture;
      state = state.copyWith(
        isLoading: false,
        catalog: catalog,
        userInterests: saved.copyWith(taxonomyVersion: catalog.taxonomyVersion),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> searchCatalog(String query) async {
    state = state.copyWith(searchQuery: query, isLoading: true, error: null);
    try {
      final catalog = await _repo.fetchCatalog(search: query);
      state = state.copyWith(isLoading: false, catalog: catalog);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Returns false if max 10 limit is reached.
  bool toggleCurrentInterest(String tagId) {
    final current = List<String>.from(state.userInterests.currentInterests);
    if (current.contains(tagId)) {
      current.remove(tagId);
    } else {
      if (current.length >= maxCurrentInterests) return false;
      current.add(tagId);
    }
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(currentInterests: current),
    );
    return true;
  }

  /// Returns false if max 5 limit is reached.
  bool toggleWantToTry(String tagId) {
    final list = List<String>.from(state.userInterests.wantToTry);
    if (list.contains(tagId)) {
      list.remove(tagId);
    } else {
      if (list.length >= maxWantToTry) return false;
      list.add(tagId);
    }
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(wantToTry: list),
    );
    return true;
  }

  /// Returns false if max 3 limit is reached.
  bool toggleFirstDateActivity(String id) {
    final list = List<String>.from(state.userInterests.firstDateActivities);
    if (list.contains(id)) {
      list.remove(id);
    } else {
      if (list.length >= maxFirstDateActivities) return false;
      list.add(id);
    }
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(firstDateActivities: list),
    );
    return true;
  }

  void setActivityStyle(String value) {
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(activityStyle: value),
    );
  }

  void setNewActivityFrequency(String value) {
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(newActivityFrequency: value),
    );
  }

  Future<void> updateVisibility({
    bool? showCurrentInterests,
    bool? showWantToTry,
    bool? showActivityStyle,
  }) async {
    final nextVis = state.userInterests.visibility.copyWith(
      showCurrentInterests: showCurrentInterests,
      showWantToTry: showWantToTry,
      showActivityStyle: showActivityStyle,
    );
    state = state.copyWith(
      userInterests: state.userInterests.copyWith(visibility: nextVis),
    );
    try {
      final updated = await _repo.updateVisibility(nextVis);
      state = state.copyWith(
        userInterests: state.userInterests.copyWith(visibility: updated),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> saveInterests({String completionStatus = 'completed'}) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final payload = state.userInterests.copyWith(
        taxonomyVersion: state.catalog.taxonomyVersion,
        completionStatus: completionStatus,
      );
      final saved = await _repo.saveMyInterests(payload);
      state = state.copyWith(isSaving: false, userInterests: saved);

      // Sync readable labels to MeetlyUserModel for Profile display
      final labelById = <String, String>{};
      for (final cat in state.catalog.categories) {
        for (final tag in cat.tags) {
          labelById[tag.id] = tag.label;
        }
      }
      final labels = saved.currentInterests
          .map((id) => labelById[id] ?? id)
          .toList();
      _ref.read(meetlyUserProvider.notifier).updateProfile(interests: labels);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> suggestInterest({
    required String label,
    required String categoryId,
  }) async {
    await _repo.suggestInterest(suggestedLabel: label, categoryId: categoryId);
  }

  Future<void> clearInterests() async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _repo.clearMyInterests();
      state = state.copyWith(
        isSaving: false,
        userInterests: UserInterestsModel(
          taxonomyVersion: state.catalog.taxonomyVersion,
          completionStatus: 'not_started',
        ),
      );
      _ref.read(meetlyUserProvider.notifier).updateProfile(interests: []);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      rethrow;
    }
  }
}
