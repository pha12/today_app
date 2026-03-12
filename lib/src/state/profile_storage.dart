import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class ProfileStorage {
  static const _kPrefix = 'todayonline.profile.';

  static Future<UserProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final mail = prefs.getString('${_kPrefix}mail') ?? '';
    if (mail.trim().isEmpty) return null;

    final id = prefs.getInt('${_kPrefix}id');
    final nom = prefs.getString('${_kPrefix}nom') ?? '';
    final age = prefs.getInt('${_kPrefix}age') ?? 0;
    final telephone = prefs.getString('${_kPrefix}telephone') ?? '';
    final adresse = prefs.getString('${_kPrefix}adresseDomicile') ?? '';
    final localisation = prefs.getString('${_kPrefix}localisation') ?? '';
    final password = prefs.getString('${_kPrefix}password') ?? '';

    return UserProfile(
      id: id,
      nom: nom,
      age: age,
      telephone: telephone,
      mail: mail,
      adresseDomicile: adresse,
      localisation: localisation,
      password: password,
    );
  }

  static Future<void> save(UserProfile p) async {
    final prefs = await SharedPreferences.getInstance();
    if (p.id != null) await prefs.setInt('${_kPrefix}id', p.id!);
    await prefs.setString('${_kPrefix}nom', p.nom);
    await prefs.setInt('${_kPrefix}age', p.age);
    await prefs.setString('${_kPrefix}telephone', p.telephone);
    await prefs.setString('${_kPrefix}mail', p.mail);
    await prefs.setString('${_kPrefix}adresseDomicile', p.adresseDomicile);
    await prefs.setString('${_kPrefix}localisation', p.localisation);
    await prefs.setString('${_kPrefix}password', p.password);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in [
      'id',
      'nom',
      'age',
      'telephone',
      'mail',
      'adresseDomicile',
      'localisation',
      'password',
    ]) {
      await prefs.remove('${_kPrefix}$k');
    }
  }
}

