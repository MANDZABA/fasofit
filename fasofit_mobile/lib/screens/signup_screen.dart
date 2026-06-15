// lib/screens/auth/signup_screen.dart
import 'package:fasofit_mobile/screens/atelier_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../models/country_codes.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nomAtelierController = TextEditingController();
  final _villeController = TextEditingController();

  CountryCode _selectedCountry = westAfricanCountries[1];
  String _selectedRole = 'couturier';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptTerms = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, String>> _roles = [
    {'value': 'couturier', 'label': 'Couturier / Designer'},
    {'value': 'client', 'label': 'Client'},
  ];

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
    _fullNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nomAtelierController.dispose();
    _villeController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  String _getFullPhoneNumber() {
    final local = _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    return '${_selectedCountry.code}$local';
  }

  bool get _isCreator =>
      _selectedRole == 'couturier' || _selectedRole == 'designer';

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      context.read<AuthProvider>().clearError();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez accepter les conditions d'utilisation"),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();

    final success = await auth.signup(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _getFullPhoneNumber(),
      password: _passwordController.text.trim(),
      role: _selectedRole,
      nomAtelier: _isCreator ? _nomAtelierController.text.trim() : null,
      ville: _isCreator ? _villeController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildError(),
                    _buildFullNameField(),
                    const SizedBox(height: 18),
                    _buildPhoneField(),
                    const SizedBox(height: 18),
                    _buildRoleSelector(),
                    const SizedBox(height: 18),

                    // CHAMPS ATELIER - Affiches seulement pour createur
                    if (_isCreator) ...[
                      _buildNomAtelierField(),
                      const SizedBox(height: 18),
                      _buildVilleField(),
                      const SizedBox(height: 18),
                    ],

                    _buildPasswordField(),
                    const SizedBox(height: 18),
                    _buildConfirmPasswordField(),
                    const SizedBox(height: 20),
                    _buildTermsCheckbox(),
                    const SizedBox(height: 24),
                    _buildSignupButton(),
                    const SizedBox(height: 24),
                    _buildLoginLink(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================================
  // HEADER
  // ========================================================
  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Creer un compte",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "Rejoignez la communaute FasoFit",
          style: TextStyle(fontSize: 15, color: Color(0xFF6B7280), height: 1.4),
        ),
      ],
    );
  }

  // ========================================================
  // ERREUR
  // ========================================================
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

  // ========================================================
  // NOM COMPLET
  // ========================================================
  Widget _buildFullNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Nom complet",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _fullNameController,
          textCapitalization: TextCapitalization.words,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return "Champ requis";
            if (v.trim().length < 3) return "Minimum 3 caracteres";
            return null;
          },
          decoration: _inputDecoration("Ex: Issa Kone"),
        ),
      ],
    );
  }

  // ========================================================
  // TELEPHONE
  // ========================================================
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
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  final cleanPhone = v.replaceAll(RegExp(r'\D'), '');
                  if (cleanPhone.length != _selectedCountry.maxLength) {
                    return "${_selectedCountry.maxLength} chiffres requis";
                  }
                  return null;
                },
                decoration: _inputDecoration(_selectedCountry.phoneHint),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ========================================================
  // ROLE
  // ========================================================
  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Type de compte",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD1D5DB)),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: _roles.map((role) {
              final isSelected = _selectedRole == role['value'];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedRole = role['value']!),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF1A1A2E)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      role['label']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ========================================================
  // NOM ATELIER (NOUVEAU)
  // ========================================================
  Widget _buildNomAtelierField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Nom de l'atelier",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nomAtelierController,
          textCapitalization: TextCapitalization.words,
          validator: (v) {
            if (_isCreator && (v == null || v.trim().isEmpty)) {
              return "Champ requis";
            }
            return null;
          },
          decoration: _inputDecoration("Ex: Atelier Kone Creation"),
        ),
      ],
    );
  }

  // ========================================================
  // VILLE (NOUVEAU)
  // ========================================================
  Widget _buildVilleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Ville",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _villeController,
          textCapitalization: TextCapitalization.words,
          validator: (v) {
            if (_isCreator && (v == null || v.trim().isEmpty)) {
              return "Champ requis";
            }
            return null;
          },
          decoration: _inputDecoration("Ex: Ouagadougou"),
        ),
      ],
    );
  }

  // ========================================================
  // MOT DE PASSE
  // ========================================================
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Mot de passe",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          validator: (v) {
            if (v == null || v.isEmpty) return "Champ requis";
            if (v.length < 8) return "Minimum 8 caracteres";
            return null;
          },
          decoration: _inputDecoration("Minimum 8 caracteres").copyWith(
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========================================================
  // CONFIRMER MOT DE PASSE
  // ========================================================
  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Confirmer le mot de passe",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          validator: (v) {
            if (v == null || v.isEmpty) return "Champ requis";
            if (v != _passwordController.text) {
              return "Les mots de passe ne correspondent pas";
            }
            return null;
          },
          decoration: _inputDecoration("Retapez votre mot de passe").copyWith(
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========================================================
  // CHECKBOX CONDITIONS
  // ========================================================
  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(
            value: _acceptTerms,
            onChanged: (v) => setState(() => _acceptTerms = v ?? false),
            activeColor: const Color(0xFF1A1A2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text.rich(
            TextSpan(
              text: "J'accepte les ",
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              children: [
                TextSpan(
                  text: "Conditions d'utilisation",
                  style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: " et la "),
                TextSpan(
                  text: "Politique de confidentialite",
                  style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ========================================================
  // BOUTON
  // ========================================================
  Widget _buildSignupButton() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        return SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: auth.isLoading ? null : _handleSignup,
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
                    "Creer mon compte",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
          ),
        );
      },
    );
  }

  // ========================================================
  // LIEN CONNEXION
  // ========================================================
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Deja un compte ? ",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            "Se connecter",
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

  // ========================================================
  // STYLE INPUT
  // ========================================================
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
