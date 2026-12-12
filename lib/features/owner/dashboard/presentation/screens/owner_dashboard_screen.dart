import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/owner_profile_controller.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the main profile provider
    final profileAsync = ref.watch(ownerProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Error: $err"),
                ElevatedButton(
                  onPressed: () => ref.invalidate(ownerProfileProvider),
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
          data: (response) {
            final profile = response.data;
        
            // Safety check if data is null despite success status
            if (profile == null) {
              return const Center(child: Text("Profile data not found"));
            }
        
            // 2. Handle the "No Schools" scenario
            if (profile.schools.isEmpty) {
              return _buildEmptyState(context);
            }
        
            // 3. Main Dashboard Content
            return _buildDashboardBody(context, profile, ref);
          },
        ),
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context, profile, WidgetRef ref) {
    final school = profile.schools.first; // Viewing the first school by default
    final user = profile.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Welcome, ${user.firstName}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(ownerProfileProvider),
              ),
            ],
          ),
          Text(
            "Managing: ${school.name}",
            style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 16),
          ),
          const SizedBox(height: 24),

          // School Info Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.school)),
              title: Text(school.name),
              subtitle: Text("${school.address.city}, ${school.address.state}"),
              trailing: Icon(
                school.isVerified ? Icons.verified : Icons.pending,
                color: school.isVerified ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary,
              ),
            ),
          ),

          const SizedBox(height: 32),
          const Text(
            "Quick Actions",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          // Grid of features
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildFeatureTile(
                context,
                "Staff Management",
                Icons.people,
                Theme.of(context).colorScheme.primary,
              ),
              _buildFeatureTile(
                context,
                "Student Admission",
                Icons.person_add,
                Theme.of(context).colorScheme.secondary,
              ),
              _buildFeatureTile(
                context,
                "Fee Records",
                Icons.payments,
                Theme.of(context).colorScheme.primary,
              ),
              _buildFeatureTile(
                context,
                "Exam Results",
                Icons.assignment,
                Theme.of(context).colorScheme.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_business_outlined,
              size: 80,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            const SizedBox(height: 16),
            const Text(
              "No School Registered",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "You haven't added any schools to your account yet.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to Register School Screen
              },
              child: const Text("Register My School"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile(
    BuildContext context,
    String title,
    IconData icon,
    Color color,) {
    return InkWell(
      onTap: () {
        // Handle navigation to sub-features
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
