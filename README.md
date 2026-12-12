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

## Compilation Android automatique (GitHub Actions)

Le workflow `.github/workflows/android-build.yml` génère le projet Android natif, applique les permissions/réglages nécessaires, puis compile :
- `app-release.apk` : installation directe sur un téléphone Android.
- `app-release.aab` : paquet Android App Bundle destiné notamment à Google Play.

Pour lancer la compilation :
1. Ouvrir l'onglet **Actions** du dépôt GitHub.
2. Sélectionner **Build Android (APK + AAB)**.
3. Cliquer sur **Run workflow** (ou pousser un commit sur `main` pour déclencher automatiquement le workflow).
4. Une fois terminé, ouvrir l'exécution et télécharger l'artefact **RdvGo-Android**.

Les deux fichiers sont regroupés dans un artefact téléchargeable pendant 30 jours.

## Permissions Android configurées

Le script `tool/configure_android.py` ajoute :
- `POST_NOTIFICATIONS` : notifications sur Android 13 et versions ultérieures.
- `VIBRATE` : vibration des notifications.
- `RECEIVE_BOOT_COMPLETED` : rétablir les rappels après redémarrage.
- `SCHEDULE_EXACT_ALARM` : rappels à l'heure exacte, avec autorisation système si nécessaire.

Il ajoute également les receivers de planification/redémarrage et active le Java core library desugaring requis par le plugin de notifications 19.x.

Les permissions de calendrier ne sont pas ajoutées : `add_2_calendar` ouvre le flux natif d'ajout d'événement et l'application ne lit pas le calendrier.

## Compilation locale

Sur une machine avec Flutter installé :

```bash
flutter create --platforms=android,ios .
python3 tool/configure_android.py
flutter pub get
flutter build apk --release
flutter build appbundle --release
```

## Configuration iOS

Ajouter dans `ios/Runner/Info.plist` les descriptions de confidentialité nécessaires au calendrier, conformément à la version de `add_2_calendar` et à la cible iOS.

## Limites à connaître

L'intégration `add_2_calendar` ouvre le flux natif d'ajout au calendrier : l'utilisateur peut devoir confirmer l'événement. Cette intégration ne synchronise pas automatiquement les modifications/suppressions ultérieures d'un rendez-vous RdvGo dans le calendrier.

Les rappels sont programmés localement. Android peut demander à l'utilisateur d'autoriser les alarmes exactes dans les réglages. Le comportement dépend aussi des restrictions du fabricant et des versions Android/iOS.

**Signature :** les builds générés par ce workflow sont des builds release de test, sans clé de signature de publication personnelle. L'AAB devra être signé avec une clé de publication avant une mise en ligne Google Play.
