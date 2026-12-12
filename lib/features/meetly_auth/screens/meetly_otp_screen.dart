import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../../core/config/appConfig.dart';
import '../../../core/router/app_router.dart';
import '../models/legal_document_type.dart';
import '../providers/meetly_auth_provider.dart';
import '../repo/meetly_auth_repo.dart';

class MeetlyOtpScreen extends ConsumerStatefulWidget {
  const MeetlyOtpScreen({super.key});

  @override
  ConsumerState<MeetlyOtpScreen> createState() => _MeetlyOtpScreenState();
}

class _MeetlyOtpScreenState extends ConsumerState<MeetlyOtpScreen>
    with CodeAutoFill {
  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(
      text: Appconfig.useDummyData ? MeetlyAuthRepo.dummyOtp[index] : '',
    ),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _acceptedTerms = true;
  Timer? _resendTimer;
  int _secondsRemaining = 30;
  int _attemptsLeft = 3;

  @override
  void initState() {
    super.initState();
    _startSmsListener();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _resendCode() async {
    if (_secondsRemaining > 0 || _attemptsLeft <= 0) return;
    final phone = ref.read(meetlyAuthProvider).pendingPhone;
    final ok = await ref.read(meetlyAuthProvider.notifier).sendOtp(phone);
    if (!mounted) return;
    if (ok) {
      setState(() => _attemptsLeft--);
      _startResendTimer();
      _startSmsListener();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('New code sent to $phone')),
      );
    }
  }

  void _startSmsListener() {
    try {
      listenForCode();
    } catch (_) {
      // SMS Retriever is only active on supported Android devices.
    }
  }

  @override
  void codeUpdated() {
    final incoming = code ?? '';
    final digits = incoming.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty || !mounted) return;
    _fillOtpDigits(digits);
    if (digits.length >= 6 && _acceptedTerms) {
      _submit();
    }
  }

  void _fillOtpDigits(String rawDigits) {
    final digits = rawDigits.replaceAll(RegExp(r'\D'), '');
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = i < digits.length ? digits[i] : '';
    }
    if (digits.length >= 6) {
      _focusNodes[5].unfocus();
      TextInput.finishAutofillContext();
    } else if (digits.isNotEmpty) {
      _focusNodes[digits.length].requestFocus();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _submit() async {
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms to continue.')),
      );
      return;
    }
    TextInput.finishAutofillContext();
    final target = await ref.read(meetlyAuthProvider.notifier).verifyOtp(_otp);
    if (target != null && mounted) {
      context.go(AppRouter.meetlyProfileSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(meetlyAuthProvider);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.chevron_left, size: 28, color: _ink),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 16),
              const Text(
                'Enter the code',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a 6-digit code to ${authState.pendingPhone}.',
                style: const TextStyle(fontSize: 15, color: _muted),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Text(
                      'Change number',
                      style: TextStyle(
                        fontSize: 14,
                        color: _ink,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (authState.devOtp != null && authState.devOtp!.isNotEmpty)
                    GestureDetector(
                      onTap: () => _fillOtpDigits(authState.devOtp!),
                      child: Text(
                        'Dev OTP: ${authState.devOtp}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _coral,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else if (Appconfig.useDummyData)
                    GestureDetector(
                      onTap: () => _fillOtpDigits(MeetlyAuthRepo.dummyOtp),
                      child: const Text(
                        'Autofill dummy OTP',
                        style: TextStyle(
                          fontSize: 13,
                          color: _coral,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),

              // 6-digit OTP row with OS & SMS autofill support
              AutofillGroup(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 48,
                      height: 56,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        cursorColor: _coral,
                        autofillHints: index == 0
                            ? const [AutofillHints.oneTimeCode]
                            : null,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFD8D1C7),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: _coral,
                              width: 1.8,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          if (value.length > 1) {
                            _fillOtpDigits(value);
                            return;
                          }
                          if (value.isNotEmpty && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (value.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_secondsRemaining > 0)
                    Text(
                      'Resend code in 0:${_secondsRemaining.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 13, color: _muted),
                    )
                  else if (_attemptsLeft > 0)
                    GestureDetector(
                      onTap: authState.isLoading ? null : _resendCode,
                      child: const Text(
                        'Resend code',
                        style: TextStyle(
                          fontSize: 13,
                          color: _coral,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    )
                  else
                    const Text(
                      'No resend attempts left',
                      style: TextStyle(fontSize: 13, color: _muted),
                    ),
                  Text(
                    '$_attemptsLeft ${_attemptsLeft == 1 ? 'attempt' : 'attempts'} left',
                    style: const TextStyle(fontSize: 13, color: _muted),
                  ),
                ],
              ),
              if (authState.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  authState.error!,
                  style: const TextStyle(color: _coral, fontSize: 13),
                ),
              ],

              const Spacer(),

              // Terms checkbox
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _acceptedTerms,
                    activeColor: _coral,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) =>
                        setState(() => _acceptedTerms = val ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: _ink,
                          ),
                          children: [
                            const TextSpan(
                              text: 'I am 18 or older, and I accept the ',
                            ),
                            TextSpan(
                              text: 'Terms of Service',
                              style: const TextStyle(
                                color: _coral,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => context.push(
                                      AppRouter.legalDocument,
                                      extra: LegalDocumentType.termsOfService,
                                    ),
                            ),
                            const TextSpan(text: ', '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: const TextStyle(
                                color: _coral,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => context.push(
                                      AppRouter.legalDocument,
                                      extra: LegalDocumentType.privacyPolicy,
                                    ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Community Guidelines',
                              style: const TextStyle(
                                color: _coral,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => context.push(
                                      AppRouter.legalDocument,
                                      extra: LegalDocumentType
                                          .communityGuidelines,
                                    ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _coral,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _coral.withValues(alpha: 0.78),
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  onPressed: authState.isLoading ? null : _submit,
                  child: authState.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Verify and continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'One account per verified phone number.',
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
