import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';

import 'dart:convert';
import '../../core/services/api_service.dart';

// ─── Colour palette (navy theme consistency) ─────────────────────────────────
const _navy       = Color(0xFF1A2B5E);
const _navyDark   = Color(0xFF070F2B);
const _white      = Color(0xFFFFFFFF);
const _bgGrey     = Color(0xFFF4F6FB);
const _textDark   = Color(0xFF0E1B40);
const _textMid    = Color(0xFF4A5679);
const _textLight  = Color(0xFF9BA4BE);
const _redBadge   = Color(0xFFE53935);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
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
            content: Text('Tidak dapat terhubung ke server. Pastikan Laragon aktif.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navyDark,
      body: Stack(
        children: [
          // Main Body
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Header title / Back button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: _white, size: 24),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Buat Akun Baru',
                          style: GoogleFonts.poppins(
                            color: _white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/smart_reminder_logo.png',
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 12),
                  // Form Sheet Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                    decoration: const BoxDecoration(
                      color: _white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Isi Data Diri Anda 📝',
                            style: GoogleFonts.poppins(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Daftarkan akun untuk meminjam buku & set reminder',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              color: _textMid,
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Name Field
                          TextFormField(
                            controller: _nameController,
                            style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: 'Nama Lengkap',
                              labelStyle: GoogleFonts.poppins(color: _textMid, fontSize: 13),
                              prefixIcon: const Icon(Icons.person_outline_rounded, color: _navy),
                              filled: true,
                              fillColor: _bgGrey,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (v) => v != null && v.trim().length >= 2
                                ? null
                                : 'Nama minimal 2 karakter',
                          ),
                          const SizedBox(height: 14),
                          // Email Field
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: GoogleFonts.poppins(color: _textMid, fontSize: 13),
                              prefixIcon: const Icon(Icons.email_outlined, color: _navy),
                              filled: true,
                              fillColor: _bgGrey,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (v) => v != null && v.contains('@')
                                ? null
                                : 'Masukkan email yang valid',
                          ),
                          const SizedBox(height: 14),
                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: GoogleFonts.poppins(color: _textMid, fontSize: 13),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: _navy),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _textLight,
                                ),
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                              ),
                              filled: true,
                              fillColor: _bgGrey,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (v) => v != null && v.length >= 6
                                ? null
                                : 'Password minimal 6 karakter',
                          ),
                          const SizedBox(height: 14),
                          // Confirm Password Field
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirm,
                            style: GoogleFonts.poppins(fontSize: 13.5, color: _textDark),
                            decoration: InputDecoration(
                              labelText: 'Konfirmasi Password',
                              labelStyle: GoogleFonts.poppins(color: _textMid, fontSize: 13),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: _navy),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _textLight,
                                ),
                                onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                              ),
                              filled: true,
                              fillColor: _bgGrey,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (v) => v == _passwordController.text
                                ? null
                                : 'Password tidak cocok',
                          ),
                          const SizedBox(height: 18),
                          // Terms Checkbox
                          GestureDetector(
                            onTap: () =>
                                setState(() => _agreeTerms = !_agreeTerms),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: _agreeTerms ? _navy : Colors.transparent,
                                    border: Border.all(
                                      color: _agreeTerms ? _navy : _textLight,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: _agreeTerms
                                      ? const Icon(Icons.check,
                                          color: _white, size: 12)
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
                          const SizedBox(height: 28),
                          // Register Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _navy,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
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
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Login Link
                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: RichText(
                                text: TextSpan(
                                  text: 'Sudah punya akun? ',
                                  style: GoogleFonts.poppins(
                                    color: _textMid,
                                    fontSize: 12.5,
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }
}
