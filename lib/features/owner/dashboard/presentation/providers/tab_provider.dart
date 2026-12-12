import 'package:flutter_riverpod/legacy.dart';

final dashboardTabProvider =
StateNotifierProvider<DashboardTabNotifier, int>(
      (ref) => DashboardTabNotifier(),
);

class DashboardTabNotifier extends StateNotifier<int> {
  DashboardTabNotifier() : super(0);

  void changeTab(int index) {
    // add logging / validation here
    state = index;
  }
}