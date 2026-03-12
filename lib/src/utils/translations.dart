import 'package:flutter/material.dart';
import '../state/language_state.dart';

class Translations {
  final String languageCode;

  Translations(this.languageCode);

  // App
  String get appName => languageCode == 'fr' ? 'todayonline' : 'todayonline';
  
  // Navigation
  String get home => languageCode == 'fr' ? 'Accueil' : 'Home';
  String get ads => languageCode == 'fr' ? 'Publicité' : 'Ads';
  String get favorites => languageCode == 'fr' ? 'Favoris' : 'Favorites';
  String get cart => languageCode == 'fr' ? 'Panier' : 'Cart';
  String get account => languageCode == 'fr' ? 'Compte' : 'Account';
  
  // Login
  String get login => languageCode == 'fr' ? 'Connexion' : 'Login';
  String get phone => languageCode == 'fr' ? 'Téléphone' : 'Phone';
  String get phoneHint => languageCode == 'fr' ? '+253XXXXXXXX' : '+253XXXXXXXX';
  String get pin => languageCode == 'fr' ? 'Code PIN (4 chiffres)' : 'PIN Code (4 digits)';
  String get loginButton => languageCode == 'fr' ? 'Se connecter' : 'Sign in';
  String get createAccount => languageCode == 'fr' ? 'Créer un compte' : 'Create account';
  String get forgotPassword => languageCode == 'fr' ? 'Mot de passe oublié ?' : 'Forgot password?';
  
  // Account
  String get myAccount => languageCode == 'fr' ? 'Mon compte' : 'My account';
  String get disconnect => languageCode == 'fr' ? 'Déconnexion' : 'Disconnect';
  String get connected => languageCode == 'fr' ? 'Connecté' : 'Connected';
  String get personalInfo => languageCode == 'fr' ? 'Informations personnelles' : 'Personal information';
  String get fullName => languageCode == 'fr' ? 'Nom complet' : 'Full name';
  String get age => languageCode == 'fr' ? 'Âge' : 'Age';
  String get email => languageCode == 'fr' ? 'Email' : 'Email';
  String get address => languageCode == 'fr' ? 'Adresse' : 'Address';
  String get location => languageCode == 'fr' ? 'Localisation' : 'Location';
  String get editInfo => languageCode == 'fr' ? 'Modifier mes informations' : 'Edit my information';
  String get save => languageCode == 'fr' ? 'Enregistrer' : 'Save';
  String get modify => languageCode == 'fr' ? 'Modifier' : 'Modify';
  
  // Home
  String get search => languageCode == 'fr' ? 'Rechercher...' : 'Search...';
  String get products => languageCode == 'fr' ? 'Produits' : 'Products';
  String get all => languageCode == 'fr' ? 'Tout' : 'All';
  String get addToCart => languageCode == 'fr' ? 'Ajouter' : 'Add';
  String get addToCartWithQty => languageCode == 'fr' ? 'Ajouter (%d)' : 'Add (%d)';
  String get exceptionalOffers => languageCode == 'fr' ? 'OFFRES EXCEPTIONNELLES' : 'EXCEPTIONAL OFFERS';
  String get promoOfDay => languageCode == 'fr' ? 'PROMO DU JOUR' : 'TODAY\'S PROMO';
  
  // Product Detail
  String get description => languageCode == 'fr' ? 'Description' : 'Description';
  String get addToCartDetail => languageCode == 'fr' ? 'Ajouter au panier' : 'Add to cart';
  String get addToCartDetailWithQty => languageCode == 'fr' ? 'Ajouter au panier (%d)' : 'Add to cart (%d)';
  String get productAdded => languageCode == 'fr' ? 'Produit ajouté au panier' : 'Product added to cart';
  
  // Cart
  String get cartTitle => languageCode == 'fr' ? 'Panier' : 'Cart';
  String get emptyCart => languageCode == 'fr' ? 'Votre panier est vide' : 'Your cart is empty';
  String get total => languageCode == 'fr' ? 'Total' : 'Total';
  String get order => languageCode == 'fr' ? 'Commander' : 'Order';
  
  // Favorites
  String get favoritesTitle => languageCode == 'fr' ? 'Favoris' : 'Favorites';
  String get noFavorites => languageCode == 'fr' ? 'Aucun produit favori' : 'No favorite products';
  
  // Payment
  String get payment => languageCode == 'fr' ? 'Paiement' : 'Payment';
  String get totalToPay => languageCode == 'fr' ? 'Total à payer' : 'Total to pay';
  String get bankCards => languageCode == 'fr' ? 'CARTES BANCAIRES' : 'BANK CARDS';
  String get mobileWallets => languageCode == 'fr' ? 'MOBILE WALLETS' : 'MOBILE WALLETS';
  String get payNow => languageCode == 'fr' ? 'Payer maintenant' : 'Pay now';
  String get paymentInfo => languageCode == 'fr' ? 'Informations de paiement' : 'Payment information';
  String get paymentConditions => languageCode == 'fr' ? 'Conditions de paiement' : 'Payment conditions';
  String get acceptConditions => languageCode == 'fr' ? 'J\'accepte les conditions de paiement' : 'I accept the payment conditions';
  String get cardInfo => languageCode == 'fr' ? 'Informations de la carte' : 'Card information';
  String get cardNumber => languageCode == 'fr' ? 'Numéro de carte' : 'Card number';
  String get cardNumberHint => languageCode == 'fr' ? '1234 5678 9012 3456' : '1234 5678 9012 3456';
  String get expiryDate => languageCode == 'fr' ? 'Date d\'expiration' : 'Expiry date';
  String get expiryDateHint => languageCode == 'fr' ? 'MM/AA' : 'MM/YY';
  String get cvv => languageCode == 'fr' ? 'CVV' : 'CVV';
  String get cvvHint => languageCode == 'fr' ? '123' : '123';
  String get cardPassword => languageCode == 'fr' ? 'Mot de passe de la carte' : 'Card password';
  String get mobileWalletInfo => languageCode == 'fr' ? 'Informations du portefeuille mobile' : 'Mobile wallet information';
  String get phoneNumber => languageCode == 'fr' ? 'Numéro de téléphone' : 'Phone number';
  String get walletPin => languageCode == 'fr' ? 'Code PIN %s' : '%s PIN Code';
  String get walletPinHint => languageCode == 'fr' ? 'Entrez votre code PIN' : 'Enter your PIN';
  String get confirmPayment => languageCode == 'fr' ? 'Confirmer le paiement' : 'Confirm payment';
  String get paymentSuccess => languageCode == 'fr' ? 'Paiement réussi' : 'Payment successful';
  String get paymentSuccessMessage => languageCode == 'fr' 
      ? 'Votre paiement de %d Fr via %s a été effectué avec succès.\n\nMerci pour votre achat !'
      : 'Your payment of %d Fr via %s was successful.\n\nThank you for your purchase!';
  
  // Ads/Video
  String get noVideos => languageCode == 'fr' ? 'Aucune vidéo' : 'No videos';
  String get addVideo => languageCode == 'fr' ? 'Ajouter une vidéo' : 'Add video';
  String get addStatus => languageCode == 'fr' ? 'Ajouter un statut' : 'Add status';
  String get takeVideo => languageCode == 'fr' ? 'Prendre une vidéo' : 'Take video';
  String get chooseFromGallery => languageCode == 'fr' ? 'Choisir depuis la galerie' : 'Choose from gallery';
  String get takePhoto => languageCode == 'fr' ? 'Prendre une photo' : 'Take photo';
  String get autoPlay => languageCode == 'fr' ? 'Lecture auto' : 'Auto play';
  String get share => languageCode == 'fr' ? 'Partager' : 'Share';
  String get comments => languageCode == 'fr' ? 'Commentaires' : 'Comments';
  String get addComment => languageCode == 'fr' ? 'Ajouter un commentaire...' : 'Add a comment...';
  String get noComments => languageCode == 'fr' ? 'Aucun commentaire' : 'No comments';
  String get beFirstToComment => languageCode == 'fr' ? 'Soyez le premier à commenter !' : 'Be the first to comment!';
  String get commentAdded => languageCode == 'fr' ? 'Commentaire ajouté' : 'Comment added';
  String get loginToComment => languageCode == 'fr' ? 'Veuillez vous connecter pour commenter' : 'Please login to comment';
  String get following => languageCode == 'fr' ? 'Suivis' : 'Following';
  String get followers => languageCode == 'fr' ? 'Followers' : 'Followers';
  String get likes => languageCode == 'fr' ? 'J\'aime' : 'Likes';
  
  // Forgot Password
  String get forgotPasswordTitle => languageCode == 'fr' ? 'Mot de passe oublié' : 'Forgot password';
  String get sendOtp => languageCode == 'fr' ? 'Envoyer le code OTP' : 'Send OTP code';
  String get otpCode => languageCode == 'fr' ? 'Code OTP' : 'OTP code';
  String get otpHint => languageCode == 'fr' ? 'Entrez le code à 6 chiffres' : 'Enter 6-digit code';
  String get verifyCode => languageCode == 'fr' ? 'Vérifier le code' : 'Verify code';
  String get newPin => languageCode == 'fr' ? 'Nouveau PIN (4 chiffres)' : 'New PIN (4 digits)';
  String get reset => languageCode == 'fr' ? 'Réinitialiser' : 'Reset';
  String get backToLogin => languageCode == 'fr' ? 'Retour à la connexion' : 'Back to login';
  String get otpSent => languageCode == 'fr' ? 'OTP envoyé à %s\nCode: %s (pour test)' : 'OTP sent to %s\nCode: %s (for testing)';
  String get invalidOtp => languageCode == 'fr' ? 'Code OTP incorrect' : 'Invalid OTP code';
  String get passwordReset => languageCode == 'fr' ? 'Mot de passe réinitialisé avec succès' : 'Password reset successfully';
  
  // Account Creation
  String get createAccountTitle => languageCode == 'fr' ? 'Créer un compte' : 'Create account';
  String get requiredSetup => languageCode == 'fr' ? 'Créer un compte (obligatoire)' : 'Create account (required)';
  String get accountInfo => languageCode == 'fr' ? 'Informations du compte' : 'Account information';
  String get accountInfoDesc => languageCode == 'fr' 
      ? 'Chaque personne doit créer un compte en remplissant les champs ci-dessous.'
      : 'Each person must create an account by filling in the fields below.';
  String get name => languageCode == 'fr' ? 'Nom' : 'Name';
  String get ageField => languageCode == 'fr' ? 'Âge' : 'Age';
  String get homeAddress => languageCode == 'fr' ? 'Adresse domicile' : 'Home address';
  String get createAccountButton => languageCode == 'fr' ? 'Créer mon compte' : 'Create my account';
  String get saving => languageCode == 'fr' ? 'Enregistrement...' : 'Saving...';
  
  // Common
  String get now => languageCode == 'fr' ? 'Maintenant' : 'Now';
  String get minutesAgo => languageCode == 'fr' ? '%dmin' : '%dm';
  String get hoursAgo => languageCode == 'fr' ? '%dh' : '%dh';
  String get daysAgo => languageCode == 'fr' ? '%dj' : '%dd';
  String get ok => languageCode == 'fr' ? 'OK' : 'OK';
  String get cancel => languageCode == 'fr' ? 'Annuler' : 'Cancel';
  String get required => languageCode == 'fr' ? 'Champ obligatoire' : 'Required field';
  String get invalid => languageCode == 'fr' ? 'Invalide' : 'Invalid';
  
  // Payment conditions
  String get cardConditions => languageCode == 'fr'
      ? '• Votre carte sera débitée immédiatement\n• Les frais de transaction peuvent s\'appliquer\n• En cas de problème, contactez votre banque\n• Les remboursements sont traités sous 5-7 jours ouvrés'
      : '• Your card will be debited immediately\n• Transaction fees may apply\n• In case of problem, contact your bank\n• Refunds are processed within 5-7 business days';
  
  String get walletConditions => languageCode == 'fr'
      ? '• Le paiement sera débité de votre portefeuille mobile\n• Vérifiez que votre solde est suffisant\n• Les frais de transaction peuvent s\'appliquer\n• En cas de problème, contactez le support %s'
      : '• Payment will be debited from your mobile wallet\n• Make sure your balance is sufficient\n• Transaction fees may apply\n• In case of problem, contact %s support';

  // Inscription : email existant et OTP bienvenue
  String get emailMustBeValid => languageCode == 'fr'
      ? 'Utilisez un email valide (existant) pour recevoir votre code OTP'
      : 'Use a valid (existing) email to receive your OTP code';
  String get welcomeOtpSent => languageCode == 'fr'
      ? 'Bienvenue sur Today Online ! Un code OTP à 6 chiffres a été envoyé à votre email.'
      : 'Welcome to Today Online! A 6-digit OTP code has been sent to your email.';
  String get enterOtpToCompleteRegistration => languageCode == 'fr'
      ? 'Entrez le code OTP reçu par email pour finaliser l\'inscription'
      : 'Enter the OTP code received by email to complete registration';
  String get otpMustBe6Digits => languageCode == 'fr'
      ? 'L\'OTP doit contenir 6 chiffres'
      : 'OTP must be 6 digits';

  // Paiement : vérification OTP par email
  String get paymentOtpSentToEmail => languageCode == 'fr'
      ? 'Un code de vérification OTP a été envoyé à l\'email de votre compte (%s). Entrez-le pour confirmer le paiement.'
      : 'A verification OTP code has been sent to your account email (%s). Enter it to confirm payment.';
  String get enterOtpToConfirmPayment => languageCode == 'fr'
      ? 'Entrez le code OTP reçu par email pour confirmer le paiement'
      : 'Enter the OTP code received by email to confirm payment';
  String get loginRequiredForPayment => languageCode == 'fr'
      ? 'Vous devez être connecté (compte avec email) pour effectuer un paiement avec vérification OTP.'
      : 'You must be logged in (account with email) to make a payment with OTP verification.';

  // Localisation obligatoire à l'inscription
  String get locationRequired => languageCode == 'fr'
      ? 'La localisation est obligatoire pour créer un compte.'
      : 'Location is required to create an account.';
  String get enableLocation => languageCode == 'fr'
      ? 'Activer la localisation'
      : 'Enable location';
  String get locationDisabledMessage => languageCode == 'fr'
      ? 'La localisation est désactivée. Vous devez l\'activer pour pouvoir vous inscrire et enregistrer votre position.'
      : 'Location is disabled. You must enable it to register and save your position.';
  String get openSettings => languageCode == 'fr'
      ? 'Ouvrir les paramètres'
      : 'Open settings';
  String get getMyLocation => languageCode == 'fr'
      ? 'Obtenir ma position'
      : 'Get my location';
  String get locationObtained => languageCode == 'fr'
      ? 'Position enregistrée automatiquement'
      : 'Position obtained automatically';
}

extension TranslationsExtension on BuildContext {
  Translations get t {
    try {
      final languageState = LanguageScope.of(this);
      return Translations(languageState.locale.languageCode);
    } catch (_) {
      return Translations('fr');
    }
  }
}
