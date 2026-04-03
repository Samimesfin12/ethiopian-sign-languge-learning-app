import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../i18n/translations.dart';
import '../../state/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const LoginScreen({super.key, required this.onAuthenticated});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  AppLanguage _uiLanguage = AppLanguage.en;
  String _mode = 'signin'; // signin | signup | forgot | reset

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _signupNameController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _resetEmailController = TextEditingController();
  final _resetCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();

  bool _resetSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _signupNameController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
    _confirmPasswordController.dispose();
    _resetEmailController.dispose();
    _resetCodeController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  String _t(String en, String am) {
    return _uiLanguage == AppLanguage.en ? en : am;
  }

  Future<void> _handleSignIn(AuthController auth) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) return;

    final ok = await auth.login(email, password);
    if (!ok) return;

    widget.onAuthenticated();
  }

  Future<void> _handleSignUp(AuthController auth) async {
    final name = _signupNameController.text.trim();
    final email = _signupEmailController.text.trim();
    final password = _signupPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || password != confirm) return;

    final ok = await auth.signup(
      email: email,
      password: password,
      fullName: name,
      language: _uiLanguage,
    );
    if (!ok) return;

    widget.onAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryGreen, AppColors.darkerGreen],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      _LangChip(
                        label: 'EN',
                        active: _uiLanguage == AppLanguage.en,
                        onTap: () => setState(() => _uiLanguage = AppLanguage.en),
                      ),
                      _LangChip(
                        label: 'አማ',
                        active: _uiLanguage == AppLanguage.am,
                        onTap: () => setState(() => _uiLanguage = AppLanguage.am),
                      ),
                    ],
                  ),
                ),
              ),
              if (_mode != 'signin')
                Positioned(
                  top: 12,
                  left: 12,
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        _mode = 'signin';
                        _resetSent = false;
                      });
                    },
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    iconSize: 22,
                    tooltip: 'Back',
                  ),
                ),
              ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Center(
                        child: Text('👋', style: TextStyle(fontSize: 54)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      _t('Welcome to', 'እንኳን ደህና መጡ ወደ'),
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      'miliketapp',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      _uiLanguage == AppLanguage.en
                          ? 'Learn Ethiopian Sign Language at your own pace'
                          : 'የኢትዮጵያ የምልክት ቋንቋን በራስዎ ፍጥነት ይማሩ',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ======= SIGN IN =======
                  if (_mode == 'signin') ...[
                    _AuthCard(
                      title: _t('Sign In', 'ግባ'),
                      child: Column(
                        children: [
                          _Field(label: _t('Email', 'ኢሜይል'), controller: _emailController),
                          const SizedBox(height: 12),
                          _Field(
                            label: _t('Password', 'የይለፍ ቃል'),
                            controller: _passwordController,
                            obscureText: true,
                            onSubmitted: () => _handleSignIn(auth),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => setState(() => _mode = 'forgot'),
                              child: Text(
                                _t('Forgot password?', 'የይለፍ ቃል ረሱት?'),
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.yellow,
                          foregroundColor: AppColors.textDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        onPressed: () => _handleSignIn(auth),
                        child: Text(_t('Sign In', 'ግባ')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() => _mode = 'signup'),
                      child: Text(
                        _uiLanguage == AppLanguage.en
                            ? "Don't have an account? Sign Up"
                            : 'መለያ የለዎትም? ይመዝገቡ',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],

                  // ======= SIGN UP =======
                  if (_mode == 'signup') ...[
                    _AuthCard(
                      title: _t('Create Account', 'መለያ ይፍጠሩ'),
                      child: Column(
                        children: [
                          _Field(label: _t('Full Name', 'ሙሉ ስም'), controller: _signupNameController),
                          const SizedBox(height: 12),
                          _Field(label: _t('Email', 'ኢሜይል'), controller: _signupEmailController),
                          const SizedBox(height: 12),
                          _Field(
                            label: _t('Password', 'የይለፍ ቃል'),
                            controller: _signupPasswordController,
                            obscureText: true,
                          ),
                          const SizedBox(height: 12),
                          _Field(
                            label: _t('Confirm Password', 'የይለፍ ቃል ያረጋግጡ'),
                            controller: _confirmPasswordController,
                            obscureText: true,
                            onSubmitted: () => _handleSignUp(auth),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.yellow,
                          foregroundColor: AppColors.textDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        onPressed: () => _handleSignUp(auth),
                        child: Text(_t('Sign Up & Start Learning', 'ይመዝገቡ & መማር ይጀምሩ')),
                      ),
                    ),
                  ],

                  // ======= FORGOT / RESET (placeholder) =======
                  if (_mode == 'forgot') ...[
                    _AuthCard(
                      title: _t('Forgot Password?', 'የይለፍ ቃል ረሱት?'),
                      child: Column(
                        children: [
                          _Field(
                            label: _t('Email', 'ኢሜይል'),
                            controller: _resetEmailController,
                            onSubmitted: () => setState(() => _resetSent = true),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => setState(() => _resetSent = true),
                            child: Text(_t('Send Reset Code', 'ኮድ ላክ')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_resetSent)
                      _AuthCard(
                        title: _t('Reset Password (Demo)', 'የይለፍ ቃል ዳግም ያስጀምሩ (Demo)'),
                        child: Column(
                          children: [
                            _Field(label: _t('Reset Code', 'ኮድ'), controller: _resetCodeController),
                            const SizedBox(height: 12),
                            _Field(
                              label: _t('New Password', 'አዲስ የይለፍ ቃል'),
                              controller: _newPasswordController,
                              obscureText: true,
                            ),
                            const SizedBox(height: 12),
                            _Field(
                              label: _t('Confirm New Password', 'አዲስ የይለፍ ቃል ያረጋግጡ'),
                              controller: _confirmNewPasswordController,
                              obscureText: true,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _mode = 'signin';
                                  _resetSent = false;
                                });
                              },
                              child: Text(_t('Reset Password', 'ዳግም አስጀምር')),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _AuthCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final void Function()? onSubmitted;

  const _Field({
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          onSubmitted: (_) => onSubmitted?.call(),
          style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.95),
            hintStyle: TextStyle(color: Colors.grey.shade500),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? AppColors.primaryGreen : Colors.white,
          ),
        ),
      ),
    );
  }
}

