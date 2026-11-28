# MEDBLOCKS

![ci](https://github.com/Medblocksup/medblocks_mobile_app/actions/workflows/ci.yml/badge.svg)

Application mobile de traçabilité des lots pharmaceutiques : lecture du code
porté par la boîte, résolution du lot, affichage de la provenance déclarée.

Publiée sur l'App Store (n° 6504901422) et sur Google Play
(com.medblocks.medblockseu).

## Périmètre actuel
- Catalogue et fiches produit : composition, dosage, précautions
- Lecture de code et écran de résultat de vérification
- Suivi de catalogue et de lots
- Compte utilisateur et favoris
- E-pharmacie et rendez-vous indiqués « Coming soon »

## Stack
Flutter (Dart) et API Laravel.

## Arborescence
| Dossier | Contenu |
|---|---|
| `lib/data/models` | modèles de données |
| `lib/data/services` | accès réseau et stockage |
| `lib/data/utilities` | utilitaires |
| `lib/presentation/state_holders` | état et contrôleurs |
| `lib/presentation/ui/screen` | écrans |
| `lib/presentation/ui/widgets` | composants réutilisables |
| `lib/assets` | polices et images |
| `test` | tests unitaires |

## Historique des versions
| Version | Date | Contenu |
|---|---|---|
| 1.1.0 | 26/11/2026 | lecture QR et GS1, vérification de lots et historique récent |
| 1.0.6 | 08/08/2026 | refonte d'interface, pages 16 KB |
| 1.0.3 | 12/06/2025 | corrections, publication Play Store |
| 1.0.2 | 15/04/2025 | corrections d'interface |
| 1.0.1 | 15/04/2025 | première publication, fonctions e-pharmacie |

## Limites connues
- Lecture GS1 limitée à la recherche d’un lot à partir du GTIN (01) et du lot (10).
- Vérification des lots en démonstration ; registre Fabric de production à connecter.
- Pas d’intégration avec les logiciels de caisse.

## Configuration locale
`android/app/keystore.properties` et `android_jks/` ne sont pas versionnés.

```
fvm flutter pub get
fvm flutter run
fvm flutter test
```


## Démonstration locale sur Android

Sur EndeavourOS ou Arch Linux, le script ci-dessous prépare l’environnement
Android, puis lance l’application sur un téléphone Android connecté en USB
avec le débogage USB activé. Il utilise des outils dédiés dans
`${XDG_DATA_HOME:-$HOME/.local/share}/medblocks`. Le script démarre ou
réutilise l’API locale et configure le transfert USB.

```sh
bash medblocks_mobile_app/tool/run-local-android.sh
```

Pour reconnecter une application déjà installée sans reconstruire l’APK :

```sh
MEDBLOCKS_DEMO_PORT=8002 bash medblocks_mobile_app/tool/connect-local-api.sh
```

1. Depuis la racine de l’espace de travail, lancer l’API avec PHP et
   `pdo_sqlite` disponibles.

   ```sh
   bash backend/medblocks.appsowk.org/scripts/serve-demo.sh
   ```

   Le serveur écoute sur `127.0.0.1:8000` et utilise
   `database/medblocks-demo.sqlite` dans le projet Laravel.

2. Avec Flutter 3.27.2, l’Android SDK 36, le NDK 27.0.12077973 et un émulateur Android démarré,
   exécuter dans un autre terminal.

   ```sh
   cd medblocks_mobile_app
   flutter pub get
   flutter run --dart-define=MEDBLOCKS_API_URL=http://10.0.2.2:8000/api
   ```

   Pour essayer la caméra d’un téléphone Android connecté en USB, activer
   le débogage USB et utiliser `adb reverse tcp:8000 tcp:8000`, puis
   lancer l’app avec `--dart-define=MEDBLOCKS_API_URL=http://127.0.0.1:8000/api`.

Si le port 8000 est occupé par un autre service, démarrer l’API avec
`MEDBLOCKS_DEMO_PORT=8001 bash backend/medblocks.appsowk.org/scripts/serve-demo.sh`.
Utiliser la même variable pour le script Android. Pour une app déjà en cours
de compilation ou déjà installée, `adb -d reverse tcp:8000 tcp:8001` suffit
à rediriger le trafic USB vers le nouveau port.

### Catalogue et connexion en local

Le script de l’API alimente les catégories, les fiches produit et les lots de
démonstration. En mode local, il écrit les codes de connexion dans un journal.
Après avoir demandé un code depuis l’application, lire le dernier message dans
ce fichier depuis la racine de l’espace de travail.

```sh
tail -n 40 backend/medblocks.appsowk.org/storage/logs/medblocks-demo-mail.log
```

Pour activer l’envoi par SMTP, configurer les paramètres `MAIL_HOST`,
`MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_ENCRYPTION` et
`MAIL_FROM_ADDRESS` dans l’environnement du serveur ou dans son fichier
`.env`, puis redémarrer le script avec `MEDBLOCKS_DEMO_MAILER=smtp`.

## Vérifier un lot de démonstration

Dans le fichier `.env` du serveur de développement, définir
`MEDBLOCKS_DEMO_ENABLED=true`. Depuis le projet Laravel, préparer la base de
développement avec `php artisan migrate` puis
`php artisan db:seed --class=MedicineDemoSeeder`.

Lancer l’application avec `--dart-define=MEDBLOCKS_API_URL=https://api-de-test.example/api`
en utilisant l’adresse de l’API de développement. Le lot `DEMO-A24` peut être
lu dans les deux modes du scanner.

| Mode | Données du code de démonstration |
|---|---|
| QR code | `medblocks:batch:09999990000019:DEMO-A24` |
| Barcode | GS1 DataMatrix `(01)09999990000019(17)280512(10)DEMO-A24(21)DEMO001` |

Un QR identique avec le lot `UNKNOWN` permet d’essayer le parcours de signalement.

Pour tester un DataMatrix publié par France MVO, ouvrir le cas **O1** ou **O2** (page 2)
du [jeu de test n°5 v9](https://www.france-mvo.fr/wp-content/uploads/2025/07/Fiche-Technique-Jeu-de-test-DM-n%C2%B05_V9FR.pdf)
et le scanner en mode **Barcode**. Le lot `A12W123` et son trajet de démonstration
sont inclus dans `MedicineDemoSeeder`. Dans le cas O2, le jour de péremption
est encodé avec `00` et la date affichée provient de la fiche du lot.
