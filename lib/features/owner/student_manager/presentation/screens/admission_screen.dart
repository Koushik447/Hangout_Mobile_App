import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/router/app_router.dart';
// Import your tab widgets
import '../providers/admission_form_provider.dart';
import '../providers/add_student_provider.dart';
import 'admission_success_screen.dart';
import 'helper_widgets/admission_academic_info.dart';
import 'helper_widgets/admission_medical_&address.dart';
import 'helper_widgets/admission_parent_info.dart';
import 'helper_widgets/admission_personal_info.dart';

class AdmissionScreen extends ConsumerStatefulWidget {
  const AdmissionScreen({super.key});

  @override
  ConsumerState<AdmissionScreen> createState() => _AdmissionScreenState();
}

class _AdmissionScreenState extends ConsumerState<AdmissionScreen> {

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _currentStep = 0;
  final PageController _pageController = PageController();

  void _nextStep() {
    if (_currentStep == 0) {
      final studentData = ref.read(studentFormStateProvider);
      List<String> missingFields = [];
      
      if (studentData.firstName.trim().isEmpty) missingFields.add("First Name");
      if (studentData.gender.trim().isEmpty) missingFields.add("Gender");
      if (studentData.religion.trim().isEmpty) missingFields.add("Religion");
      if (studentData.aadhaarNumber == null || studentData.aadhaarNumber!.trim().isEmpty) {
        missingFields.add("Aadhaar");
      }

      if (missingFields.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Please fill mandatory fields: ${missingFields.join(', ')}"),
            backgroundColor: Colors.red,
          ),
        );
        return; // Prevent moving to next stage
      }
    }

    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // --- SUBMISSION LOGIC ---
  void _submitForm() async {
    final studentData = ref.read(studentFormStateProvider);

    // We only check for absolute bare minimums (like First Name)
    if (studentData.firstName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("At least a First Name is required to save."),
        ),
      );
      // Optionally jump back to step 0
      _pageController.jumpToPage(0);
      return;
    }

    await ref
        .read(studentRegistrationControllerProvider.notifier)
        .registerStudent(studentData);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 1. Listen for success/error to show Snackbars or Navigate
    ref.listen(studentRegistrationControllerProvider, (previous, next) {
      if (!next.isLoading && next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: Colors.red,
          ),
        );
      } else if (previous != null && previous.isLoading && !next.isLoading && !next.hasError) {
        final finalData = ref.read(studentFormStateProvider);

        context.pushReplacement(
          AppRouter.admissionSuccess,
          extra: "${finalData.firstName} ${finalData.lastName}",
        );
      }
    });

    // 2. Watch loading state for the button
    final registrationState = ref.watch(studentRegistrationControllerProvider);
    final isLoading = registrationState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text("New Student Admission"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: _buildProgressBar(colorScheme),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentStep = index),
        children: const [
          PersonalInfoStep(),
          ParentInfoStep(),
          AddressMedicalStep(),
          AcademicStep(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: _buildBottomAction(colorScheme, isLoading),
      ),
    );
  }

  Widget _buildProgressBar(ColorScheme colorScheme) {
    return LinearProgressIndicator(
      value: (_currentStep + 1) / 4,
      backgroundColor: colorScheme.surfaceVariant,
      valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
    );
  }

  Widget _buildBottomAction(ColorScheme colorScheme, bool isLoading) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : _prevStep,
                child: const Text("Back"),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : (_currentStep == 3 ? _submitForm : _nextStep),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_currentStep == 3 ? "Submit Admission" : "Continue"),
            ),
          ),
        ],
      ),
    );
  }
}
