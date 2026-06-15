// lib/models/country_codes.dart
class CountryCode {
  final String name;
  final String code;
  final String flag;
  final String regexPattern;

  const CountryCode({
    required this.name,
    required this.code,
    required this.flag,
    required this.regexPattern,
  });

  // Retourne le hint adapté au format du pays
  String get phoneHint {
    switch (code) {
      case '+221': // Sénégal - 9 chiffres
        return 'XX XXX XX XX';
      case '+233': // Ghana - 9 chiffres
        return 'XX XXX XX XX';
      case '+234': // Nigéria - 10 chiffres
        return 'XXX XXX XXXX';
      case '+238': // Cap-Vert - 7 chiffres
        return 'XXX XX XX';
      case '+220': // Gambie - 7 chiffres
        return 'XXX XX XX';
      case '+231': // Liberia - 7/8 chiffres
        return 'XXXX XXXX';
      case '+245': // Guinée-Bissau - 7 chiffres
        return 'XXX XX XX';
      default: // 8 chiffres
        return 'XX XX XX XX';
    }
  }

  int get maxLength {
    switch (code) {
      case '+221':
        return 9; // Sénégal
      case '+233':
        return 9; // Ghana
      case '+234':
        return 10; // Nigéria
      case '+238':
        return 7; // Cap-Vert
      case '+220':
        return 7; // Gambie
      case '+231':
        return 8; // Liberia
      case '+245':
        return 7; // Guinée-Bissau
      default:
        return 8; // Burkina, Bénin, CI, Mali, Niger, Togo, etc.
    }
  }
}

// Liste des pays d'Afrique de l'Ouest
final List<CountryCode> westAfricanCountries = [
  const CountryCode(
    name: 'Bénin',
    code: '+229',
    flag: '🇧🇯',
    regexPattern: r'^\d{8}$',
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
