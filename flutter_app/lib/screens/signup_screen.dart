import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  String _selectedRole = 'student';
  bool _loading = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _keyController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _keyError;
  bool _obscurePassword = true;

  final _roles = [
    {'id': 'student', 'label': 'Student', 'icon': Icons.school_rounded, 'color': AppTheme.primary},
    {'id': 'sponsor', 'label': 'Sponsor', 'icon': Icons.volunteer_activism_rounded, 'color': AppTheme.secondary},
    {'id': 'mentor', 'label': 'Mentor', 'icon': Icons.supervisor_account_rounded, 'color': AppTheme.accent},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool isValid = true;
    setState(() {
      // Name
      if (_nameController.text.trim().isEmpty) {
        _nameError = 'Full name is required';
        isValid = false;
      } else if (_nameController.text.trim().length < 2) {
        _nameError = 'Name must be at least 2 characters';
        isValid = false;
      } else {
        _nameError = null;
      }

      // Email
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        _emailError = 'Email is required';
        isValid = false;
      } else if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
          .hasMatch(email)) {
        _emailError = 'Enter a valid email address';
        isValid = false;
      } else {
        _emailError = null;
      }

      // Password
      final password = _passwordController.text;
      if (password.isEmpty) {
        _passwordError = 'Password is required';
        isValid = false;
      } else if (password.length < 6) {
        _passwordError = 'Password must be at least 6 characters';
        isValid = false;
      } else {
        _passwordError = null;
      }

      // Auth key for mentor/sponsor
      if (_selectedRole != 'student') {
        if (_keyController.text.trim().isEmpty) {
          _keyError = 'Authorization key is required';
          isValid = false;
        } else if (_keyController.text.trim() != '123456') {
          _keyError = 'Invalid authorization key';
          isValid = false;
        } else {
          _keyError = null;
        }
      } else {
        _keyError = null;
      }
    });
    return isValid;
  }

  void _signup() async {
    if (!_validate()) return;

    setState(() => _loading = true);

    // Capture context-dependent references before any await
    final appState = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final role = _selectedRole;

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    final newUser = await appState.signup(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
      role,
    );

    if (!mounted) return;

    if (newUser == null) {
      setState(() {
        _loading = false;
        _emailError = 'Email is already registered';
      });
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Account created!',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Signed up as $role · Log in to continue',
                      style: const TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 4),
      ),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    navigator.pop(); // Go back to login
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
                ),
                const SizedBox(height: 24),
                Text('Create Account', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700))
                    .animate().fadeIn().slideY(begin: 0.2),
                const SizedBox(height: 6),
                const Text('Join the Algorand grant ecosystem', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15))
                    .animate(delay: 100.ms).fadeIn(),

                const SizedBox(height: 36),

                // Role selector
                const Text('Select your role', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                Row(
                  children: _roles.map((role) {
                    final selected = _selectedRole == role['id'];
                    final color = role['color'] as Color;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedRole = role['id'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: selected ? color.withValues(alpha: 0.15) : AppTheme.card,
                            border: Border.all(color: selected ? color : AppTheme.cardBorder),
                          ),
                          child: Column(
                            children: [
                              Icon(role['icon'] as IconData, color: selected ? color : AppTheme.textSecondary, size: 22),
                              const SizedBox(height: 6),
                              Text(role['label'] as String, style: TextStyle(color: selected ? color : AppTheme.textSecondary, fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ).animate(delay: 150.ms).fadeIn(),

                const SizedBox(height: 28),

                // ── Full Name ──────────────────────────────────────────
                _buildField(
                  label: 'Full Name',
                  controller: _nameController,
                  icon: Icons.person_outline_rounded,
                  hint: 'John Doe',
                  error: _nameError,
                  onChanged: (_) { if (_nameError != null) setState(() => _nameError = null); },
                ),
                const SizedBox(height: 14),

                // ── Email ──────────────────────────────────────────────
                _buildField(
                  label: 'Email Address',
                  controller: _emailController,
                  icon: Icons.email_outlined,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  error: _emailError,
                  onChanged: (_) { if (_emailError != null) setState(() => _emailError = null); },
                ),
                const SizedBox(height: 14),

                // ── Auth Key (mentor/sponsor only) ─────────────────────
                if (_selectedRole != 'student') ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Authorization Key',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _keyController,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        onChanged: (_) { if (_keyError != null) setState(() => _keyError = null); },
                        decoration: InputDecoration(
                          hintText: 'Enter secret key',
                          hintStyle: const TextStyle(color: AppTheme.textMuted),
                          prefixIcon: const Icon(Icons.vpn_key_outlined, color: AppTheme.secondary, size: 20),
                          errorText: _keyError,
                          errorStyle: const TextStyle(color: AppTheme.danger, fontSize: 11),
                          filled: true,
                          fillColor: AppTheme.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: _keyError != null ? AppTheme.danger : AppTheme.cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: _keyError != null ? AppTheme.danger : AppTheme.cardBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: _keyError != null ? AppTheme.danger : AppTheme.primary, width: 1.5),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppTheme.danger),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppTheme.danger, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('Mentors/Sponsors require a system key to sign up.',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                    ],
                  ).animate().fadeIn().slideY(begin: 0.1),
                  const SizedBox(height: 14),
                ],

                // ── Password ───────────────────────────────────────────
                const Text('Password', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  onChanged: (_) { if (_passwordError != null) setState(() => _passwordError = null); },
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    hintStyle: const TextStyle(color: AppTheme.textMuted),
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.textSecondary, size: 20),
                    suffixIcon: GestureDetector(
                      onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                      child: Icon(
                        _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        color: AppTheme.textMuted, size: 20,
                      ),
                    ),
                    errorText: _passwordError,
                    errorStyle: const TextStyle(color: AppTheme.danger, fontSize: 11),
                    filled: true,
                    fillColor: AppTheme.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: _passwordError != null ? AppTheme.danger : AppTheme.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: _passwordError != null ? AppTheme.danger : AppTheme.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: _passwordError != null ? AppTheme.danger : AppTheme.primary, width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.danger),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.danger, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),

                const SizedBox(height: 8),
                const Text('    Min. 6 characters',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),

                const SizedBox(height: 32),

                GestureDetector(
                  onTap: _loading ? null : _signup,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: AppTheme.secondaryGradient,
                      boxShadow: [BoxShadow(color: AppTheme.secondary.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: Center(
                      child: _loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    String? error,
    bool obscure = false,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(color: AppTheme.textPrimary),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppTheme.textMuted),
            prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
            errorText: error,
            errorStyle: const TextStyle(color: AppTheme.danger, fontSize: 11),
            filled: true,
            fillColor: AppTheme.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? AppTheme.danger : AppTheme.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? AppTheme.danger : AppTheme.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? AppTheme.danger : AppTheme.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.danger, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}
