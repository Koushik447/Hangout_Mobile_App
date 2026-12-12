import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:acadion_mobile_app/core/theme/app_theme.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/academic_year_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/create_academic_year.dart';

import '../model/holiday_model.dart';
import '../providers/holiday_provider.dart';

class HolidayListScreen extends ConsumerStatefulWidget {
  const HolidayListScreen({super.key});

  @override
  ConsumerState<HolidayListScreen> createState() => _HolidayListScreenState();
}

class _HolidayListScreenState extends ConsumerState<HolidayListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Synchronize initial search value if any
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialSearch = ref.read(holidayFilterProvider).searchName;
      _searchController.text = initialSearch;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _HolidayFilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final holidaysAsync = ref.watch(holidaysListProvider);
    final filterState = ref.watch(holidayFilterProvider);
    final theme = Theme.of(context);

    // List of active filter chips to render below search
    final List<Widget> activeFilterChips = [];
    if (filterState.type != null && filterState.type != 'ALL') {
      activeFilterChips.add(
        _FilterChip(
          label: 'Type: ${filterState.type}',
          onDeleted: () {
            ref.read(holidayFilterProvider.notifier).setType('ALL');
          },
        ),
      );
    }
    if (filterState.applicableTo != null && filterState.applicableTo != 'ALL') {
      activeFilterChips.add(
        _FilterChip(
          label: 'For: ${_formatEnumString(filterState.applicableTo!)}',
          onDeleted: () {
            ref.read(holidayFilterProvider.notifier).setApplicableTo('ALL');
          },
        ),
      );
    }
    if (filterState.academicYearId != null) {
      // Find the academic year name if possible
      final academicYears = ref.read(academicYearProvider).value ?? [];
      final match = academicYears.firstWhere(
        (y) => y.id == filterState.academicYearId,
        orElse: () => AcademicYear(
          name: 'Selected Year',
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          isCurrent: false,
          schoolId: '',
        ),
      );
      activeFilterChips.add(
        _FilterChip(
          label: match.name,
          onDeleted: () {
            ref.read(holidayFilterProvider.notifier).setAcademicYearId(null);
          },
        ),
      );
    }
    if (filterState.fromDate != null || filterState.toDate != null) {
      final fromStr = filterState.fromDate != null
          ? DateFormat('d MMM').format(filterState.fromDate!)
          : 'Any';
      final toStr = filterState.toDate != null
          ? DateFormat('d MMM').format(filterState.toDate!)
          : 'Any';
      activeFilterChips.add(
        _FilterChip(
          label: 'Dates: $fromStr - $toStr',
          onDeleted: () {
            ref.read(holidayFilterProvider.notifier).setDateRange(null, null);
          },
        ),
      );
    }
    if (filterState.isRecurring != null) {
      activeFilterChips.add(
        _FilterChip(
          label: filterState.isRecurring! ? 'Recurring' : 'One-time',
          onDeleted: () {
            ref.read(holidayFilterProvider.notifier).setIsRecurring(null);
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Holidays & Events'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(holidaysListProvider);
            },
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search and Filter Row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: (val) {
                          ref
                              .read(holidayFilterProvider.notifier)
                              .setSearchName(val);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search by holiday name...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 22),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 20),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(holidayFilterProvider.notifier)
                                        .setSearchName('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: theme.cardColor,
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.primary.withOpacity(0.15),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Filter Button
                  Material(
                    color: activeFilterChips.isNotEmpty
                        ? theme.colorScheme.primary
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    elevation: 0,
                    child: InkWell(
                      onTap: () => _openFilterBottomSheet(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 50,
                        width: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: activeFilterChips.isEmpty
                              ? Border.all(
                                  color: AppColors.lightGray.withOpacity(0.3),
                                )
                              : null,
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: activeFilterChips.isNotEmpty
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Active Filter Chips Horizontal List
            if (activeFilterChips.isNotEmpty)
              Container(
                height: 38,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: activeFilterChips.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == activeFilterChips.length) {
                      return TextButton(
                        onPressed: () {
                          ref.read(holidayFilterProvider.notifier).clearFilters();
                          _searchController.clear();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      );
                    }
                    return activeFilterChips[index];
                  },
                ),
              ),

            // Main Content Area
            Expanded(
              child: holidaysAsync.when(
                data: (response) {
                  if (!response.success) {
                    return _ErrorState(
                      message: response.message,
                      onRetry: () => ref.invalidate(holidaysListProvider),
                    );
                  }

                  final result = response.data;
                  final holidays = result?.holidays ?? [];
                  final pagination = result?.pagination;

                  if (holidays.isEmpty) {
                    return const _EmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(holidaysListProvider);
                    },
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: holidays.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              return _HolidayCard(holiday: holidays[index]);
                            },
                          ),
                        ),

                        // Pagination Panel
                        if (pagination != null && pagination.pages > 1)
                          _PaginationControl(
                            pagination: pagination,
                            onPageChanged: (newPage) {
                              ref
                                  .read(holidayFilterProvider.notifier)
                                  .setPage(newPage);
                            },
                          ),
                      ],
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (err, stack) => _ErrorState(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(holidaysListProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatEnumString(String text) {
    return text.replaceAll('_', ' ').toLowerCase().split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const _FilterChip({
    required this.label,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      deleteIcon: Icon(
        Icons.cancel_rounded,
        size: 16,
        color: theme.colorScheme.onSurface.withOpacity(0.5),
      ),
      onDeleted: onDeleted,
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(
          color: AppColors.lightGray.withOpacity(0.25),
        ),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    );
  }
}

class _HolidayCard extends StatelessWidget {
  final Holiday holiday;

  const _HolidayCard({required this.holiday});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Color code extraction
    Color cardIndicatorColor = Colors.red;
    try {
      if (holiday.colorCode.isNotEmpty) {
        String hex = holiday.colorCode.replaceAll('#', '');
        if (hex.length == 6) hex = 'FF$hex';
        cardIndicatorColor = Color(int.parse(hex, radix: 16));
      }
    } catch (_) {}

    final dateRangeStr = holiday.startDate.year == holiday.endDate.year &&
            holiday.startDate.month == holiday.endDate.month &&
            holiday.startDate.day == holiday.endDate.day
        ? DateFormat('d MMMM, yyyy').format(holiday.startDate)
        : '${DateFormat('d MMM').format(holiday.startDate)} - ${DateFormat('d MMM, yyyy').format(holiday.endDate)}';

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightGray.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left color strip indicator
            Container(
              width: 6,
              color: cardIndicatorColor,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header line: Type and Status Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Holiday type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cardIndicatorColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            holiday.type,
                            style: TextStyle(
                              color: cardIndicatorColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        // Current status or recurring indicator
                        Row(
                          children: [
                            if (holiday.isCurrentlyHoliday)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            if (holiday.isRecurring)
                              const Tooltip(
                                message: 'Recurring Holiday',
                                child: Icon(
                                  Icons.autorenew_rounded,
                                  size: 16,
                                  color: Colors.blueGrey,
                                ),
                              ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Holiday Name
                    Text(
                      holiday.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Description (if present)
                    if (holiday.description.isNotEmpty) ...[
                      Text(
                        holiday.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    const Divider(height: 12),
                    const SizedBox(height: 6),

                    // Dates and Duration
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 15,
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dateRangeStr,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${holiday.durationDays} ${holiday.durationDays == 1 ? 'day' : 'days'}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Applicable Target Group
                    Row(
                      children: [
                        Icon(
                          Icons.group_outlined,
                          size: 15,
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Applies to: ${_formatApplicable(holiday.applicableTo)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ),
                        if (holiday.academicYear != null)
                          Text(
                            holiday.academicYear!.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.primary.withOpacity(0.5),
                            ),
                          ),
                      ],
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

  String _formatApplicable(String val) {
    switch (val) {
      case 'ALL':
        return 'All';
      case 'STUDENTS_ONLY':
        return 'Students Only';
      case 'TEACHERS_ONLY':
        return 'Teachers & Staff Only';
      case 'SPECIFIC_STANDARDS':
        return 'Specific Classes';
      default:
        return val;
    }
  }
}

class _PaginationControl extends StatelessWidget {
  final Pagination pagination;
  final ValueChanged<int> onPageChanged;

  const _PaginationControl({
    required this.pagination,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPrev = pagination.page > 1;
    final hasNext = pagination.page < pagination.pages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          top: BorderSide(
            color: AppColors.lightGray.withOpacity(0.25),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Page ${pagination.page} of ${pagination.pages} (${pagination.total} total)',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                onPressed: hasPrev ? () => onPageChanged(pagination.page - 1) : null,
                style: IconButton.styleFrom(
                  backgroundColor:
                      hasPrev ? theme.colorScheme.onSurface.withOpacity(0.04) : null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onPressed: hasNext ? () => onPageChanged(pagination.page + 1) : null,
                style: IconButton.styleFrom(
                  backgroundColor:
                      hasNext ? theme.colorScheme.onSurface.withOpacity(0.04) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HolidayFilterBottomSheet extends ConsumerStatefulWidget {
  const _HolidayFilterBottomSheet();

  @override
  ConsumerState<_HolidayFilterBottomSheet> createState() =>
      __HolidayFilterBottomSheetState();
}

class __HolidayFilterBottomSheetState
    extends ConsumerState<_HolidayFilterBottomSheet> {
  String? _tempAcademicYearId;
  String? _tempType;
  String? _tempApplicableTo;
  DateTime? _tempFromDate;
  DateTime? _tempToDate;
  bool? _tempIsRecurring;

  @override
  void initState() {
    super.initState();
    final currentFilter = ref.read(holidayFilterProvider);
    _tempAcademicYearId = currentFilter.academicYearId;
    _tempType = currentFilter.type;
    _tempApplicableTo = currentFilter.applicableTo;
    _tempFromDate = currentFilter.fromDate;
    _tempToDate = currentFilter.toDate;
    _tempIsRecurring = currentFilter.isRecurring;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final academicYearsAsync = ref.watch(academicYearProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle indicator
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title & Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Holidays',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _tempAcademicYearId = null;
                    _tempType = 'ALL';
                    _tempApplicableTo = 'ALL';
                    _tempFromDate = null;
                    _tempToDate = null;
                    _tempIsRecurring = null;
                  });
                },
                child: const Text(
                  'Reset Filters',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),

          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Academic Year Selection
                  Text(
                    'Academic Year',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  academicYearsAsync.when(
                    data: (years) {
                      return DropdownButtonFormField<String?>(
                        value: _tempAcademicYearId,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        hint: const Text('Select Academic Year'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Academic Years'),
                          ),
                          ...years.map((y) => DropdownMenuItem<String?>(
                                value: y.id,
                                child: Text(y.name),
                              )),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _tempAcademicYearId = val;
                          });
                        },
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (err, stack) => const Text('Error loading years'),
                  ),
                  const SizedBox(height: 16),

                  // Holiday Type Selection
                  Text(
                    'Holiday Type',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _tempType ?? 'ALL',
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'ALL', child: Text('All Types')),
                      DropdownMenuItem(value: 'NATIONAL', child: Text('National')),
                      DropdownMenuItem(value: 'STATE', child: Text('State')),
                      DropdownMenuItem(value: 'RELIGIOUS', child: Text('Religious')),
                      DropdownMenuItem(value: 'SCHOOL', child: Text('School')),
                      DropdownMenuItem(value: 'VACATION', child: Text('Vacation')),
                      DropdownMenuItem(value: 'WEEKEND', child: Text('Weekend')),
                      DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _tempType = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Applicable To Selection
                  Text(
                    'Applicable To',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _tempApplicableTo ?? 'ALL',
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'ALL', child: Text('Everyone (All)')),
                      DropdownMenuItem(
                          value: 'STUDENTS_ONLY', child: Text('Students Only')),
                      DropdownMenuItem(
                          value: 'TEACHERS_ONLY',
                          child: Text('Teachers & Staff Only')),
                      DropdownMenuItem(
                          value: 'SPECIFIC_STANDARDS',
                          child: Text('Specific Classes')),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _tempApplicableTo = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date range picker
                  Text(
                    'Date Range',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _tempFromDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                _tempFromDate = picked;
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            _tempFromDate == null
                                ? 'From Date'
                                : DateFormat('dd/MM/yyyy').format(_tempFromDate!),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('to'),
                      ),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate:
                                  _tempToDate ?? _tempFromDate ?? DateTime.now(),
                              firstDate: _tempFromDate ?? DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                _tempToDate = picked;
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            _tempToDate == null
                                ? 'To Date'
                                : DateFormat('dd/MM/yyyy').format(_tempToDate!),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Recurring switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recurring Holiday',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _tempIsRecurring == null,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _tempIsRecurring = null;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('Yes'),
                            selected: _tempIsRecurring == true,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _tempIsRecurring = true;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('No'),
                            selected: _tempIsRecurring == false,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _tempIsRecurring = false;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Apply Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                final notifier = ref.read(holidayFilterProvider.notifier);
                notifier.setAcademicYearId(_tempAcademicYearId);
                notifier.setType(_tempType);
                notifier.setApplicableTo(_tempApplicableTo);
                notifier.setDateRange(_tempFromDate, _tempToDate);
                notifier.setIsRecurring(_tempIsRecurring);

                Navigator.pop(context);
              },
              child: const Text(
                'Apply Filters',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 52,
                color: theme.colorScheme.primary.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Holidays Found',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search queries or filters to find what you are looking for.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 20),
            Text(
              'Something Went Wrong',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
