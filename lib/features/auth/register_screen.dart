import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/location/egypt_governorates.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/san3a_background.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../state/account_controller.dart';

/// Route: AppRoutes.register ('/register') — matches Frame 7.png (Customer) & Frame 15.png (Craftsman).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.repository,
    this.role = UserRole.customer,
  });

  final AuthRepository? repository;
  final UserRole role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  EgyptGovernorate _selectedGovernorate = EgyptGovernorates.all.first;

  AuthRepository get _repo => widget.repository ?? ApiAuthRepository.instance;
  bool get _isProvider => widget.role == UserRole.provider;

  Future<void> _pickGovernorate() async {
    final EgyptGovernorate? picked = await EgyptGovernorates.showPicker(
      context,
      selectedName: _selectedGovernorate.nameEn,
    );
    if (picked != null && mounted) {
      setState(() => _selectedGovernorate = picked);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      final RegisterRequest req = RegisterRequest(
        fullName: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
        role: widget.role,
      );
      String otpTarget = _phone.text.trim().isNotEmpty
          ? _phone.text.trim()
          : _email.text.trim();
      String? otpChannel;
      String? displayContact;
      UserRole registeredRole = widget.role;

      final AuthRepository repo = _repo;
      if (repo is ApiAuthRepository) {
        final RegisterResult res = await repo.registerWithOtp(req);
        otpTarget = res.otpTarget;
        otpChannel = res.otpChannel;
        displayContact = res.otpDestination;
        registeredRole = res.role;
      } else {
        final AppUser user = await repo.register(req);
        AccountController.instance.syncFromUser(user);
      }
      AccountController.instance
          .setCurrentLocation(_selectedGovernorate.toPickedLocation());
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRoutes.otpVerification,
        arguments: <String, Object?>{
          'contact': otpTarget,
          'role': registeredRole,
          'isReset': false,
          if (otpChannel != null) 'otpChannel': otpChannel,
          if (displayContact != null) 'displayContact': displayContact,
        },
      );
    } on AuthException catch (e) {
      AccountController.instance
          .setCurrentLocation(_selectedGovernorate.toPickedLocation());
      if (!mounted) return;
      showMessage(context, e.message, isError: true);
    } catch (e) {
      AccountController.instance
          .setCurrentLocation(_selectedGovernorate.toPickedLocation());
      if (!mounted) return;
      showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: San3aBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const San3aBackButton(),
                  const SizedBox(height: 8),
                  Text(
                    AppL10n.tr('Sign Up'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      children: <InlineSpan>[
                        TextSpan(
                          text: AppL10n.pick('Create your ', 'أنشئ حسابك على '),
                        ),
                        const TextSpan(
                          text: 'SAN3A',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(text: AppL10n.pick(' account', '')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _RegLabel(AppL10n.tr('Full Name')),
                  const SizedBox(height: 6),
                  _RegInput(
                    controller: _name,
                    hint: AppL10n.tr('Enter your full name'),
                    validator: Validators.fullName,
                  ),
                  const SizedBox(height: 14),
                  _RegLabel(AppL10n.tr('Phone Number')),
                  const SizedBox(height: 6),
                  _RegInput(
                    controller: _phone,
                    hint: AppL10n.tr('Enter your phone number'),
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 14),
                  _RegLabel(AppL10n.tr('Email')),
                  const SizedBox(height: 6),
                  _RegInput(
                    controller: _email,
                    hint: AppL10n.tr('Enter your email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 14),
                  _RegLabel(AppL10n.pick('Governorate', 'المحافظة')),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickGovernorate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _selectedGovernorate.localizedName,
                              style: const TextStyle(
                                color: Color(0xFF0F2A23),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _RegLabel(AppL10n.tr('Password')),
                  const SizedBox(height: 6),
                  _RegInput(
                    controller: _password,
                    hint: AppL10n.tr('Create a password'),
                    obscureText: _obscure,
                    validator: Validators.password,
                    suffix: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _RegLabel(AppL10n.tr('Confirm Password')),
                  const SizedBox(height: 6),
                  _RegInput(
                    controller: _confirm,
                    hint: AppL10n.tr('Confirm Password'),
                    obscureText: _obscure,
                    validator: (String? v) =>
                        Validators.confirmPassword(v, _password.text),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: _isProvider
                        ? ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryDark,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    AppL10n.pick('Next >', 'التالي >'),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          )
                        : OutlinedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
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
                                    AppL10n.tr('Create Account'),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Column(
                      children: <Widget>[
                        Text(
                          AppL10n.tr('Already have an account?'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacementNamed(
                            AppRoutes.login,
                            arguments: widget.role,
                          ),
                          child: Text(
                            AppL10n.pick('Login here', 'سجل دخولك هنا'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegLabel extends StatelessWidget {
  const _RegLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _RegInput extends StatelessWidget {
  const _RegInput({
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        color: Color(0xFF0F2A23),
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        errorStyle: const TextStyle(color: Color(0xFFFCA5A5)),
      ),
    );
  }
}
