import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../profile/providers/meetly_user_provider.dart';
import '../models/hangout_model.dart';
import '../providers/hangouts_provider.dart';

class HangoutsScreen extends ConsumerWidget {
  const HangoutsScreen({super.key});

  static const Color _coral = Color(0xFFD9381E);
  static const Color _teal = Color(0xFF0D6E5E);
  static const Color _ink = Color(0xFF1B1724);

  static const List<String> _categories = [
    'All',
    'Movie',
    'Lunch',
    'Dinner',
    'Trek',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hangoutsState = ref.watch(hangoutsProvider);
    final user = ref.watch(meetlyUserProvider);
    final items = hangoutsState.filteredItems;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hangouts',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: _teal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            user.city.isEmpty ? 'Your city' : user.city,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _teal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE6DFD6)),
                    ),
                    child: IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Hangout filters coming with API!'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Category chips
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = hangoutsState.selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => ref
                        .read(hangoutsProvider.notifier)
                        .selectCategory(cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? _teal : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: selected ? _teal : const Color(0xFFE2DBD2),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : _ink,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Hangouts list
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 44,
                              color: Color(0xFF5D5968),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No hangouts yet',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Connect your backend API or tap + Host a hangout.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF5D5968),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        return _HangoutCard(
                          hangout: items[index],
                          onRequestJoin: () {
                            final ok = ref
                                .read(hangoutsProvider.notifier)
                                .requestToJoin(items[index].id);
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Not enough credits to join.'),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),

        // Floating Host a hangout button
        Positioned(
          right: 20,
          bottom: 18,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _coral,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 4,
            ),
            onPressed: () => _showHostSheet(context, ref),
            icon: const Icon(Icons.add, size: 20),
            label: const Text(
              'Host a hangout',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  void _showHostSheet(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final dateController = TextEditingController(text: 'Sat, 12 Dec · 7:00 PM');
    final areaController = TextEditingController(text: 'Park Street area');
    String selectedCategory = 'Movie';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Host a hangout',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Movie', 'Lunch', 'Dinner', 'Trek'].map((c) {
                      final active = selectedCategory == c;
                      return ChoiceChip(
                        label: Text(c),
                        selected: active,
                        backgroundColor: Colors.white,
                        selectedColor: _teal,
                        checkmarkColor: Colors.white,
                        side: BorderSide(
                          color: active ? _teal : const Color(0xFFE2DBD2),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : _ink,
                        ),
                        onSelected: (_) =>
                            setModalState(() => selectedCategory = c),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    cursorColor: _coral,
                    style: const TextStyle(fontSize: 15, color: _ink),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Color(0xFFFBF7F2),
                      labelText: 'Plan title',
                      labelStyle: TextStyle(color: Color(0xFF5D5968)),
                      hintText: 'e.g. Evening coffee & walk',
                      hintStyle: TextStyle(color: Color(0xFF9A94A3)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: () async {
                      final now = DateTime.now();
                      final pickedDate = await showDatePicker(
                        context: ctx,
                        initialDate: now.add(const Duration(days: 1)),
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (pickedDate == null || !ctx.mounted) return;

                      final pickedTime = await showTimePicker(
                        context: ctx,
                        initialTime: const TimeOfDay(hour: 19, minute: 0),
                      );
                      if (pickedTime == null || !ctx.mounted) return;

                      final formattedDate =
                          DateFormat('EEE, d MMM').format(pickedDate);
                      final formattedTime = pickedTime.format(ctx);
                      dateController.text = '$formattedDate · $formattedTime';
                    },
                    style: const TextStyle(fontSize: 15, color: _ink),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Color(0xFFFBF7F2),
                      labelText: 'Date & time',
                      labelStyle: TextStyle(color: Color(0xFF5D5968)),
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: _teal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: areaController,
                    cursorColor: _coral,
                    style: const TextStyle(fontSize: 15, color: _ink),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Color(0xFFFBF7F2),
                      labelText: 'Area',
                      labelStyle: TextStyle(color: Color(0xFF5D5968)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _coral,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        ref.read(hangoutsProvider.notifier).addHangout(
                              category: selectedCategory,
                              title: title,
                              dateTimeText: dateController.text.trim(),
                              area: areaController.text.trim(),
                            );
                        Navigator.of(sheetCtx).pop();
                      },
                      child: const Text(
                        'Publish hangout',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _HangoutCard extends StatelessWidget {
  final HangoutModel hangout;
  final VoidCallback onRequestJoin;

  const _HangoutCard({
    required this.hangout,
    required this.onRequestJoin,
  });

  static const Color _teal = Color(0xFF0D6E5E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECE5DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  hangout.category,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _teal,
                  ),
                ),
              ),
              Text(
                hangout.audience,
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hangout.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${hangout.dateTimeText}   ${hangout.area}',
            style: const TextStyle(fontSize: 13, color: _muted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: hangout.hostGradient),
                ),
                child: ClipOval(
                  child: hangout.hostAvatarAsset.startsWith('assets/')
                      ? Image.asset(
                          hangout.hostAvatarAsset,
                          fit: BoxFit.cover,
                        )
                      : (kIsWeb
                          ? Image.network(
                              hangout.hostAvatarAsset,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(hangout.hostAvatarAsset),
                              fit: BoxFit.cover,
                            )),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hangout.hostName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              if (hangout.isHostVerified) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.verified_rounded,
                  color: Color(0xFF2EA3F2),
                  size: 16,
                ),
              ],
              const Spacer(),
              Text(
                '${hangout.joinedCount} of ${hangout.maxCapacity} joined',
                style: const TextStyle(fontSize: 13, color: _muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    hangout.hasRequested ? const Color(0xFFE3F2EF) : _teal,
                foregroundColor: hangout.hasRequested ? _teal : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: hangout.hasRequested ? null : onRequestJoin,
              child: Text(
                hangout.hasRequested
                    ? 'Request sent ✓'
                    : 'Request to join · ${hangout.creditsCost} credits',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
