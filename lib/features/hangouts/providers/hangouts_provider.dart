import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../profile/providers/meetly_user_provider.dart';
import '../models/hangout_model.dart';
import '../repo/hangouts_repo.dart';

class HangoutsState {
  final List<HangoutModel> items;
  final String selectedCategory;

  const HangoutsState({
    required this.items,
    this.selectedCategory = 'All',
  });

  List<HangoutModel> get filteredItems {
    if (selectedCategory == 'All') return items;
    return items.where((h) => h.category == selectedCategory).toList();
  }

  HangoutsState copyWith({
    List<HangoutModel>? items,
    String? selectedCategory,
  }) {
    return HangoutsState(
      items: items ?? this.items,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

final hangoutsRepoProvider = Provider<HangoutsRepo>((ref) => HangoutsRepo());

final hangoutsProvider =
    StateNotifierProvider<HangoutsNotifier, HangoutsState>((ref) {
  final repo = ref.read(hangoutsRepoProvider);
  return HangoutsNotifier(ref, repo.getDummyHangouts());
});

class HangoutsNotifier extends StateNotifier<HangoutsState> {
  final Ref _ref;

  HangoutsNotifier(this._ref, List<HangoutModel> initial)
      : super(HangoutsState(items: initial));

  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  bool requestToJoin(String hangoutId) {
    final target = state.items.firstWhere((h) => h.id == hangoutId);
    if (target.hasRequested) return false;

    final spent =
        _ref.read(meetlyUserProvider.notifier).spendCredits(target.creditsCost);
    if (!spent) return false;

    state = state.copyWith(
      items: state.items.map((h) {
        if (h.id != hangoutId) return h;
        return h.copyWith(
          hasRequested: true,
          joinedCount: (h.joinedCount + 1).clamp(0, h.maxCapacity),
        );
      }).toList(),
    );
    return true;
  }

  void addHangout({
    required String category,
    required String title,
    required String dateTimeText,
    required String area,
  }) {
    final user = _ref.read(meetlyUserProvider);
    final newHangout = HangoutModel(
      id: 'h_${DateTime.now().millisecondsSinceEpoch}',
      category: category,
      audience: 'Everyone',
      title: title,
      dateTimeText: dateTimeText,
      area: area,
      hostName: user.firstName,
      isHostVerified: user.isVerified,
      joinedCount: 1,
      maxCapacity: 4,
      creditsCost: 10,
      hostAvatarAsset: user.avatarAsset,
      hostGradient: user.avatarGradient,
      hasRequested: true,
    );
    state = state.copyWith(items: [newHangout, ...state.items]);
  }
}
