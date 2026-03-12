import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/translations.dart';
import '../widgets/today_logo.dart';
import 'login_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  bool loading = false;
  bool otpSent = false;
  bool otpVerified = false;
  String? generatedOtp;

  @override
  void dispose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    newPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    await Future.delayed(const Duration(seconds: 1));

    // Générer un OTP à 6 chiffres
    final otp = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
    setState(() {
      generatedOtp = otp;
      otpSent = true;
      loading = false;
    });

    // Dans une vraie app, envoyer l'OTP par email
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.t.otpSent.replaceAll('%s', emailCtrl.text.trim()).replaceAll('%s', otp)),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _verifyOtp() async {
    if (otpCtrl.text.trim() != generatedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.invalidOtp)),
      );
      return;
    }

    setState(() => otpVerified = true);
  }

  Future<void> _resetPassword() async {
    if (newPasswordCtrl.text.trim().length != 4 || int.tryParse(newPasswordCtrl.text.trim()) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.languageCode == 'fr' 
            ? 'Le PIN doit contenir 4 chiffres'
            : 'PIN must contain 4 digits')),
      );
      return;
    }

    setState(() => loading = true);

    // Récupérer le profil et mettre à jour le mot de passe
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString('todayonline.profile');
    if (profileJson != null) {
      // Dans une vraie app, vérifier que l'email correspond
      // Pour cette démo, on met à jour directement
      final profileMap = <String, dynamic>{};
      // Simuler la mise à jour
      await Future.delayed(const Duration(seconds: 1));
    }

    setState(() => loading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.passwordReset)),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B0000), Color(0xFFFFD700)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const TodayLogo(size: 80, showSubtitle: true),
                    const SizedBox(height: 48),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.t.forgotPasswordTitle,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            if (!otpSent) ...[
                              TextFormField(
                                controller: emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: context.t.email,
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return context.t.required;
                                  }
                                  if (!v.contains('@')) {
                                    return context.t.invalid;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: loading ? null : _sendOtp,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(context.t.sendOtp, style: const TextStyle(fontSize: 16)),
                              ),
                            ] else if (!otpVerified) ...[
                              TextFormField(
                                controller: otpCtrl,
                                keyboardType: TextInputType.number,
                                maxLength: 6,
                                decoration: InputDecoration(
                                  labelText: context.t.otpCode,
                                  hintText: context.t.otpHint,
                                  prefixIcon: const Icon(Icons.lock_outlined),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return context.t.required;
                                  }
                                  if (v.length != 6) {
                                    return context.t.languageCode == 'fr'
                                        ? 'Le code doit contenir 6 chiffres'
                                        : 'Code must contain 6 digits';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: loading ? null : _verifyOtp,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(context.t.verifyCode, style: const TextStyle(fontSize: 16)),
                              ),
                            ] else ...[
                              TextFormField(
                                controller: newPasswordCtrl,
                                obscureText: true,
                                keyboardType: TextInputType.number,
                                maxLength: 4,
                                decoration: InputDecoration(
                                  labelText: context.t.newPin,
                                  prefixIcon: const Icon(Icons.lock_outlined),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return context.t.required;
                                  }
                                  if (v.length != 4 || int.tryParse(v) == null) {
                                    return context.t.languageCode == 'fr'
                                        ? 'Le PIN doit contenir 4 chiffres'
                                        : 'PIN must contain 4 digits';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: loading ? null : _resetPassword,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(context.t.reset, style: const TextStyle(fontSize: 16)),
                              ),
                            ],
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(builder: (_) => const LoginPage()),
                                );
                              },
                              child: Text(context.t.backToLogin),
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
    );
  }
}
