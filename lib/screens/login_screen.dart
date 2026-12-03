import 'package:flutter/material.dart';

import '../app_icons.dart';

import '../theme.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'sokha.chan@mail.com');
  final _pass = TextEditingController(text: 'password');
  bool _obscure = true;
  bool _loading = false;
  bool _signUp = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, __, ___) => const HomeShell(),
      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Brand header
          Container(
            height: size.height * 0.42,
            decoration: const BoxDecoration(gradient: AppColors.brandGradient),
            child: Stack(children: [
              Positioned(top: -60, right: -40, child: _blob(200, 0.15)),
              Positioned(top: 120, left: -70, child: _blob(160, 0.12)),
              Positioned(bottom: 30, right: 40, child: _blob(70, 0.18)),
            ]),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(height: size.height * 0.06),
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ShaderMask(
                      shaderCallback: (r) => const LinearGradient(
                        colors: [AppColors.primary, AppColors.purple],
                      ).createShader(r),
                      child: const Icon(AppIcons.logo, size: 50, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Social Media App',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Share moments. Connect with friends.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15),
                  ),
                  const SizedBox(height: 32),
                  _card(),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_signUp ? 'Already have an account?' : "Don't have an account?",
                          style: const TextStyle(color: Colors.black54)),
                      TextButton(
                        onPressed: () => setState(() => _signUp = !_signUp),
                        child: Text(_signUp ? 'Log in' : 'Sign up',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double s, double a) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: a),
        ),
      );

  Widget _card() {
    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
              fillColor: const Color(0xFFF1F5F7),
            ),
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _signUp ? 'Create account' : 'Welcome back 👋',
                  key: ValueKey(_signUp),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _signUp
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: TextField(
                          style: TextStyle(color: Colors.black87),
                          decoration: InputDecoration(
                            hintText: 'Full name',
                            prefixIcon: Icon(AppIcons.user),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Email',
                  prefixIcon: Icon(AppIcons.at),
                ),
                validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _pass,
                obscureText: _obscure,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(AppIcons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? AppIcons.eyeSlash : AppIcons.eye),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    v != null && v.length >= 6 ? null : 'At least 6 characters',
              ),
              if (!_signUp)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: () {}, child: const Text('Forgot password?')),
                )
              else
                const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(_signUp ? 'Sign up' : 'Log in'),
              ),
              const SizedBox(height: 18),
              Row(children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or continue with', style: TextStyle(color: Colors.black45, fontSize: 13)),
                ),
                Expanded(child: Divider()),
              ]),
              const SizedBox(height: 16),
              Row(
                children: [
                  _social(AppIcons.google, 'Google'),
                  const SizedBox(width: 12),
                  _social(AppIcons.apple, 'Apple'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _social(IconData icon, String label) => Expanded(
        child: OutlinedButton.icon(
          onPressed: _submit,
          icon: Icon(icon, size: 26, color: Colors.black87),
          label: Text(label, style: const TextStyle(color: Colors.black87)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            side: const BorderSide(color: Color(0xFFE2E8EC)),
          ),
        ),
      );
}
