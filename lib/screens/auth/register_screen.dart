import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';
import 'dart:convert';
import '../../core/services/api_service.dart';

// ─── Colour palette (navy theme consistency) ─────────────────────────────────
const _navy = Color(0xFF1A2B5E);
const _white = Color(0xFFFFFFFF);
const _bgGrey = Color(0xFFF4F6FB);
const _textDark = Color(0xFF0E1B40);
const _textMid = Color(0xFF4A5679);
const _textLight = Color(0xFF9BA4BE);
const _redBadge = Color(0xFFE53935);

// ─── Wave clipper for curved header bottom edge ──────────────────────────────
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 48);
    path.quadraticBezierTo(
      size.width * 0.25, size.height,
      size.width * 0.5, size.height - 24,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height - 48,
      size.width, size.height - 16,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper old) => false;
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _npmController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _npmController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: _redBadge,
          content: Text('Harap setujui Syarat & Ketentuan terlebih dahulu'),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final response = await ApiService.post('/auth/register', {
        'name': _nameController.text.trim(),
        'npm': _npmController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      }, authRequired: false);

      setState(() => _isLoading = false);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await ApiService.saveToken(data['token']);

        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        }
      } else {
        final errorData = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _redBadge,
              content: Text(errorData['message'] ?? 'Registrasi gagal. Coba lagi.'),
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: _redBadge,
            content: Text('Tidak dapat terhubung ke server. Pastikan backend aktif.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: _bgGrey,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Wave Header ──────────────────────────────────────────────
            ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                width: double.infinity,
                height: screenHeight * 0.33,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/login_header_bg.jpg'),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Color(0xB5070F2B),
                      BlendMode.srcOver,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Daftar',
                          style: GoogleFonts.poppins(
                            color: _white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: -0.2, end: 0),
                        const SizedBox(height: 4),
                        Text(
                          'Buat akun baru menggunakan NPM/NIM Anda',
                          style: GoogleFonts.poppins(
                            color: _white.withValues(alpha: 0.72),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Form Section ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Name Field
                    _FieldLabel(label: 'Nama Lengkap'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        hint: 'Nama Lengkap Anda',
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: (v) => v != null && v.trim().length >= 2
                          ? null
                          : 'Nama minimal 2 karakter',
                    ),
                    const SizedBox(height: 14),

                    // 2. NPM / NIM Field
                    _FieldLabel(label: 'NPM / NIM'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _npmController,
                      keyboardType: TextInputType.text,
                      style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                      decoration: _inputDecoration(
                        hint: 'Contoh: 225410101',
                        icon: Icons.badge_outlined,
                      ),
                      validator: (v) => v != null && v.trim().length >= 3
                          ? null
                          : 'NPM/NIM wajib diisi (min. 3 karakter)',
                    ),
                    const SizedBox(height: 14),

                    // 3. Email Field
                    _FieldLabel(label: 'Email'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                      decoration: _inputDecoration(
                        hint: 'nama@email.com',
                        icon: Icons.email_outlined,
                      ),
                      validator: (v) => v != null && v.contains('@')
                          ? null
                          : 'Masukkan email yang valid',
                    ),
                    const SizedBox(height: 14),

                    // 4. Password Field
                    _FieldLabel(label: 'Password'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                      decoration: _inputDecoration(
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        suffix: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: _textLight,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) => v != null && v.length >= 6
                          ? null
                          : 'Password minimal 6 karakter',
                    ),
                    const SizedBox(height: 14),

                    // 5. Confirm Password Field
                    _FieldLabel(label: 'Konfirmasi Password'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                      decoration: _inputDecoration(
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: _textLight,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      validator: (v) => v == _passwordController.text
                          ? null
                          : 'Password tidak cocok',
                    ),
                    const SizedBox(height: 16),

                    // Terms Checkbox
                    GestureDetector(
                      onTap: () => setState(() => _agreeTerms = !_agreeTerms),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: _agreeTerms ? _navy : Colors.transparent,
                              border: Border.all(
                                color: _agreeTerms ? _navy : _textLight,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: _agreeTerms
                                ? const Icon(Icons.check, color: _white, size: 12)
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: 'Saya setuju dengan ',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: _textMid,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Syarat & Ketentuan',
                                    style: GoogleFonts.poppins(
                                      color: _navy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(text: ' dan '),
                                  TextSpan(
                                    text: 'Kebijakan Privasi',
                                    style: GoogleFonts.poppins(
                                      color: _navy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _navy,
                          elevation: 4,
                          shadowColor: _navy.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: _isLoading ? null : _handleRegister,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: _white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Daftar Sekarang',
                                style: GoogleFonts.poppins(
                                  color: _white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Login Link
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: RichText(
                          text: TextSpan(
                            text: 'Sudah punya akun? ',
                            style: GoogleFonts.poppins(
                              color: _textMid,
                              fontSize: 13,
                            ),
                            children: [
                              TextSpan(
                                text: 'Masuk',
                                style: GoogleFonts.poppins(
                                  color: _navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: _textLight, fontSize: 13),
      prefixIcon: Icon(icon, color: _navy, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: _white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E5F2), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _navy, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.8),
      ),
    );
  }
}

// ─── Small field label widget ─────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13,
        color: _textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
