# RdvGo

Application Flutter / Dart de gestion et rappel de rendez-vous, conçue pour Android et iOS.

## Fonctionnalités

- Liste des rendez-vous à venir et passés, triée chronologiquement.
- Création, modification et suppression avec confirmation.
- Titre, date, heure, durée, lieu et notes.
- Rappels locaux : aucun, à l'heure, 10 min, 30 min, 1 h ou 1 jour avant.
- Persistance locale avec SharedPreferences.
- Notifications locales via flutter_local_notifications et timezone.
- Proposition d'ajout au calendrier natif via add_2_calendar.
- Interface Material 3.

## Préparer le projet Flutter

Ce dépôt contient le code Dart et les dépendances. Sur une machine avec Flutter installé :

```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

La commande flutter create génère les dossiers natifs Android/iOS manquants.

## Configuration Android requise

Dans android/app/src/main/AndroidManifest.xml, ajouter avant <application> :

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.READ_CALENDAR" />
<uses-permission android:name="android.permission.WRITE_CALENDAR" />
```

À l'intérieur de <application>, ajouter les receivers décrits dans la documentation
du plugin flutter_local_notifications pour la version utilisée.

Activer le core library desugaring dans android/app/build.gradle :
- coreLibraryDesugaringEnabled true
- sourceCompatibility et targetCompatibility JavaVersion.VERSION_17
- dépendance coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'

Vérifier le compileSdk requis par la version du plugin de notifications dans sa documentation.

## Configuration iOS

Ajouter dans ios/Runner/Info.plist les descriptions de confidentialité nécessaires
au calendrier, conformément à la version de add_2_calendar et à la cible iOS.

## Limites à connaître

add_2_calendar ouvre le flux natif d'ajout au calendrier : l'utilisateur peut devoir
confirmer l'événement. Cette intégration ne synchronise pas automatiquement les
modifications/suppressions ultérieures d'un rendez-vous RdvGo dans le calendrier.

Les rappels sont programmés localement. Android peut demander à l'utilisateur
d'autoriser les alarmes exactes dans les réglages. Le comportement dépend aussi
des restrictions du fabricant et des versions Android/iOS.

Le dépôt contient le code source Flutter, mais les projets natifs générés par
flutter create et les tests sur appareils restent à effectuer.
