import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/san3a_background.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../state/account_controller.dart';
import '../../state/bookings_controller.dart';
import '../../state/chat_controller.dart';

/// Route: AppRoutes.otpVerification ('/otp') — matches OTP.png / OTP-1.png.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.contact = '+20 10 1234 5678',
    this.role = UserRole.customer,
    this.isReset = false,
    this.otpChannel,
    this.displayContact,
  });

  final String contact;
  final UserRole role;
  final bool isReset;
  final String? otpChannel;
  final String? displayContact;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<String> _digits = <String>['', '', '', ''];
  int _seconds = 45;
  Timer? _timer;
  bool _isLoading = false;

  int get _activeIndex {
    final int idx = _digits.indexWhere((String d) => d.isEmpty);
    return idx == -1 ? 3 : idx;
  }

  bool get _isComplete => _digits.every((String d) => d.isNotEmpty);

  bool get _isEmailChannel =>
      widget.otpChannel == 'email' ||
      (widget.displayContact ?? widget.contact).contains('@');

  bool get _isWhatsappChannel => widget.otpChannel == 'whatsapp';

  String get _shownTarget => widget.displayContact ?? widget.contact;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onKeyTap(String key) {
    setState(() {
      final int idx = _digits.indexWhere((String d) => d.isEmpty);
      if (idx != -1) {
        _digits[idx] = key;
      }
    });
  }

  void _onBackspace() {
    setState(() {
      for (int i = _digits.length - 1; i >= 0; i--) {
        if (_digits[i].isNotEmpty) {
          _digits[i] = '';
          break;
        }
      }
    });
  }

  Future<void> _resend() async {
    if (_seconds > 0 || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      final int cooldown = await ApiAuthRepository.instance.resendOtp(
        target: widget.contact,
        purpose: widget.isReset ? 'reset_password' : 'verify_account',
      );
      if (!mounted) return;
      _seconds = cooldown;
      _startTimer();
      showMessage(
        context,
        _isEmailChannel
            ? AppL10n.pick(
                'A new code has been sent to your email.',
                'تم إرسال رمز جديد إلى بريدك الإلكتروني.',
              )
            : _isWhatsappChannel
                ? AppL10n.pick(
                    'A new code has been sent via WhatsApp.',
                    'تم إرسال رمز جديد عبر واتساب.',
                  )
                : AppL10n.pick(
                    'A new verification code has been sent.',
                    'تم إرسال رمز تأكيد جديد.',
                  ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<String?> _askNewPassword() async {
    final TextEditingController passCtrl = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(AppL10n.pick('Set New Password', 'تعيين كلمة مرور جديدة')),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: passCtrl,
            obscureText: true,
            validator: Validators.password,
            decoration: InputDecoration(
              hintText: AppL10n.pick('Min 8 chars (letter + number)', '8 أحرف على الأقل'),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppL10n.pick('Cancel', 'إلغاء')),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, passCtrl.text);
              }
            },
            child: Text(AppL10n.pick('Reset Password', 'تحديث كلمة المرور')),
          ),
        ],
      ),
    );
  }

  Future<void> _verify() async {
    if (!_isComplete) {
      showMessage(
        context,
        AppL10n.pick(
          'Please enter the 4-digit verification code.',
          'يرجى إدخال رمز التحقق المكون من 4 أرقام.',
        ),
        isError: true,
      );
      return;
    }
    final String code = _digits.join();

    if (widget.isReset) {
      final String? newPassword = await _askNewPassword();
      if (newPassword == null || !mounted) return;
      setState(() => _isLoading = true);
      try {
        await ApiAuthRepository.instance.resetPassword(
          identifier: widget.contact,
          code: code,
          newPassword: newPassword,
        );
        if (!mounted) return;
        showMessage(
          context,
          AppL10n.pick(
            'Password updated! Please log in with your new credentials.',
            'تم تحديث كلمة المرور! يرجى تسجيل الدخول ببياناتك الجديدة.',
          ),
        );
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (Route<dynamic> _) => false,
        );
      } on AuthException catch (e) {
        if (!mounted) return;
        showMessage(context, e.message, isError: true);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final AppUser? user = await ApiAuthRepository.instance.verifyOtp(
        target: widget.contact,
        code: code,
        purpose: 'verify_account',
      );
      if (!mounted) return;
      if (user != null) {
        AccountController.instance.syncFromUser(user);
        unawaited(AccountController.instance.loadFromBackend());
        if (user.role == UserRole.customer) {
          unawaited(BookingsController.instance.load());
        }
        unawaited(ChatController.instance.loadThreads());
      }
      final UserRole effectiveRole = user?.role ?? widget.role;
      if (effectiveRole == UserRole.provider) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.chooseCraft,
          (Route<dynamic> _) => false,
        );
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (Route<dynamic> _) => false,
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final String ss = (_seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      body: San3aBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        San3aBackButton(),
                        Spacer(),
                        Icon(
                          Icons.edit_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        Spacer(),
                        SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isEmailChannel
                          ? AppL10n.pick(
                              'Verify your email',
                              'تأكيد البريد الإلكتروني',
                            )
                          : AppL10n.pick('Verify your number', 'تحقق من رقمك'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isEmailChannel
                          ? AppL10n.pick(
                              'Enter the 4-digit verification code sent to your email',
                              'أدخل رمز التأكيد المكون من 4 أرقام المرسل إلى بريدك الإلكتروني',
                            )
                          : _isWhatsappChannel
                              ? AppL10n.pick(
                                  'Enter the 4-digit WhatsApp verification code sent to',
                                  'أدخل رمز التأكيد المكون من 4 أرقام المرسل عبر واتساب إلى',
                                )
                              : AppL10n.tr('Enter the 4-digit code sent to'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (_isEmailChannel || _isWhatsappChannel) ...<Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: (_isEmailChannel
                                      ? AppColors.primary
                                      : const Color(0xFF16A34A))
                                  .withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: (_isEmailChannel
                                        ? AppColors.primary
                                        : const Color(0xFF22C55E))
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  _isEmailChannel
                                      ? Icons.email_rounded
                                      : Icons.chat_rounded,
                                  color: _isEmailChannel
                                      ? AppColors.primary
                                      : const Color(0xFF4ADE80),
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _isEmailChannel
                                      ? AppL10n.pick('Email', 'إيميل')
                                      : AppL10n.pick('WhatsApp', 'واتساب'),
                                  style: TextStyle(
                                    color: _isEmailChannel
                                        ? AppColors.primary
                                        : const Color(0xFF4ADE80),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              _shownTarget,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List<Widget>.generate(4, (int i) {
                        final bool isActive = i == _activeIndex && !_isComplete;
                        return Container(
                          width: 68,
                          height: 70,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.mintChipBg
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: isActive
                                ? Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _digits[i].isNotEmpty
                                ? _digits[i]
                                : (isActive ? '|' : ''),
                            style: TextStyle(
                              color: isActive
                                  ? AppColors.primary
                                  : const Color(0xFF1F2937),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                      }),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: GestureDetector(
                        onTap: _seconds == 0 ? _resend : null,
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 14,
                            ),
                            children: <InlineSpan>[
                              TextSpan(
                                text: _seconds == 0
                                    ? AppL10n.pick('Resend code ', 'إعادة إرسال الرمز ')
                                    : AppL10n.pick('Resend code in ', 'إعادة إرسال الرمز خلال '),
                              ),
                              if (_seconds > 0)
                                TextSpan(
                                  text: '$mm:$ss',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : _verify,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _isComplete
                              ? AppColors.primaryDark
                              : Colors.white,
                          foregroundColor: _isComplete
                              ? Colors.white
                              : AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              )
                            : Text(
                                AppL10n.tr('Verify'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Custom white keypad matching OTP.png
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F6F8),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _KeypadRow(
                      keys: const <String>['1', '2', '3'],
                      onTap: _onKeyTap,
                    ),
                    const SizedBox(height: 10),
                    _KeypadRow(
                      keys: const <String>['4', '5', '6'],
                      onTap: _onKeyTap,
                    ),
                    const SizedBox(height: 10),
                    _KeypadRow(
                      keys: const <String>['7', '8', '9'],
                      onTap: _onKeyTap,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        const Expanded(child: SizedBox()),
                        Expanded(
                          child: _KeyButton(
                            label: '0',
                            onTap: () => _onKeyTap('0'),
                          ),
                        ),
                        Expanded(
                          child: IconButton(
                            onPressed: _onBackspace,
                            icon: const Icon(
                              Icons.backspace_outlined,
                              color: Color(0xFF94A3B8),
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeypadRow extends StatelessWidget {
  const _KeypadRow({required this.keys, required this.onTap});

  final List<String> keys;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: keys
          .map(
            (String k) => Expanded(
              child: _KeyButton(label: k, onTap: () => onTap(k)),
            ),
          )
          .toList(),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0F2A23),
            fontSize: 23,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
