import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/router/app_router.dart';
import '../../domain/entities/school_metrics.dart';
import '../providers/owner_profile_controller.dart';
import '../providers/school_metrics_controller.dart';
import '../providers/active_school_controller.dart';
import '../../domain/entities/owner_profile.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  bool _isExpanded = false;

  void _showSchoolSwitcherBottomSheet(
    BuildContext context,
    List<SchoolEntity> schools,
    SchoolEntity activeSchool,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Text(
                    "Switch School",
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Divider(),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: schools.length,
                    itemBuilder: (context, index) {
                      final school = schools[index];
                      final isSelected = school.id == activeSchool.id;

                      return ListTile(
                        leading: Icon(
                          Icons.home_work_outlined,
                          color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                        ),
                        title: Text(
                          school.name,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          "${school.address.city}, ${school.address.state}",
                          style: TextStyle(
                            color: isSelected ? colorScheme.primary.withOpacity(0.7) : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: colorScheme.primary,
                              )
                            : null,
                        onTap: () {
                          ref.read(activeSchoolControllerProvider.notifier).switchSchool(school);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Switched to ${school.name}"),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(ownerProfileProvider);
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final metricsAsync = ref.watch(schoolMetricsControllerProvider);

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return profileAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("Error: $err")),
      data: (response) {
        final profile = response.data;
        if (profile == null) {
          return const Center(child: Text("No Profile Data"));
        }

        final user = profile.user;
        if (profile.schools.isEmpty) return _buildNoSchoolState(context);

        final school = activeSchool;
        if (school == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome back,",
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.4),
                          letterSpacing: 0.2,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        user.firstName,
                        style: textTheme.headlineLarge?.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => ref.invalidate(ownerProfileProvider),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 22,
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // --- SCHOOL CARD ---
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: profile.schools.length > 1
                      ? () => _showSchoolSwitcherBottomSheet(context, profile.schools, school)
                      : null,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colorScheme.onSurface.withOpacity(0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.home_work_outlined,
                            size: 22,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                school.name,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${school.address.city}, ${school.address.state}",
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          school.isVerified
                              ? Icons.verified
                              : Icons.schedule_rounded,
                          size: 24,
                          color: school.isVerified ? Colors.green : Colors.orange,
                        ),
                        if (profile.schools.length > 1) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // --- STATS GRID ---
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: [
                  _buildMetricCard(metricsAsync, "Students", (m) => m.totalStudents.toString(), onTap: () {}),
                  _buildMetricCard(metricsAsync, "Staff", (m) => m.totalEmployees.toString(), onTap: () => context.push(AppRouter.staffManager)),
                  _buildMetricCard(metricsAsync, "Present Today", (m) => m.studentAttendance.present.toString(), onTap: () {}),
                  _buildMetricCard(metricsAsync, "Pending Leaves", (m) => m.pendingLeaves.toString(), onTap: () {}),
                ],
              ),

              const SizedBox(height: 24),

              // --- QUICK ACTIONS ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Quick Actions",
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface.withOpacity(0.38),
                      letterSpacing: 1.0,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: Row(
                        children: [
                          Text(
                            _isExpanded ? "Show Less" : "Show More",
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    Row(
                      children: [
                        _ActionTile(icon: Icons.people_outline_rounded, label: "Staff", onTap: () => Navigator.pushNamed(context, '/add-student'),),
                        const SizedBox(width: 10),
                        _ActionTile(icon: Icons.person_add_outlined, label: "Admission", onTap: () => context.push(AppRouter.admission),),
                        const SizedBox(width: 10),
                        _ActionTile(icon: Icons.credit_card_outlined, label: "Fees", onTap: () => Navigator.pushNamed(context, '/add-student'),),
                        const SizedBox(width: 10),
                        _ActionTile(icon: Icons.checklist_rounded, label: "Exams", onTap: () => Navigator.pushNamed(context, '/add-student'),),
                      ],
                    ),
                    if (_isExpanded) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _ActionTile(icon: Icons.class_outlined, label: "Standard", onTap: () => context.push(AppRouter.standards),),
                          const SizedBox(width: 10),
                          _ActionTile(icon: Icons.calendar_today_outlined, label: "Academic", onTap: () => context.push(AppRouter.academicYear),),
                          const SizedBox(width: 10),
                          _ActionTile(icon: Icons.menu_book_outlined, label: "Subjects", onTap: () => context.push(AppRouter.subjects),),
                          const SizedBox(width: 10),
                          _ActionTile(icon: Icons.schedule_rounded, label: "Timetable", onTap: () {},),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 24),

            ],
          ),
        );
      },
    );
  }

  Widget _buildNoSchoolState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.domain_disabled_outlined,
                size: 38,
                color: colorScheme.onSurface.withOpacity(0.25),
              ),
            ),
            const SizedBox(height: 20),
            Text("No School Found", style: textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              "Register a school to unlock your dashboard.",
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
      AsyncValue<SchoolMetrics> metricsAsync,
      String label,
      String Function(SchoolMetrics) selector, 
      {VoidCallback? onTap}
      ) {
    return metricsAsync.when(
      data: (metrics) => _StatCard(
        value: selector(metrics),
        label: label,
        onTap: onTap,
      ),
      loading: () => _StatCard(
        value: "...", // Or a small CircularProgressIndicator
        label: label,
        isLoading: true,
        onTap: onTap,
      ),
      error: (err, _) => _StatCard(
        value: "--",
        label: label,
        onTap: onTap,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;

  const _StatCard({
    required this.value,
    required this.label,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: colorScheme.primary.withOpacity(0.08),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.onSurface.withOpacity(0.07)),
          ),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isLoading
              ? _buildLoadingPlaceholder(colorScheme)
              : Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.4),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    )));
  }

  Widget _buildLoadingPlaceholder(ColorScheme colorScheme) {
    return Container(
      width: 40,
      height: 26,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        elevation: 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: colorScheme.primary.withOpacity(0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.onSurface.withOpacity(0.07),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: colorScheme.onSurface.withOpacity(0.7),
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
