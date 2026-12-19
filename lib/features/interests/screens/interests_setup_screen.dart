import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/helper/snack_bar_helper.dart';
import '../models/interests_models.dart';
import '../providers/interests_provider.dart';

class InterestsSetupScreen extends ConsumerStatefulWidget {
  const InterestsSetupScreen({super.key});

  @override
  ConsumerState<InterestsSetupScreen> createState() =>
      _InterestsSetupScreenState();
}

class _InterestsSetupScreenState extends ConsumerState<InterestsSetupScreen> {
  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _teal = Color(0xFF0D6E5E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(interestsProvider.notifier).loadInitial();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        ref.read(interestsProvider.notifier).searchCatalog(value);
      }
    });
  }

  Future<void> _save({String completionStatus = 'completed'}) async {
    try {
      await ref
          .read(interestsProvider.notifier)
          .saveInterests(completionStatus: completionStatus);
      if (!mounted) return;
      AppSnackBar.success(context, 'Interests & hobbies saved!');
      context.pop();
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.error(context, e.toString());
    }
  }

  Future<void> _clearAll() async {
    try {
      await ref.read(interestsProvider.notifier).clearInterests();
      if (!mounted) return;
      AppSnackBar.info(context, 'Saved interests cleared.');
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.error(context, e.toString());
    }
  }

  void _showSuggestDialog(List<InterestCategory> categories) {
    final labelController = TextEditingController();
    String selectedCategoryId =
        categories.isNotEmpty ? categories.first.categoryId : 'outdoors';

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Suggest an interest',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: labelController,
                    cursorColor: _coral,
                    style: const TextStyle(color: _ink, fontSize: 15),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: _bg,
                      labelText: 'Interest name',
                      labelStyle: TextStyle(color: _muted),
                      hintText: 'e.g. Bouldering',
                      hintStyle: TextStyle(color: Color(0xFF9A94A3)),
                    ),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategoryId,
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: _ink, fontSize: 14),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: _bg,
                        labelText: 'Category',
                        labelStyle: TextStyle(color: _muted),
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.categoryId,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCategoryId = val);
                        }
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel', style: TextStyle(color: _muted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _coral,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    final text = labelController.text.trim();
                    if (text.isEmpty) return;
                    Navigator.of(dialogCtx).pop();
                    try {
                      await ref
                          .read(interestsProvider.notifier)
                          .suggestInterest(
                            label: text,
                            categoryId: selectedCategoryId,
                          );
                      if (mounted) {
                        AppSnackBar.success(
                          context,
                          'Thanks! Suggestion "$text" submitted.',
                        );
                      }
                    } catch (e) {
                      if (mounted) AppSnackBar.error(context, e.toString());
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interestsProvider);
    final notifier = ref.read(interestsProvider.notifier);
    final catalog = state.catalog;
    final userInterests = state.userInterests;

    final allTags = catalog.categories.expand((c) => c.tags).toList();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left, size: 28, color: _ink),
        ),
        title: const Text(
          'Interests & Hobbies',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: state.isSaving ? null : _clearAll,
            child: const Text(
              'Clear',
              style: TextStyle(
                color: _coral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: TextField(
                controller: _searchController,
                maxLength: 60,
                cursorColor: _coral,
                style: const TextStyle(color: _ink, fontSize: 15),
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'Search interests (e.g. coffee, hiking)...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9A94A3),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, color: _muted),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: _muted),
                          onPressed: () {
                            _searchController.clear();
                            notifier.searchCatalog('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _coral, width: 1.5),
                  ),
                ),
              ),
            ),

            if (state.isLoading)
              const LinearProgressIndicator(
                minHeight: 3,
                color: _coral,
                backgroundColor: Color(0xFFE7E0D7),
              ),

            Expanded(
              child: state.error != null && catalog.categories.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 42,
                              color: _coral,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              state.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: _muted),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _coral,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => notifier.loadInitial(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Current Interests (Max 10)
                          _SectionHeader(
                            title: 'Your interests',
                            counter:
                                '${userInterests.currentInterests.length} / ${InterestsNotifier.maxCurrentInterests}',
                          ),
                          const SizedBox(height: 10),
                          ...catalog.categories.map((cat) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _muted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: cat.tags.map((tag) {
                                      final selected = userInterests
                                          .currentInterests
                                          .contains(tag.id);
                                      return _SelectChip(
                                        label: tag.label,
                                        selected: selected,
                                        activeColor: _coral,
                                        onTap: () {
                                          final ok = notifier
                                              .toggleCurrentInterest(tag.id);
                                          if (!ok) {
                                            AppSnackBar.warning(
                                              context,
                                              'You can select up to 10 current interests.',
                                            );
                                          }
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            );
                          }),

                          // Suggest an interest
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () =>
                                  _showSuggestDialog(catalog.categories),
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 18,
                                color: _teal,
                              ),
                              label: const Text(
                                'Don’t see yours? Suggest an interest',
                                style: TextStyle(
                                  color: _teal,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 2. Want to Try (Max 5)
                          if (allTags.isNotEmpty) ...[
                            _SectionHeader(
                              title: 'Want to try',
                              counter:
                                  '${userInterests.wantToTry.length} / ${InterestsNotifier.maxWantToTry}',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: allTags.map((tag) {
                                final selected = userInterests.wantToTry
                                    .contains(tag.id);
                                return _SelectChip(
                                  label: tag.label,
                                  selected: selected,
                                  activeColor: _teal,
                                  onTap: () {
                                    final ok =
                                        notifier.toggleWantToTry(tag.id);
                                    if (!ok) {
                                      AppSnackBar.warning(
                                        context,
                                        'You can select up to 5 things to try.',
                                      );
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // 3. Activity Style
                          if (catalog.activityStyleOptions.isNotEmpty) ...[
                            const _SectionHeader(title: 'Activity style'),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: catalog.activityStyleOptions.map((opt) {
                                final selected =
                                    userInterests.activityStyle == opt.id;
                                return _SelectChip(
                                  label: opt.label,
                                  selected: selected,
                                  activeColor: _ink,
                                  solidFill: true,
                                  onTap: () =>
                                      notifier.setActivityStyle(opt.id),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // 4. New Activity Frequency
                          if (catalog.newActivityFrequencyOptions.isNotEmpty) ...[
                            const _SectionHeader(
                              title: 'How often do you try new things?',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  catalog.newActivityFrequencyOptions.map((opt) {
                                final selected =
                                    userInterests.newActivityFrequency == opt.id;
                                return _SelectChip(
                                  label: opt.label,
                                  selected: selected,
                                  activeColor: _ink,
                                  solidFill: true,
                                  onTap: () => notifier
                                      .setNewActivityFrequency(opt.id),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // 5. First Date Activities (Max 3)
                          if (catalog.firstDateActivityOptions.isNotEmpty) ...[
                            _SectionHeader(
                              title: 'Ideal first date',
                              counter:
                                  '${userInterests.firstDateActivities.length} / ${InterestsNotifier.maxFirstDateActivities}',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  catalog.firstDateActivityOptions.map((opt) {
                                final selected = userInterests
                                    .firstDateActivities
                                    .contains(opt.id);
                                return _SelectChip(
                                  label: opt.label,
                                  selected: selected,
                                  activeColor: _coral,
                                  onTap: () {
                                    final ok = notifier
                                        .toggleFirstDateActivity(opt.id);
                                    if (!ok) {
                                      AppSnackBar.warning(
                                        context,
                                        'You can pick up to 3 first date activities.',
                                      );
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // 6. Visibility Settings
                          const _SectionHeader(title: 'Profile visibility'),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: const Color(0xFFECE5DC)),
                            ),
                            child: Column(
                              children: [
                                _VisibilityTile(
                                  title: 'Show current interests',
                                  value: userInterests
                                      .visibility.showCurrentInterests,
                                  onChanged: (v) async {
                                    try {
                                      await notifier.updateVisibility(
                                        showCurrentInterests: v,
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        AppSnackBar.error(
                                          context,
                                          e.toString(),
                                        );
                                      }
                                    }
                                  },
                                ),
                                const Divider(height: 1),
                                _VisibilityTile(
                                  title: 'Show want to try',
                                  value: userInterests.visibility.showWantToTry,
                                  onChanged: (v) async {
                                    try {
                                      await notifier.updateVisibility(
                                        showWantToTry: v,
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        AppSnackBar.error(
                                          context,
                                          e.toString(),
                                        );
                                      }
                                    }
                                  },
                                ),
                                const Divider(height: 1),
                                _VisibilityTile(
                                  title: 'Show activity style',
                                  value: userInterests
                                      .visibility.showActivityStyle,
                                  onChanged: (v) async {
                                    try {
                                      await notifier.updateVisibility(
                                        showActivityStyle: v,
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        AppSnackBar.error(
                                          context,
                                          e.toString(),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Save button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _coral,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    _coral.withValues(alpha: 0.78),
                                disabledForegroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                elevation: 0,
                              ),
                              onPressed: state.isSaving ? null : () => _save(),
                              child: state.isSaving
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Save interests',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? counter;

  const _SectionHeader({required this.title, this.counter});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1B1724),
          ),
        ),
        if (counter != null)
          Text(
            counter!,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF5D5968),
            ),
          ),
      ],
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final bool solidFill;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    this.solidFill = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? (solidFill ? activeColor : activeColor.withValues(alpha: 0.12))
        : Colors.white;
    final textColor = selected
        ? (solidFill ? Colors.white : activeColor)
        : const Color(0xFF1B1724);
    final borderColor =
        selected ? activeColor.withValues(alpha: 0.6) : const Color(0xFFE2DBD2);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _VisibilityTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _VisibilityTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1B1724),
        ),
      ),
      value: value,
      activeTrackColor: const Color(0xFF0D6E5E),
      onChanged: onChanged,
    );
  }
}
