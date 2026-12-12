import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/app_router.dart';
import '../../domain/entities/owner_profile.dart';
import '../providers/owner_profile_controller.dart';
import '../providers/active_school_controller.dart';
import 'package:acadion_mobile_app/core/providers/auth_state_provider.dart';
import 'package:acadion_mobile_app/core/helper/app_dialog.dart';

class MoreTab extends ConsumerWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(ownerProfileProvider);
    final activeSchool = ref.watch(activeSchoolControllerProvider);

    return profileAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) => Center(
        child: Text(
          error.toString(),
          style: const TextStyle(color: Colors.red),
        ),
      ),
      data: (response) {
        final OwnerProfile? profile = response.data;

        return SafeArea(
          child: Column(
            children: [
              // Top Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.white,
                      child: Text(
                        _getInitials(profile),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.user.firstName ?? "Owner",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            profile?.user.email ?? "",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            activeSchool?.name ?? "",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Navigation List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _MoreTile(
                      icon: Icons.calendar_month_rounded,
                      title: 'Academic Year',
                      onTap: () {
                        context.push(AppRouter.academicYear);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.room_preferences_outlined,
                      title: 'Department Settings',
                      onTap: () {
                        context.push(AppRouter.department);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.badge_outlined,
                      title: 'Designation Settings',
                      onTap: () {
                        context.push(AppRouter.designation);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: 'Roles',
                      onTap: () {
                        context.push(AppRouter.roles);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.celebration_outlined,
                      title: 'Holidays & Events',
                      onTap: () {
                        context.push(AppRouter.holidays);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.class_outlined,
                      title: 'Classes / Standards',
                      onTap: () {
                        context.push(AppRouter.standards);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.menu_book_outlined,
                      title: 'Subjects',
                      onTap: () {
                        context.push(AppRouter.subjects);
                      },
                    ),

                    _MoreTile(
                      icon: Icons.schedule_outlined,
                      title: 'Timetable',
                      onTap: () {},
                    ),

                    _MoreTile(
                      icon: Icons.analytics_outlined,
                      title: 'School Metrics',
                      onTap: () {},
                    ),

                    _MoreTile(
                      icon: Icons.quiz_outlined,
                      title: 'Exams',
                      onTap: () {},
                    ),

                    _MoreTile(
                      icon: Icons.groups_outlined,
                      title: 'Staffs',
                      onTap: () {},
                    ),

                    _MoreTile(
                      icon: Icons.school_outlined,
                      title: 'Students',
                      onTap: () {},
                    ),

                    _MoreTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About',
                      onTap: () {},
                    ),

                    const SizedBox(height: 8),

                    _MoreTile(
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      iconColor: Colors.red,
                      textColor: Colors.red,
                      onTap: () async {
                        final confirm = await AppDialog.confirm(
                          context,
                          title: 'Sign Out',
                          message: 'Are you sure you want to sign out?',
                          confirmText: 'Sign Out',
                          cancelText: 'Cancel',
                        );
                        if (confirm) {
                          ref.invalidate(ownerProfileProvider);
                          await ref.read(authStateProvider).logout();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getInitials(OwnerProfile? profile) {
    final name = profile?.user.firstName ?? "";

    if (name.isEmpty) return "O";

    final parts = name.trim().split(" ");

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }
}