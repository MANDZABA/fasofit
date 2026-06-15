// lib/screens/auth/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/country_codes.dart';
import 'atelier_dashboard.dart';
import 'complete_profile_screen.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  CountryCode _selectedCountry = westAfricanCountries[1];
  bool _isOtpSent = false;
  int _resendTimer = 0;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  String _getFullPhoneNumber() {
    final local = _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    return '${_selectedCountry.code}$local';
  }

  void _startResendTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _resendTimer > 0) {
        setState(() => _resendTimer--);
        _startResendTimer();
      }
    });
  }

  Future<void> _handleSendOTP() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final success = await auth.sendOTP(_getFullPhoneNumber());

    if (mounted && success) {
      setState(() {
        _isOtpSent = true;
        _resendTimer = 60;
      });
      _startResendTimer();
    }
  }

  Future<void> _handleVerifyOTP() async {
    final code = _otpController.text.trim();
    if (code.length != 6) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final data = await auth.verifyOTP(_getFullPhoneNumber(), code);

    if (!mounted) return;

    if (data != null) {
      final isNewUser = data['is_new_user'] ?? false;
      final phoneNumber = _getFullPhoneNumber();

      if (isNewUser) {
        // Nouvel utilisateur → Ecran de creation de profil
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => CompleteProfileScreen(phoneNumber: phoneNumber),
          ),
        );
      } else {
        // Utilisateur existant → Dashboard
        final role = auth.userRole;
        if (role == 'couturier' || role == 'designer') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => AtelierDashboard(token: auth.userToken!),
            ),
            (route) => false,
          );
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    }
  }

  Future<void> _handleResendOTP() async {
    if (_resendTimer > 0) return;
    _otpController.clear();
    context.read<AuthProvider>().clearError();
    await _handleSendOTP();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildError(),
                  if (!_isOtpSent) ...[
                    _buildPhoneField(),
                    const SizedBox(height: 24),
                    _buildSendButton(),
                  ] else ...[
                    _buildOtpField(),
                    const SizedBox(height: 24),
                    _buildVerifyButton(),
                    const SizedBox(height: 20),
                    _buildResendSection(),
                  ],
                  const SizedBox(height: 24),
                  _buildBackToLogin(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.message_outlined,
            color: Color(0xFF1A1A2E),
            size: 26,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "Connexion par code",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isOtpSent
              ? "Entrez le code a 6 chiffres"
              : "Recevez un code de verification par SMS",
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF6B7280),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        if (auth.errorMessage == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFFDC2626),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    auth.errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFF991B1B),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Numero de telephone",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD1D5DB)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<CountryCode>(
                  value: _selectedCountry,
                  items: westAfricanCountries.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(
                        '${c.flag} ${c.code}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCountry = v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: _selectedCountry.maxLength,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  final cleanPhone = v.replaceAll(RegExp(r'\D'), '');
                  if (cleanPhone.length != _selectedCountry.maxLength) {
                    return "${_selectedCountry.maxLength} chiffres requis";
                  }
                  return null;
                },
                decoration: _inputDecoration(
                  _selectedCountry.phoneHint,
                ).copyWith(counterText: ""),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOtpField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Affichage du numero
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.phone_android_outlined,
                size: 16,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 10),
              Text(
                "Code envoye au ${_getFullPhoneNumber()}",
                style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "Code de verification",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: 12,
            color: Color(0xFF1A1A2E),
          ),
          decoration: _inputDecoration("------").copyWith(counterText: ""),
          onChanged: (v) {
            context.read<AuthProvider>().clearError();
            if (v.length == 6) _handleVerifyOTP();
          },
        ),
      ],
    );
  }

  Widget _buildSendButton() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        return SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: auth.isLoading ? null : _handleSendOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFF9CA3AF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: auth.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    "Recevoir le code",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildVerifyButton() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        return SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: (auth.isLoading || _otpController.text.length != 6)
                ? null
                : _handleVerifyOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFF9CA3AF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: auth.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    "Verifier et se connecter",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildResendSection() {
    if (_resendTimer > 0) {
      return Center(
        child: Text(
          "Renvoyer dans ${_resendTimer}s",
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        ),
      );
    }
    return Center(
      child: GestureDetector(
        onTap: _handleResendOTP,
        child: const Text(
          "Renvoyer le code",
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBackToLogin() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Retour a la ",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            "connexion classique",
            style: TextStyle(
              color: Color(0xFF1A1A2E),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1A1A2E), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
