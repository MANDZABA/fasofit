import 'package:fasofit_mobile/screens/atelier_dashboard.dart';
import 'package:flutter/material.dart';
// Assure-toi que le chemin d'importation de ton service correspond à ton projet :
//import 'package:fasofit_mobile/services/auth_service.dart';

void main() {
  runApp(const FasoFitApp());
}

class AppColors {
  static const Color primary = Color(0xFF009E49); // Vert Faso
  static const Color secondary = Color(0xFFFFD700); // Or / Jaune
  static const Color background = Color(0xFFF8F9FA);
  static const Color textDark = Color(0xFF212529);
  static const Color textLight = Color(0xFF6C757D);
  static const Color white = Color(0xFFFFFFFF);
}

class FasoFitApp extends StatelessWidget {
  const FasoFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasoFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const LoginScreen(),
    );
  }
}

// Modèle pour les indicatifs téléphoniques
class CountryCode {
  final String name;
  final String code;
  final String flag;
  final String regexPattern; // Pour valider le format local

  const CountryCode({
    required this.name,
    required this.code,
    required this.flag,
    required this.regexPattern,
  });
}

// Liste des pays d'Afrique de l'Ouest
final List<CountryCode> westAfricanCountries = [
  const CountryCode(
    name: 'Bénin',
    code: '+229',
    flag: '🇧🇯',
    regexPattern: r'^\d{8}$', // 8 chiffres
  ),
  const CountryCode(
    name: 'Burkina Faso',
    code: '+226',
    flag: '🇧🇫',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Cap-Vert',
    code: '+238',
    flag: '🇨🇻',
    regexPattern: r'^\d{7}$',
  ),
  const CountryCode(
    name: 'Côte d\'Ivoire',
    code: '+225',
    flag: '🇨🇮',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Gambie',
    code: '+220',
    flag: '🇬🇲',
    regexPattern: r'^\d{7}$',
  ),
  const CountryCode(
    name: 'Ghana',
    code: '+233',
    flag: '🇬🇭',
    regexPattern: r'^\d{9}$',
  ),
  const CountryCode(
    name: 'Guinée',
    code: '+224',
    flag: '🇬🇳',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Guinée-Bissau',
    code: '+245',
    flag: '🇬🇼',
    regexPattern: r'^\d{7}$',
  ),
  const CountryCode(
    name: 'Liberia',
    code: '+231',
    flag: '🇱🇷',
    regexPattern: r'^\d{7,8}$',
  ),
  const CountryCode(
    name: 'Mali',
    code: '+223',
    flag: '🇲🇱',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Mauritanie',
    code: '+222',
    flag: '🇲🇷',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Niger',
    code: '+227',
    flag: '🇳🇪',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Nigéria',
    code: '+234',
    flag: '🇳🇬',
    regexPattern: r'^\d{10}$',
  ),
  const CountryCode(
    name: 'Sénégal',
    code: '+221',
    flag: '🇸🇳',
    regexPattern: r'^\d{9}$',
  ),
  const CountryCode(
    name: 'Sierra Leone',
    code: '+232',
    flag: '🇸🇱',
    regexPattern: r'^\d{8}$',
  ),
  const CountryCode(
    name: 'Togo',
    code: '+228',
    flag: '🇹🇬',
    regexPattern: r'^\d{8}$',
  ),
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  CountryCode _selectedCountry =
      westAfricanCountries[1]; // Burkina Faso par défaut
  String _phoneError = '';
  String _otpError = '';

  bool _isOtpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // Validation du numéro selon le pays sélectionné
  bool _validatePhoneNumber(String phone, CountryCode country) {
    if (phone.isEmpty) {
      _phoneError = "Veuillez entrer votre numéro de téléphone";
      return false;
    }

    // Enlever les espaces et les caractères non numériques
    String cleanPhone = phone.replaceAll(RegExp(r'\D'), '');

    // Vérifier le pattern du pays
    RegExp regex = RegExp(country.regexPattern);
    if (!regex.hasMatch(cleanPhone)) {
      _phoneError =
          "Format invalide pour ${country.name}. Ex: ${_getExampleForCountry(country)}";
      return false;
    }

    _phoneError = '';
    return true;
  }

  String _getExampleForCountry(CountryCode country) {
    switch (country.code) {
      case '+221':
        return '77 123 45 67';
      case '+233':
        return '50 123 45 67';
      case '+234':
        return '701 234 5678';
      default:
        return '07 26 14 26 sans espaces ni tirets';
    }
  }

  // Formater l'affichage du numéro complet
  String _getFullPhoneNumber() {
    String localNumber = _phoneController.text.trim().replaceAll(
      RegExp(r'\D'),
      '',
    );
    return '${_selectedCountry.code}$localNumber';
  }

  void _handleAuth() async {
    final phone = _phoneController.text.trim();
    final otp = _otpController.text.trim();

    // Validation du numéro
    if (!_isOtpSent) {
      if (!_validatePhoneNumber(phone, _selectedCountry)) {
        setState(() {});
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _otpError = '';
    });

    if (!_isOtpSent) {
      // Demande OTP avec le numéro complet
      String fullNumber = _getFullPhoneNumber();
      debugPrint(
        "Envoi du code OTP vers : $fullNumber (${_selectedCountry.name})",
      );

      await Future.delayed(const Duration(seconds: 2));
      bool success = phone.isNotEmpty;

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (success) {
        if (!mounted) return;
        setState(() {
          _isOtpSent = true;
        });
        _showSnackBar("Code OTP envoyé à $fullNumber");
      } else {
        _showSnackBar("Erreur lors de l'envoi du code");
      }
    } else {
      // Vérification OTP
      if (otp.isEmpty) {
        setState(() {
          _isLoading = false;
          _otpError = "Veuillez entrer le code de vérification";
        });
        return;
      }

      if (otp.length < 6) {
        setState(() {
          _isLoading = false;
          _otpError = "Le code doit contenir 6 chiffres";
        });
        return;
      }

      debugPrint("Vérification OTP : $otp pour ${_getFullPhoneNumber()}");

      await Future.delayed(const Duration(seconds: 2));

      // MODIFICATION ICI : On ajoute le rôle 'couturier' pour le test static
      Map<String, dynamic>? tokens = (otp == "123456")
          ? {"access": "token_jwt_ici", "role": "couturier"}
          : null;

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // C'EST ICI QUE TOUT SE PASSE :
      if (tokens != null) {
        _showSnackBar("Connexion réussie ! Bienvenue sur FasoFit.");
        debugPrint("Tokens reçus : $tokens");

        // 1. Récupération du rôle depuis la réponse (API ou simulation)
        String role = tokens['role'];

        // 2. Redirection vers la bonne interface
        if (role == 'client') {
          // À décommenter quand l'écran client sera créé :
          // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ClientHomeScreen()));
        } else if (role == 'couturier') {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AtelierDashboard(token: tokens['access'] as String),
            ),
          );
        }
      } else {
        setState(() {
          _otpError = "Code OTP incorrect ou expiré";
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "FasoFit",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "La mode sur mesure à portée de clic",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.textLight),
            ),
            const SizedBox(height: 40),

            // Champ Numéro avec sélecteur d'indicatif
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sélecteur de pays
                Container(
                  width: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CountryCode>(
                      value: _selectedCountry,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      borderRadius: BorderRadius.circular(8),
                      isExpanded: true, // Alternative pour l'expansion
                      items: westAfricanCountries.map((country) {
                        return DropdownMenuItem(
                          value: country,
                          child: Row(
                            children: [
                              Text(
                                country.flag,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 8),
                              Text(country.code),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: !_isOtpSent
                          ? (CountryCode? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedCountry = newValue;
                                  _phoneError = '';
                                });
                              }
                            }
                          : null, // Quand null, le dropdown est désactivé automatiquement
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Champ numéro local
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _phoneController,
                        enabled: !_isOtpSent,
                        decoration: InputDecoration(
                          labelText: "Numéro local",
                          hintText: _getExampleForCountry(_selectedCountry),
                          errorText: _phoneError.isNotEmpty
                              ? _phoneError
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        onChanged: (value) {
                          if (_phoneError.isNotEmpty) {
                            setState(() {
                              _phoneError = '';
                            });
                          }
                        },
                      ),
                      if (!_isOtpSent)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, left: 4),
                          child: Text(
                            "Ex: ${_getExampleForCountry(_selectedCountry)}",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            // Affichage du numéro complet (optionnel)
            if (_isOtpSent) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Code envoyé au : ${_getFullPhoneNumber()}",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            // Champ OTP
            if (_isOtpSent) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: "Code de vérification OTP",
                  hintText: "123456",
                  errorText: _otpError.isNotEmpty ? _otpError : null,
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: AppColors.textLight,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                onChanged: (value) {
                  if (_otpError.isNotEmpty) {
                    setState(() {
                      _otpError = '';
                    });
                  }
                },
              ),
            ],

            const SizedBox(height: 24),

            // Bouton Principal
            ElevatedButton(
              onPressed: _isLoading ? null : _handleAuth,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _isOtpSent ? "Valider le code" : "Recevoir le code OTP",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),

            // Bouton modifier numéro
            if (_isOtpSent && !_isLoading)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isOtpSent = false;
                    _otpController.clear();
                    _phoneError = '';
                    _otpError = '';
                  });
                },
                child: const Text(
                  "Modifier le numéro de téléphone",
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
