import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subject_provider.dart';
import 'create_subject_screen.dart';

import 'package:acadion_mobile_app/features/owner/dashboard/presentation/providers/active_school_controller.dart';

class SubjectScreen extends ConsumerWidget {
  final String? schoolId;

  const SubjectScreen({Key? key, this.schoolId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSchool = ref.watch(activeSchoolControllerProvider);
    final effectiveSchoolId = schoolId ?? activeSchool?.id;
    final subjectsAsyncValue = ref.watch(subjectsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(subjectsListProvider.notifier).refresh(schoolId: effectiveSchoolId);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (effectiveSchoolId != null) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CreateSubjectScreen(schoolId: effectiveSchoolId),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('School ID is missing.')),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
      body: subjectsAsyncValue.when(
        data: (response) {
          if (!response.success) {
            return Center(
              child: Text(
                response.message,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final subjects = response.data ?? [];
          if (subjects.isEmpty) {
            return const Center(
              child: Text('No subjects found.'),
            );
          }

          return ListView.builder(
            itemCount: subjects.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final subject = subjects[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            subject.name ?? 'Unknown Subject',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (subject.isActive == false)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Inactive',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Code: ${subject.code ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Type: ${subject.type ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
