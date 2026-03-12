import 'package:flutter/material.dart';

import '../../data/api_service.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../utils/translations.dart';
import '../shell/app_shell.dart';
import '../widgets/today_logo.dart';
import 'account_page.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final telCtrl = TextEditingController(text: '+253');
  final passwordCtrl = TextEditingController();
  bool obscurePassword = true;
  bool loading = false;

  @override
  void dispose() {
    telCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final app = AppStateScope.of(context);
    final telephone = telCtrl.text.trim();
    final password = passwordCtrl.text.trim();

    // 1) Essai connexion via l'API (base de données)
    UserProfile? profile = await ApiService.login(telephone: telephone, password: password);

    // 2) Si l'API ne répond pas, fallback sur le profil local
    if (profile == null && app.profile != null &&
        app.profile!.telephone == telephone &&
        app.profile!.password == password) {
      profile = app.profile;
    }

    setState(() => loading = false);

    if (profile != null) {
      await app.saveProfile(profile);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppShell()),
        (route) => false,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Téléphone ou code PIN incorrect. Créez un compte.')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const AccountPage(requiredSetup: true),
        ),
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
                              context.t.login,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            TextFormField(
                              controller: telCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: context.t.phone,
                                hintText: context.t.phoneHint,
                                prefixIcon: const Icon(Icons.phone_android_outlined),
                                border: const OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return context.t.required;
                                }
                                final s = v.trim();
                                if (!s.startsWith('+253') || s.length != 12) {
                                  return context.t.languageCode == 'fr' 
                                      ? 'Format: +253 suivi de 8 chiffres'
                                      : 'Format: +253 followed by 8 digits';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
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
                              onPressed: loading ? null : _handleLogin,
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
                                  : Text(context.t.loginButton, style: const TextStyle(fontSize: 16)),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const ForgotPasswordPage(),
                                  ),
                                );
                              },
                              child: Text(context.t.forgotPassword),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => const AccountPage(requiredSetup: true),
                                  ),
                                );
                              },
                              child: Text(context.t.createAccount),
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
