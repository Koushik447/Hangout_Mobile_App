import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:acadion_mobile_app/core/router/app_router.dart';
import '../providers/get_staff_controller.dart';
import '../../domain/entities/staff.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(getStaffsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(getStaffsProvider.notifier).refreshStaffs(),
          )
        ],
      ),
      body: staffAsync.when(
        data: (staffs) {
          if (staffs.isEmpty) {
            return Center(
              child: Text(
                'No staff found.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(getStaffsProvider.notifier).refreshStaffs(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: staffs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final staff = staffs[index];
                return _StaffCard(
                  staff: staff,
                  isExpanded: _expandedIndex == index,
                  onToggle: () {
                    setState(() {
                      if (_expandedIndex == index) {
                        _expandedIndex = null;
                      } else {
                        _expandedIndex = index;
                      }
                    });
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  'Failed to load staff list.\n$error',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(getStaffsProvider.notifier).refreshStaffs(),
                  child: const Text('Retry'),
                )
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push(AppRouter.addStaff);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  final Staff staff;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _StaffCard({
    required this.staff,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // TODO: Navigate to staff details screen
                    // Example: context.push('/staff-details', extra: staff);
                  },
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      staff.firstName.isNotEmpty ? staff.firstName[0].toUpperCase() : '?',
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              staff.fullName,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: staff.isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              staff.isActive ? 'Active' : 'Inactive',
                              style: textTheme.labelSmall?.copyWith(
                                color: staff.isActive ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        staff.designationData?.name ?? (staff.designation.isNotEmpty ? staff.designation : 'Staff'),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onToggle,
                  icon: Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                  tooltip: isExpanded ? 'Collapse' : 'Expand',
                )
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Divider(color: colorScheme.onSurface.withOpacity(0.1)),
                        const SizedBox(height: 8),
                        _buildInfoRow(context, Icons.phone_outlined, 'Phone', staff.phone),
                        _buildInfoRow(context, Icons.email_outlined, 'Email', staff.email),
                        _buildInfoRow(context, Icons.badge_outlined, 'Code', staff.employeeCode),
                        _buildInfoRow(context, Icons.cake_outlined, 'DOB', _formatDate(staff.dob)),
                        _buildInfoRow(context, Icons.calendar_today_outlined, 'Joined', _formatDate(staff.joiningDate)),
                        _buildInfoRow(context, Icons.work_outline, 'Type', staff.employmentType.isNotEmpty ? staff.employmentType : 'Full-time'),
                        _buildInfoRow(context, Icons.business_outlined, 'Department', staff.departmentData?.name ?? staff.department),
                        _buildInfoRow(context, Icons.admin_panel_settings_outlined, 'Role', staff.roleData?.name ?? staff.role),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat.yMMMd().format(date);
    } catch (e) {
      return '-';
    }
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurface.withOpacity(0.5)),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.5),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value.isNotEmpty ? value : '-',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
