import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api_service.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../utils/otp_service.dart';
import '../../utils/translations.dart';
import '../shell/app_shell.dart';
import '../widgets/today_logo.dart';
import 'login_page.dart';

class AccountPage extends StatefulWidget {
  final bool requiredSetup;
  const AccountPage({super.key, this.requiredSetup = false});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final formKey = GlobalKey<FormState>();

  final nomCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final telCtrl = TextEditingController(text: '+253');
  final mailCtrl = TextEditingController();
  final adresseCtrl = TextEditingController();
  final localisationCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool obscurePassword = true;
  String? profilePhotoPath;

  bool saving = false;
  bool _locationLoading = false;
  bool _locationObtained = false;

  @override
  void initState() {
    super.initState();
    _loadProfilePhoto();
    if (widget.requiredSetup) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _requestAndFetchLocation());
    }
  }

  Future<void> _loadProfilePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('todayonline.profile.photo');
    if (path != null && File(path).existsSync()) {
      setState(() => profilePhotoPath = path);
    }
  }

  Future<void> _pickProfilePhoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(context.t.takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(context.t.chooseFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final photoDir = Directory('${dir.path}/profile_photos');
    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newPath = '${photoDir.path}/photo_$timestamp.jpg';
    await File(pickedFile.path).copy(newPath);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('todayonline.profile.photo', newPath);
    setState(() => profilePhotoPath = newPath);
  }

  @override
  void dispose() {
    nomCtrl.dispose();
    ageCtrl.dispose();
    telCtrl.dispose();
    mailCtrl.dispose();
    adresseCtrl.dispose();
    localisationCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  /// Demande la permission et récupère la position. Oblige à activer la localisation si désactivée.
  Future<void> _requestAndFetchLocation() async {
    if (!mounted) return;
    setState(() => _locationLoading = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _locationLoading = false);
      if (!mounted) return;
      await _showLocationRequiredDialog(
        message: context.t.locationDisabledMessage,
        openSettings: true,
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => _locationLoading = false);
      if (!mounted) return;
      await _showLocationRequiredDialog(
        message: context.t.locationDisabledMessage,
        openSettings: true,
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      if (mounted) {
        localisationCtrl.text =
            '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        setState(() {
          _locationLoading = false;
          _locationObtained = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.locationObtained)),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _locationLoading = false);
        await _showLocationRequiredDialog(
          message: context.t.locationDisabledMessage,
          openSettings: true,
        );
      }
    }
  }

  Future<void> _showLocationRequiredDialog({
    required String message,
    bool openSettings = false,
  }) async {
    final open = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(context.t.enableLocation),
        content: Text(message),
        actions: [
          if (openSettings)
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.t.openSettings),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.t.ok),
          ),
        ],
      ),
    );
    if (open == true) {
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final profile = app.profile;

    if (profile != null && !widget.requiredSetup) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF8B0000),
                Color(0xFFD32F2F),
                Color(0xFFFFD700),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  floating: false,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: () async {
                        await app.clearProfile();
                        if (mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => LoginPage()),
                            (route) => false,
                          );
                        }
                      },
                      tooltip: context.t.disconnect,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xFF8B0000)],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          GestureDetector(
                            onTap: _pickProfilePhoto,
                            child: Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: profilePhotoPath != null && File(profilePhotoPath!).existsSync()
                                      ? ClipOval(
                                          child: Image.file(
                                            File(profilePhotoPath!),
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Container(
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [Color(0xFFFFD700), Color(0xFF8B0000)],
                                            ),
                                          ),
                                          child: const Padding(
                                            padding: EdgeInsets.all(20),
                                            child: TodayLogo(size: 40, showSubtitle: false),
                                          ),
                                        ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFFFD700),
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: const Icon(Icons.camera_alt, color: Color(0xFF8B0000), size: 18),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            profile.nom.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '✓ ${context.t.connected}',
                              style: const TextStyle(
                                color: Color(0xFF8B0000),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t.personalInfo,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B0000),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _ModernInfoCard(
                            icon: Icons.person_outline,
                            iconColor: const Color(0xFF8B0000),
                            label: context.t.fullName,
                            value: profile.nom,
                          ),
                          const SizedBox(height: 12),
                          _ModernInfoCard(
                            icon: Icons.cake_outlined,
                            iconColor: const Color(0xFFFFD700),
                            label: context.t.age,
                            value: context.t.languageCode == 'fr' ? '${profile.age} ans' : '${profile.age} years',
                          ),
                          const SizedBox(height: 12),
                          _ModernInfoCard(
                            icon: Icons.phone_android,
                            iconColor: Colors.green,
                            label: context.t.phone,
                            value: profile.telephone,
                          ),
                          const SizedBox(height: 12),
                          _ModernInfoCard(
                            icon: Icons.email_outlined,
                            iconColor: Colors.blue,
                            label: context.t.email,
                            value: profile.mail,
                          ),
                          const SizedBox(height: 12),
                          _ModernInfoCard(
                            icon: Icons.home_outlined,
                            iconColor: Colors.orange,
                            label: context.t.address,
                            value: profile.adresseDomicile,
                          ),
                          const SizedBox(height: 12),
                          _ModernInfoCard(
                            icon: Icons.location_on_outlined,
                            iconColor: Colors.red,
                            label: context.t.location,
                            value: profile.localisation,
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _prefill(profile);
                                setState(() {});
                                _showEditSheet();
                              },
                              icon: const Icon(Icons.edit),
                              label: Text(context.t.editInfo, style: const TextStyle(fontSize: 16)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B0000),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                              ),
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
      );
    }

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.requiredSetup ? context.t.requiredSetup : context.t.createAccountTitle),
          centerTitle: false,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t.accountInfo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(
                      context.t.accountInfoDesc,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nomCtrl,
                    decoration: InputDecoration(labelText: context.t.name),
                    validator: (v) => (v == null || v.trim().isEmpty) ? context.t.required : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: ageCtrl,
                    decoration: InputDecoration(labelText: context.t.ageField),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null) return context.t.invalid;
                      if (n < 10 || n > 120) return context.t.invalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: telCtrl,
                    decoration: InputDecoration(
                      labelText: context.t.phone,
                      hintText: context.t.phoneHint,
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return context.t.required;
                      final s = v.trim();
                      if (!s.startsWith('+253') || s.length != 12) {
                        return context.t.languageCode == 'fr' 
                            ? 'Format: +253 suivi de 8 chiffres'
                            : 'Format: +253 followed by 8 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: mailCtrl,
                    decoration: InputDecoration(
                      labelText: context.t.email,
                      hintText: context.t.emailMustBeValid,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) return context.t.required;
                      if (!OtpService.isValidEmail(s)) return context.t.emailMustBeValid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: passwordCtrl,
                    obscureText: obscurePassword,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: InputDecoration(
                      labelText: context.t.pin,
                      counterText: '',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return context.t.required;
                      if (v.length != 4 || int.tryParse(v) == null) {
                        return context.t.languageCode == 'fr'
                            ? 'Le PIN doit contenir 4 chiffres'
                            : 'PIN must contain 4 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: adresseCtrl,
                    decoration: InputDecoration(labelText: context.t.homeAddress),
                    validator: (v) => (v == null || v.trim().isEmpty) ? context.t.required : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: localisationCtrl,
                    readOnly: false,
                    decoration: InputDecoration(
                      labelText: context.t.location,
                      hintText: context.t.getMyLocation,
                      prefixIcon: _locationObtained
                          ? const Icon(Icons.check_circle, color: Colors.green, size: 22)
                          : null,
                      suffixIcon: _locationLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Icons.my_location),
                              onPressed: _locationLoading ? null : _requestAndFetchLocation,
                              tooltip: context.t.getMyLocation,
                            ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? context.t.locationRequired : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      if (localisationCtrl.text.trim().isEmpty) {
                        await _showLocationRequiredDialog(
                          message: context.t.locationDisabledMessage,
                          openSettings: true,
                        );
                        return;
                      }
                      final email = mailCtrl.text.trim();
                      if (!OtpService.isValidEmail(email)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.t.emailMustBeValid)),
                        );
                        return;
                      }
                      setState(() => saving = true);
                      final otp = OtpService.generateOtp6();
                      // Simuler envoi email bienvenue : "Bienvenue nouveau à compte Today Online. Votre OTP sera : [otp]"
                      await Future.delayed(const Duration(milliseconds: 800));
                      if (!mounted) return;
                      setState(() => saving = false);
                      final verified = await _showOtpVerificationDialog(
                        message: context.t.welcomeOtpSent,
                        hint: context.t.enterOtpToCompleteRegistration,
                        expectedOtp: otp,
                        testOtpHint: context.t.languageCode == 'fr'
                            ? 'Pour test, code envoyé : $otp'
                            : 'For test, code sent: $otp',
                      );
                      if (verified != true || !mounted) return;
                      setState(() => saving = true);
                      final profile = UserProfile(
                        nom: nomCtrl.text.trim(),
                        age: int.parse(ageCtrl.text.trim()),
                        telephone: telCtrl.text.trim(),
                        mail: email,
                        adresseDomicile: adresseCtrl.text.trim(),
                        localisation: localisationCtrl.text.trim(),
                        password: passwordCtrl.text.trim(),
                      );
                      // Enregistrement dans la base de données (API) si disponible
                      final fromApi = await ApiService.register(
                        nom: profile.nom,
                        age: profile.age,
                        telephone: profile.telephone,
                        mail: profile.mail,
                        adresseDomicile: profile.adresseDomicile,
                        localisation: profile.localisation,
                        password: profile.password,
                      );
                      await app.saveProfile(fromApi ?? profile);
                      setState(() => saving = false);
                      if (mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const AppShell()),
                        );
                      }
                    },
              child: Text(saving ? context.t.saving : context.t.createAccountButton),
            ),
          ],
        ),
      ),
    );
  }

  /// Affiche un dialogue pour saisir l'OTP 6 chiffres. Retourne true si le code est correct.
  Future<bool?> _showOtpVerificationDialog({
    required String message,
    required String hint,
    required String expectedOtp,
    String? testOtpHint,
  }) async {
    final otpCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(context.t.otpCode),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                if (testOtpHint != null) ...[
                  const SizedBox(height: 8),
                  Text(testOtpHint, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
                const SizedBox(height: 16),
                Form(
                  key: formKey,
                  child: TextFormField(
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: context.t.otpCode,
                      hintText: context.t.otpHint,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return context.t.required;
                      if (v.trim().length != 6) return context.t.otpMustBe6Digits;
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.t.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (otpCtrl.text.trim() != expectedOtp) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.t.invalidOtp)),
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(context.t.verifyCode),
            ),
          ],
        );
      },
    );
  }

  void _prefill(UserProfile p) {
    nomCtrl.text = p.nom;
    ageCtrl.text = p.age.toString();
    telCtrl.text = p.telephone;
    mailCtrl.text = p.mail;
    adresseCtrl.text = p.adresseDomicile;
    localisationCtrl.text = p.localisation;
    passwordCtrl.text = p.password;
  }

  void _showEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.t.languageCode == 'fr' ? 'Modifier le compte' : 'Edit account', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: nomCtrl,
                      decoration: InputDecoration(labelText: context.t.name),
                      validator: (v) => (v == null || v.trim().isEmpty) ? context.t.required : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: telCtrl,
                      decoration: InputDecoration(
                        labelText: context.t.phone,
                        hintText: context.t.phoneHint,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return context.t.required;
                        final s = v.trim();
                        if (!s.startsWith('+253') || s.length != 12) {
                          return context.t.languageCode == 'fr'
                              ? 'Format: +253 suivi de 8 chiffres'
                              : 'Format: +253 followed by 8 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: mailCtrl,
                      decoration: InputDecoration(labelText: context.t.email),
                      validator: (v) {
                        final s = (v ?? '').trim();
                        if (s.isEmpty) return context.t.required;
                        if (!s.contains('@')) return context.t.invalid;
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: obscurePassword,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      decoration: InputDecoration(
                        labelText: context.t.pin,
                        counterText: '',
                        suffixIcon: IconButton(
                          icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => obscurePassword = !obscurePassword),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return context.t.required;
                        if (v.length != 4 || int.tryParse(v) == null) {
                          return context.t.languageCode == 'fr'
                              ? 'Le PIN doit contenir 4 chiffres'
                              : 'PIN must contain 4 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: adresseCtrl,
                      decoration: InputDecoration(labelText: context.t.homeAddress),
                      validator: (v) => (v == null || v.trim().isEmpty) ? context.t.required : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: localisationCtrl,
                      decoration: InputDecoration(labelText: context.t.location),
                      validator: (v) => (v == null || v.trim().isEmpty) ? context.t.required : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final app = AppStateScope.of(context);
                  final updated = UserProfile(
                    nom: nomCtrl.text.trim(),
                    age: int.tryParse(ageCtrl.text.trim()) ?? 18,
                    telephone: telCtrl.text.trim(),
                    mail: mailCtrl.text.trim(),
                    adresseDomicile: adresseCtrl.text.trim(),
                    localisation: localisationCtrl.text.trim(),
                    password: passwordCtrl.text.trim(),
                  );
                  await app.saveProfile(updated);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(context.t.save),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _ModernInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _ModernInfoCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
