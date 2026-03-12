# Guide de construction de l'APK - Today Online Shopping

## Prérequis

1. **Flutter SDK** installé (version 3.38.3 ou supérieure)
2. **Android Studio** avec Android SDK configuré
3. **Java JDK** (version 11 ou supérieure)

## Vérification de l'environnement

```bash
flutter doctor
```

Assurez-vous que tous les composants sont marqués comme ✓.

## Construction de l'APK Release

### Méthode 1 : APK standard (recommandé)

```bash
cd today_app
flutter build apk --release
```

L'APK sera généré dans : `build/app/outputs/flutter-apk/app-release.apk`

### Méthode 2 : APK split par architecture (plus léger)

Pour réduire la taille de l'APK, vous pouvez construire des APK séparés par architecture :

```bash
# APK pour ARM64 (la plupart des appareils modernes)
flutter build apk --release --split-per-abi

# Les APK seront dans :
# - build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
# - build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
# - build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### Méthode 3 : Bundle Android (AAB) pour Google Play

Pour publier sur Google Play Store, utilisez un Android App Bundle :

```bash
flutter build appbundle --release
```

Le fichier `.aab` sera dans : `build/app/outputs/bundle/release/app-release.aab`

## Installation de l'APK sur un appareil

### Via ADB (Android Debug Bridge)

```bash
# Connecter votre appareil Android via USB
# Activer le débogage USB dans les paramètres développeur

flutter install
# ou directement :
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Via transfert de fichier

1. Copiez le fichier `app-release.apk` sur votre appareil Android
2. Ouvrez le fichier sur l'appareil
3. Autorisez l'installation depuis des sources inconnues si nécessaire
4. Suivez les instructions d'installation

## Configuration de la signature

Pour une version de production, vous devez signer l'APK avec une clé de signature.

### Créer une clé de signature

```bash
keytool -genkey -v -keystore ~/today-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias today
```

### Configurer la signature dans Android

Éditez `android/app/build.gradle.kts` :

```kotlin
android {
    ...
    signingConfigs {
        create("release") {
            storeFile = file("../today-release-key.jks")
            storePassword = "VOTRE_MOT_DE_PASSE"
            keyAlias = "today"
            keyPassword = "VOTRE_MOT_DE_PASSE"
        }
    }
    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

## Informations sur l'APK généré

- **Taille** : ~45 MB (APK standard)
- **Architectures supportées** : ARM64, ARM32, x86_64
- **Version minimale Android** : API 21 (Android 5.0)
- **Version cible Android** : API 34 (Android 14)

## Dépannage

### Erreur : "Gradle build failed"

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### Erreur : "SDK location not found"

Vérifiez que `ANDROID_HOME` est configuré dans vos variables d'environnement.

### Réduire la taille de l'APK

1. Utilisez `--split-per-abi` pour créer des APK séparés
2. Activez la compression ProGuard dans `android/app/build.gradle.kts`
3. Optimisez les images et assets

## Commandes utiles

```bash
# Nettoyer le projet
flutter clean

# Obtenir les dépendances
flutter pub get

# Analyser le code
flutter analyze

# Tester l'application
flutter test

# Exécuter en mode debug
flutter run

# Exécuter en mode release
flutter run --release
```

## Structure du projet

```
today_app/
├── lib/
│   ├── main.dart                 # Point d'entrée
│   └── src/
│       ├── app.dart              # Configuration de l'app
│       ├── data/
│       │   └── mock_data.dart   # Données locales (sans API)
│       ├── models/
│       │   └── models.dart      # Modèles de données
│       ├── state/
│       │   └── app_state.dart   # État global (panier, favoris)
│       ├── theme/
│       │   └── today_theme.dart # Thème de l'application
│       └── ui/
│           ├── pages/           # Pages de l'application
│           ├── widgets/         # Widgets réutilisables
│           └── shell/          # Navigation principale
├── android/                     # Configuration Android
├── ios/                         # Configuration iOS
└── pubspec.yaml                 # Dépendances Flutter
```

## Support

Pour toute question ou problème, consultez la documentation Flutter :
- https://docs.flutter.dev/deployment/android
