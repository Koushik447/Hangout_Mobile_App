import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/get_department_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/widgets/department_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/app_router.dart';

class DepartmentsScreen extends ConsumerWidget {
  const DepartmentsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    return ref.refresh(getDepartmentProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departmentController = ref.watch(getDepartmentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Departments")),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: departmentController.when(
          data: (data) {
            if (data.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(child: Text("No departments found.")),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: data.length,
              itemBuilder: (context, index) {
                print("department length ${data.length}");
                final department = data[index];
                return DepartmentCard(department: department);
              },
            );
          },
          error: (error, stackTrace) {
            return ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          "Something went wrong",
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error.toString(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _refresh(ref),
                          icon: const Icon(Icons.refresh),
                          label: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () {
            return ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton(
          onPressed: () {
            context.push(AppRouter.createDepartment);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}