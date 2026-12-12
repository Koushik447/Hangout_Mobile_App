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

class MeetlyWelcomeScreen extends ConsumerWidget {
  const MeetlyWelcomeScreen({super.key});

  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);
  static const Color _teal = Color(0xFF0D6E5E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(meetlyAuthProvider);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand header
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: _coral,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'meetly',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  if (Appconfig.useDummyData)
                    TextButton(
                      onPressed: authState.isLoading
                          ? null
                          : () async {
                              final ok = await ref
                                  .read(meetlyAuthProvider.notifier)
                                  .loginAsDummyUser();
                              if (ok && context.mounted) {
                                context.go(AppRouter.home);
                              }
                            },
                      child: const Text(
                        'Demo User →',
                        style: TextStyle(
                          color: _coral,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),

              const Spacer(),

              // 3-card fan illustration + hangout pill
              Center(
                child: SizedBox(
                  height: 250,
                  width: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.rotate(
                        angle: -0.14,
                        child: Transform.translate(
                          offset: const Offset(-42, 10),
                          child: _CardPreview(
                            imageAsset: 'assets/images/female_priya.jpg',
                            colors: const [
                              Color(0xFFF2A499),
                              Color(0xFFD96F7B),
                            ],
                            width: 135,
                            height: 195,
                          ),
                        ),
                      ),
                      Transform.rotate(
                        angle: 0.14,
                        child: Transform.translate(
                          offset: const Offset(42, 10),
                          child: _CardPreview(
                            imageAsset: 'assets/images/male_rohan.jpg',
                            colors: const [
                              Color(0xFF79C4C0),
                              Color(0xFF3E77B6),
                            ],
                            width: 135,
                            height: 195,
                          ),
                        ),
                      ),
                      _CardPreview(
                        imageAsset: 'assets/images/female_ananya.jpg',
                        colors: const [
                          Color(0xFFF0AD4E),
                          Color(0xFFE0572A),
                        ],
                        width: 150,
                        height: 215,
                      ),
                      Positioned(
                        bottom: 18,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: _teal,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Movie night · Sat 7:30 PM',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              const Text(
                'Swipe. Match.\nHang out.',
                style: TextStyle(
                  fontSize: 34,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Meet people with a quick swipe, or join a plan: a movie, dinner, a trek.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 28),

              // Continue with phone
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _coral,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  onPressed: authState.isLoading
                      ? null
                      : () => _showPhoneSheet(context, ref),
                  child: const Text(
                    'Continue with phone',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Google & Apple buttons
              Row(
                children: [
                  Expanded(
                    child: _SocialButton(
                      label: 'Google',
                      onTap: authState.isLoading
                          ? null
                          : () async {
                              final ok = await ref
                                  .read(meetlyAuthProvider.notifier)
                                  .loginAsDummyUser();
                              if (ok && context.mounted) {
                                context.go(AppRouter.home);
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SocialButton(
                      label: 'Apple',
                      onTap: authState.isLoading
                          ? null
                          : () async {
                              final ok = await ref
                                  .read(meetlyAuthProvider.notifier)
                                  .loginAsDummyUser();
                              if (ok && context.mounted) {
                                context.go(AppRouter.home);
                              }
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Center(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      color: _muted,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(
                        text: 'You must be 18 or older. By continuing you accept our\n',
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push(
                                AppRouter.legalDocument,
                                extra: LegalDocumentType.termsOfService,
                              ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push(
                                AppRouter.legalDocument,
                                extra: LegalDocumentType.privacyPolicy,
                              ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  void _showPhoneSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return _PhoneInputSheet(
          onSendOtp: (phone) async {
            final ok =
                await ref.read(meetlyAuthProvider.notifier).sendOtp(phone);
            if (!sheetCtx.mounted) return;
            if (ok) {
              Navigator.of(sheetCtx).pop();
              if (context.mounted) context.push(AppRouter.meetlyOtp);
            } else {
              final err = ref.read(meetlyAuthProvider).error;
              if (err != null) {
                ScaffoldMessenger.of(sheetCtx).showSnackBar(
                  SnackBar(content: Text(err)),
                );
              }
            }
          },
          onPasswordLogin: (phone, password) async {
            final target = await ref
                .read(meetlyAuthProvider.notifier)
                .loginWithPassword(phone: phone, password: password);
            if (!sheetCtx.mounted) return;
            if (target != null) {
              Navigator.of(sheetCtx).pop();
              if (context.mounted) {
                context.go(
                  target == AuthRouteTarget.home
                      ? AppRouter.home
                      : AppRouter.meetlyProfileSetup,
                );
              }
            } else {
              final err = ref.read(meetlyAuthProvider).error;
              if (err != null) {
                ScaffoldMessenger.of(sheetCtx).showSnackBar(
                  SnackBar(content: Text(err)),
                );
              }
            }
          },
        );
      },
    );
  }
}

class _PhoneInputSheet extends StatefulWidget {
  final Future<void> Function(String phone) onSendOtp;
  final Future<void> Function(String phone, String password) onPasswordLogin;

  const _PhoneInputSheet({
    required this.onSendOtp,
    required this.onPasswordLogin,
  });

  @override
  State<_PhoneInputSheet> createState() => _PhoneInputSheetState();
}

class _PhoneInputSheetState extends State<_PhoneInputSheet> {
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  late final TextEditingController _controller;
  late final TextEditingController _passwordController;
  bool _usePasswordMode = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: Appconfig.useDummyData ? MeetlyAuthRepo.dummyPhone : '',
    );
    _passwordController = TextEditingController();
    if (_controller.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestPhoneHint(silent: true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _requestPhoneHint({bool silent = false}) async {
    try {
      final hint = await SmsAutoFill().hint;
      if (!mounted) return;
      if (hint != null && hint.isNotEmpty) {
        _controller.text = hint;
        _controller.selection = TextSelection.collapsed(offset: hint.length);
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SIM phone hint unavailable on this device.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isSubmitting;

    return PopScope(
      canPop: !isBusy,
      child: AbsorbPointer(
        absorbing: isBusy,
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _usePasswordMode ? 'Log in with password' : 'Enter your phone number',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _usePasswordMode
                ? 'Enter your phone number and password.'
                : 'We’ll send a 6-digit verification code to your phone.',
            style: const TextStyle(fontSize: 13, color: _muted),
          ),
          const SizedBox(height: 16),
          AutofillGroup(
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              cursorColor: _coral,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: '+91 98765 43210',
                hintStyle: const TextStyle(color: Color(0xFF9A94A3)),
                suffixIcon: IconButton(
                  tooltip: 'Autofill phone number',
                  onPressed: () => _requestPhoneHint(silent: false),
                  icon: const Icon(
                    Icons.contact_phone_outlined,
                    color: _coral,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _coral, width: 1.5),
                ),
              ),
            ),
          ),
          if (_usePasswordMode) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              cursorColor: _coral,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Password',
                hintStyle: const TextStyle(color: Color(0xFF9A94A3)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _coral, width: 1.5),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _coral,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _coral.withValues(alpha: 0.78),
                disabledForegroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: isBusy
                  ? null
                  : () async {
                      final phone = _controller.text.trim();
                      if (phone.isEmpty) return;
                      TextInput.finishAutofillContext();
                      setState(() => _isSubmitting = true);
                      try {
                        if (_usePasswordMode) {
                          await widget.onPasswordLogin(
                            phone,
                            _passwordController.text,
                          );
                        } else {
                          await widget.onSendOtp(phone);
                        }
                      } finally {
                        if (mounted) setState(() => _isSubmitting = false);
                      }
                    },
              child: isBusy
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Sending...',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      _usePasswordMode ? 'Log in' : 'Send code',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () =>
                  setState(() => _usePasswordMode = !_usePasswordMode),
              child: Text(
                _usePasswordMode
                    ? 'Use OTP verification instead'
                    : 'Existing user? Log in with password',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _CardPreview extends StatelessWidget {
  final String imageAsset;
  final List<Color> colors;
  final double width;
  final double height;

  const _CardPreview({
    required this.imageAsset,
    required this.colors,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        imageAsset,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _SocialButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1B1724),
          side: const BorderSide(color: Color(0xFFE2DBD2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
