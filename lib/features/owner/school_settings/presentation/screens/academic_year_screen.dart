import 'package:acadion_mobile_app/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../domain/entities/create_academic_year.dart';
import '../providers/academic_year_controller.dart';

class AcademicYearScreen extends ConsumerWidget {
  const AcademicYearScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final academicYearAsync = ref.watch(academicYearProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Years'),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(AppRouter.createAcademicYear);

        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Year'),
      ),

      body: academicYearAsync.when(
        data: (data) {
          if (data.isEmpty) {
            return _EmptyAcademicYearState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(academicYearProvider);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final academicYear = data[index];

                return _AcademicYearCard(
                  academicYear: academicYear,
                );
              },
            ),
          );
        },

        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 60,
                    color: theme.colorScheme.error,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Something went wrong',
                    style: theme.textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: () {
                      ref.invalidate(academicYearProvider);
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },

        loading: () {
          return const Center(
            child: RepaintBoundary(
              child: CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }
}

class _AcademicYearCard extends StatelessWidget {
  final AcademicYear academicYear;

  const _AcademicYearCard({
    required this.academicYear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Top Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        academicYear.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${_formatDate(academicYear.startDate)}  •  ${_formatDate(academicYear.endDate)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),

                if (academicYear.isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'Current',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 18),

            Divider(
              color: AppColors.lightGray.withOpacity(0.25),
            ),

            const SizedBox(height: 10),

            /// Bottom Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Edit'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.visibility_rounded),
                    label: const Text('View'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _EmptyAcademicYearState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 50,
                color: theme.colorScheme.primary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'No Academic Years Found',
              style: theme.textTheme.headlineMedium,
            ),

            const SizedBox(height: 10),

            Text(
              'Create your first academic year to manage school sessions.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () {
                // Navigate to add academic year
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create Academic Year'),
            ),
          ],
        ),
      ),
    );
  }
}
