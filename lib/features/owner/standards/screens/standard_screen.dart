import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/standard_provider.dart';
import 'create_standard_screen.dart' as acadion_create_standard;

class StandardScreen extends ConsumerWidget {
  const StandardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standardsAsyncValue = ref.watch(standardsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Standards & Sections'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(standardsListProvider);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const acadion_create_standard.CreateStandardScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: standardsAsyncValue.when(

        data: (response) {
          if (!response.success) {
            return Center(
              child: Text(
                response.message,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final standards = response.data ?? [];
          if (standards.isEmpty) {
            return const Center(
              child: Text('No standards found.'),
            );
          }

          return ListView.builder(
            itemCount: standards.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final standard = standards[index];
              final sections = standard.sections ?? [];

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
                            standard.name ?? 'Unknown Standard',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (standard.isActive == false)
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
                        standard.description ?? 'No description',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const Divider(height: 24),
                      const Text(
                        'Sections',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (sections.isEmpty)
                        const Text(
                          'No sections available',
                          style: TextStyle(fontStyle: FontStyle.italic),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: sections.length,
                          itemBuilder: (context, sectionIndex) {
                            final section = sections[sectionIndex];
                            return Card(
                              elevation: 1,
                              color: section.isActive == true ? Colors.white : Colors.grey.shade50,
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade200),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: section.isActive == true ? Colors.blue.shade50 : Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          section.name ?? '',
                                          style: TextStyle(
                                            color: section.isActive == true ? Colors.blue.shade700 : Colors.grey.shade600,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Section ${section.name ?? ''}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              if (section.capacity != null) ...[
                                                Icon(Icons.people_outline, size: 14, color: Colors.grey.shade600),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${section.capacity} capacity',
                                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                ),
                                                const SizedBox(width: 12),
                                              ],
                                              if (section.classTeacher != null && section.classTeacher!.isNotEmpty) ...[
                                                Icon(Icons.person_outline, size: 14, color: Colors.grey.shade600),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    'Teacher: ${section.classTeacher}',
                                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ] else ...[
                                                Text(
                                                  'No class teacher assigned',
                                                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                                                ),
                                              ]
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (section.isActive == false)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text('Inactive', style: TextStyle(fontSize: 10, color: Colors.red)),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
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
