import 'dart:math';

/// Service OTP : génération 6 chiffres et messages pour email.
/// En production, remplacer par un envoi email réel (API backend).
class OtpService {
  static final _random = Random();

  /// Génère un OTP à 6 chiffres.
  static String generateOtp6() {
    return (100000 + _random.nextInt(900000)).toString();
  }

  /// Message de bienvenue envoyé à l'inscription (avec OTP).
  static String welcomeMessage(String otp) {
    return 'Bienvenue nouveau à compte Today Online. Votre OTP sera : $otp';
  }

  /// Message envoyé pour vérification de paiement (avec OTP).
  static String paymentVerificationMessage(String otp, int amountFr) {
    return 'Vérification de paiement Today Online. Montant : $amountFr Fr. Votre code OTP pour confirmer : $otp';
  }

  /// Vérifie qu'une chaîne est un email valide (format existant / utilisable).
  static bool isValidEmail(String email) {
    final s = email.trim();
    if (s.isEmpty) return false;
    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    return regex.hasMatch(s);
  }
}
