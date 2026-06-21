part of 'package:unispace/app/unispace_runtime.dart';

class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppPalette.mainGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Text('🏛️', style: TextStyle(fontSize: 34)),
            ),
            const SizedBox(height: 18),
            Text(
              'UniSpace',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppPalette.text,
              ),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppPalette.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final Future<void> Function(User user) onAuthenticated;
  const AuthScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _departmentController = TextEditingController();
  final _profileIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  AuthView _view = AuthView.login;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  UniRole _selectedDesignation = UniRole.student;

  bool get _isSignup => _view == AuthView.signup;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _profileIdController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _nameFromEmail(String email, UniRole role) {
    final local = email
        .split('@')
        .first
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .trim();
    if (local.isEmpty) return role.defaultName;
    return local
        .split(RegExp(r'\s+'))
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  Future<void> _ensureProfile({
    required User user,
    required String name,
    required UniRole role,
    required String department,
    required String profileId,
    required String phone,
  }) async {
    await Supabase.instance.client.from('profiles').upsert({
      'id': user.id,
      'email': user.email,
      'full_name': name,
      'role': role.value,
      'department': department,
      'profile_id': profileId,
      'phone': phone,
      'status': 'active',
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final role = _selectedDesignation;
    final name = _isSignup && _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : _nameFromEmail(email, UniRole.student);
    final department = _departmentController.text.trim();
    final profileId = _profileIdController.text.trim();
    final phone = _phoneController.text.trim();

    setState(() => _isSubmitting = true);
    try {
      final AuthResponse response;
      if (_isSignup) {
        response = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': name,
            'role': role.value,
            'department': department,
            'profile_id': profileId,
            'phone': phone,
          },
        );
      } else {
        response = await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      }

      final user = response.user ?? Supabase.instance.client.auth.currentUser;
      if (user == null) {
        _showAuthMessage(
          'Account created. Please confirm your email, then login.',
        );
        setState(() => _view = AuthView.login);
        return;
      }
      if (_isSignup) {
        await _ensureProfile(
          user: user,
          name: name,
          role: role,
          department: department,
          profileId: profileId,
          phone: phone,
        );
      }
      await widget.onAuthenticated(user);
    } on AuthException catch (e) {
      _showAuthMessage(e.message);
    } catch (e) {
      _showAuthMessage(
        'Authentication failed. Check Supabase URL, anon key, and database setup.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _switchView(AuthView view) {
    setState(() {
      _view = view;
      _formKey.currentState?.reset();
      _confirmPasswordController.clear();
      _departmentController.clear();
      _profileIdController.clear();
      _phoneController.clear();
      _selectedDesignation = UniRole.student;
    });
  }

  void _showAuthMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppPalette.surface2,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.bg,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.5, -0.55),
            radius: 1.45,
            colors: [Color(0xFF1A1040), AppPalette.bg],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _authLogo(),
                      const SizedBox(height: 32),
                      Text(
                        _isSignup
                            ? 'Create your UniSpace account using your email'
                            : 'Login to access your personalized dashboard',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: AppPalette.text2,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _authCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authLogo() {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppPalette.mainGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppPalette.accent.withOpacity(0.28),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Text('🏛️', style: TextStyle(fontSize: 36)),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppPalette.mainGradient.createShader(bounds),
          child: Text(
            'UniSpace',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _authCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppPalette.surface.withOpacity(0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppPalette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _authToggle(),
          const SizedBox(height: 22),
          if (_isSignup) ...[
            _inputField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'full Name',
              icon: Icons.person_outline_rounded,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your full name'
                  : null,
            ),
            const SizedBox(height: 16),
          ],
          _inputField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'xyz@gmail.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Please enter your email';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          if (_isSignup) ...[
            const SizedBox(height: 16),
            _designationDropdown(),
            const SizedBox(height: 16),
            _inputField(
              controller: _departmentController,
              label: 'Department',
              hint: 'e.g. Computer Science',
              icon: Icons.apartment_outlined,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your department'
                  : null,
            ),
            const SizedBox(height: 16),
            _inputField(
              controller: _profileIdController,
              label: 'ID',
              hint: 'e.g. 111016',
              icon: Icons.badge_outlined,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your ID'
                  : null,
            ),
            const SizedBox(height: 16),
            _inputField(
              controller: _phoneController,
              label: 'Phone Number',
              hint: 'e.g. 01700000000',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter your phone number'
                  : null,
            ),
          ],
          const SizedBox(height: 16),
          _inputField(
            controller: _passwordController,
            label: 'Password',
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            suffix: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppPalette.text2,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          if (_isSignup) ...[
            const SizedBox(height: 16),
            _inputField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              hint: '••••••••',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscureConfirmPassword,
              suffix: IconButton(
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppPalette.text2,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 24),
          _authGradientButton(
            _isSubmitting ? 'Please wait…' : (_isSignup ? 'Sign Up' : 'Login'),
            _isSubmitting ? null : _submit,
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _isSignup
                    ? 'Already have an account? '
                    : 'Don\'t have an account? ',
                style: GoogleFonts.dmSans(
                  color: AppPalette.text2,
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    _switchView(_isSignup ? AuthView.login : AuthView.signup),
                child: Text(
                  _isSignup ? 'Login' : 'Sign Up',
                  style: GoogleFonts.dmSans(
                    color: AppPalette.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _authToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppPalette.border),
      ),
      child: Row(
        children: [
          _toggleButton('Login', AuthView.login),
          _toggleButton('Sign Up', AuthView.signup),
        ],
      ),
    );
  }

  Widget _toggleButton(String label, AuthView view) {
    final active = _view == view;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchView(view),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: active ? AppPalette.mainGradient : null,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: active ? Colors.white : AppPalette.text2,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _designationDropdown() {
    return DropdownButtonFormField<UniRole>(
      initialValue: _selectedDesignation,
      dropdownColor: AppPalette.surface2,
      iconEnabledColor: AppPalette.text2,
      style: GoogleFonts.dmSans(color: AppPalette.text, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'Designation',
        prefixIcon: const Icon(
          Icons.work_outline_rounded,
          color: AppPalette.text2,
          size: 21,
        ),
        labelStyle: GoogleFonts.dmSans(
          color: AppPalette.text2,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: AppPalette.surface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.accent, width: 1.2),
        ),
      ),
      items: const [
        DropdownMenuItem(value: UniRole.student, child: Text('Student')),
        DropdownMenuItem(value: UniRole.teacher, child: Text('Teacher')),
      ],
      onChanged: (role) {
        if (role != null) setState(() => _selectedDesignation = role);
      },
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: GoogleFonts.dmSans(color: AppPalette.text, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppPalette.text2, size: 21),
        suffixIcon: suffix,
        labelStyle: GoogleFonts.dmSans(
          color: AppPalette.text2,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.dmSans(color: AppPalette.text3, fontSize: 13),
        filled: true,
        fillColor: AppPalette.surface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.accent, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.danger),
        ),
      ),
    );
  }

  Widget _authGradientButton(String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: onTap == null ? 0.72 : 1,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppPalette.mainGradient,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: AppPalette.accent.withOpacity(0.25),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
