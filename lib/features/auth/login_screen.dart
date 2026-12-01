import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _isRegisterMode = false;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _errorText;

  static const String _fontFamily = 'Times New Roman';
  static const List<String> _fontFallback = ['Times', 'Georgia', 'serif'];

  TextStyle _tnr({
    double? size,
    FontWeight? weight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _errorText = null;
    });

    final appState = context.read<AppState>();
    String? err;
    if (_isRegisterMode) {
      err = await appState.register(
        _nameCtrl.text,
        _emailCtrl.text,
        _passCtrl.text,
      );
    } else {
      err = await appState.login(_emailCtrl.text, _passCtrl.text);
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _errorText = err;
    });
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    required Color accentColor,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: _tnr(size: 15, color: const Color(0xFF475569)),
      floatingLabelStyle: _tnr(
        size: 15,
        weight: FontWeight.w600,
        color: accentColor,
      ),
      prefixIcon: Icon(icon, color: accentColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accentColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 2),
      ),
      errorStyle: _tnr(size: 13, color: const Color(0xFFDC2626)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A), // Deep Midnight Navy
              Color(0xFF1E3A8A), // Royal Indigo Blue
              Color(0xFF0F766E), // Rich Teal
              Color(0xFF4C1D95), // Deep Violet
            ],
            stops: [0.0, 0.35, 0.72, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Decorative ambient color orbs
            Positioned(
              top: -80,
              left: -60,
              child: _AmbientOrb(
                size: 260,
                color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              bottom: -90,
              right: -70,
              child: _AmbientOrb(
                size: 300,
                color: const Color(0xFFF472B6).withValues(alpha: 0.20),
              ),
            ),
            Positioned(
              top: 140,
              right: 80,
              child: _AmbientOrb(
                size: 160,
                color: const Color(0xFFFBBF24).withValues(alpha: 0.16),
              ),
            ),

            // Main centered card
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 36,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Top colorful spectrum bar (RongChokh signature)
                            Container(
                              height: 7,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF2563EB),
                                    Color(0xFF06B6D4),
                                    Color(0xFF10B981),
                                    Color(0xFFF59E0B),
                                    Color(0xFFEC4899),
                                    Color(0xFF7C3AED),
                                  ],
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.fromLTRB(28, 30, 28, 28),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Gradient Eye Emblem
                                    Center(
                                      child: Container(
                                        width: 74,
                                        height: 74,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF2563EB),
                                              Color(0xFF7C3AED),
                                              Color(0xFFEC4899),
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF4F46E5)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 18,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.remove_red_eye_rounded,
                                          size: 38,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Title with gradient shader
                                    ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          Color(0xFF1E3A8A),
                                          Color(0xFF6D28D9),
                                          Color(0xFF0F766E),
                                        ],
                                      ).createShader(bounds),
                                      child: Text(
                                        'RongChokh (রংচোখ)',
                                        textAlign: TextAlign.center,
                                        style: _tnr(
                                          size: 30,
                                          weight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    Text(
                                      'Offline Color Detection & Personalized Accessibility',
                                      textAlign: TextAlign.center,
                                      style: _tnr(
                                        size: 14.5,
                                        color: const Color(0xFF475569),
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 24),

                                    // Stylish Colorful Pill Switcher
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: _ModeTab(
                                              label: 'Login',
                                              icon: Icons.login_rounded,
                                              selected: !_isRegisterMode,
                                              gradientColors: const [
                                                Color(0xFF1D4ED8),
                                                Color(0xFF4F46E5),
                                              ],
                                              textStyle: _tnr(
                                                size: 15,
                                                weight: FontWeight.bold,
                                              ),
                                              onTap: () => setState(() {
                                                _isRegisterMode = false;
                                                _errorText = null;
                                              }),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: _ModeTab(
                                              label: 'Sign Up (নতুন ইউজার)',
                                              icon: Icons.person_add_alt_1_rounded,
                                              selected: _isRegisterMode,
                                              gradientColors: const [
                                                Color(0xFF0F766E),
                                                Color(0xFF2563EB),
                                              ],
                                              textStyle: _tnr(
                                                size: 14.5,
                                                weight: FontWeight.bold,
                                              ),
                                              onTap: () => setState(() {
                                                _isRegisterMode = true;
                                                _errorText = null;
                                              }),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 22),

                                    // Full Name (Register only)
                                    if (_isRegisterMode) ...[
                                      TextFormField(
                                        controller: _nameCtrl,
                                        style: _tnr(
                                          size: 16,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        decoration: _fieldDecoration(
                                          label: 'Full Name (আপনার নাম)',
                                          icon: Icons.badge_outlined,
                                          accentColor: const Color(0xFF0F766E),
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().length < 2)
                                                ? 'নাম লিখুন'
                                                : null,
                                      ),
                                      const SizedBox(height: 14),
                                    ],

                                    // Email Field
                                    TextFormField(
                                      controller: _emailCtrl,
                                      keyboardType: TextInputType.emailAddress,
                                      style: _tnr(
                                        size: 16,
                                        color: const Color(0xFF0F172A),
                                      ),
                                      decoration: _fieldDecoration(
                                        label: 'Email Address',
                                        icon: Icons.email_outlined,
                                        accentColor: const Color(0xFF2563EB),
                                      ),
                                      validator: (v) =>
                                          (v == null || !v.contains('@'))
                                              ? 'সঠিক ইমেইল দিন'
                                              : null,
                                    ),
                                    const SizedBox(height: 14),

                                    // Password Field with Show/Hide toggle
                                    TextFormField(
                                      controller: _passCtrl,
                                      obscureText: _obscurePassword,
                                      style: _tnr(
                                        size: 16,
                                        color: const Color(0xFF0F172A),
                                      ),
                                      decoration: _fieldDecoration(
                                        label: 'Password',
                                        icon: Icons.lock_outline_rounded,
                                        accentColor: const Color(0xFF6D28D9),
                                        suffixIcon: IconButton(
                                          tooltip: _obscurePassword
                                              ? 'Show password'
                                              : 'Hide password',
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: const Color(0xFF64748B),
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                        ),
                                      ),
                                      validator: (v) =>
                                          (v == null || v.length < 4)
                                              ? 'কমপক্ষে ৪ অক্ষরের পাসওয়ার্ড দিন'
                                              : null,
                                    ),

                                    // Error Banner
                                    if (_errorText != null) ...[
                                      const SizedBox(height: 14),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: const Color(0xFFFCA5A5),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline_rounded,
                                              color: Color(0xFFDC2626),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                _errorText!,
                                                style: _tnr(
                                                  size: 14,
                                                  color:
                                                      const Color(0xFF991B1B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 22),

                                    // Gradient Submit Button
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: LinearGradient(
                                          colors: _isRegisterMode
                                              ? const [
                                                  Color(0xFF0F766E),
                                                  Color(0xFF2563EB),
                                                ]
                                              : const [
                                                  Color(0xFF1D4ED8),
                                                  Color(0xFF6D28D9),
                                                ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF3B82F6)
                                                .withValues(alpha: 0.35),
                                            blurRadius: 14,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: _busy ? null : _submit,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          disabledBackgroundColor:
                                              Colors.transparent,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: _busy
                                            ? const SizedBox(
                                                height: 22,
                                                width: 22,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.4,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    _isRegisterMode
                                                        ? Icons
                                                            .arrow_forward_rounded
                                                        : Icons.login_rounded,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Text(
                                                    _isRegisterMode
                                                        ? 'Register & Start Color Blind Test'
                                                        : 'Login to RongChokh',
                                                    style: _tnr(
                                                      size: 16.5,
                                                      weight: FontWeight.bold,
                                                      color: Colors.white,
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),

                                    // Info Banner
                                    Container(
                                      padding: const EdgeInsets.all(13),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFEFF6FF),
                                            const Color(0xFFF5F3FF),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFBFDBFE),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.only(top: 2),
                                            child: Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 20,
                                              color: Color(0xFF4F46E5),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'নতুন ইউজার রেজিস্ট্রেশন করলে স্বয়ংক্রিয়ভাবে Ishihara এবং Farnsworth D-15 ক্লিনিক্যাল টেস্ট শুরু হবে।',
                                              style: _tnr(
                                                size: 13.5,
                                                color: const Color(0xFF1E293B),
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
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
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final List<Color> gradientColors;
  final TextStyle textStyle;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.gradientColors,
    required this.textStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: selected ? LinearGradient(colors: gradientColors) : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: gradientColors.first.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : const Color(0xFF475569),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  color: selected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}