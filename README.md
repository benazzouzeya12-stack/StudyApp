# Study Timer - Application mobile de gestion du temps d'etude

Application mobile inspiree des fonctionnalites generales de Lilo (Study Timer & Challenges).
Projet realise dans le cadre du module Developpement mobile avance (ISET Charguia).

## Fonctionnalites (MVP)

- Inscription / connexion (email + mot de passe, JWT)
- Timer d'etude : Focus (duree cible), Pomodoro (25 min / 5 min), Chronometre
- Historique des seances et statistiques (jour, 7 jours, total, serie, graphiques, par matiere)
- Challenges : Time Goal, Speed Race, Ranking Battle, Streak Challenge (code d'invitation, classement)
- Gamification : XP, niveaux, badges (First Step, Focus Master, Night Owl, Consistency, Study Champion)
- Notifications locales (objectif Focus atteint, phases Pomodoro)
- Mode hors ligne : les actions du timer sont conservees puis synchronisees au retour du reseau

## Architecture

~~~
Application Flutter (Android)  --HTTP/JSON + JWT-->  API ASP.NET Core  -->  PostgreSQL (Docker)
~~~

| Composant | Technologie |
|---|---|
| Application mobile | Flutter / Dart (provider, dio, fl_chart, flutter_local_notifications) |
| Backend | ASP.NET Core Web API (.NET 10), Entity Framework Core |
| Base de donnees | PostgreSQL 16 (Docker Compose) |
| Authentification | JWT, mots de passe haches avec BCrypt |
| Documentation API | Swagger (http://localhost:5094/swagger) |

Le projet fonctionne sur un serveur local, sans service Cloud.

## Structure du depot

~~~
StudyApp/
  docker-compose.yml        PostgreSQL
  backend/StudyApi/         API (Controllers, Models, Data, Migrations, Services, Dtos)
  mobile/study_timer/       Application Flutter
  tests/api-tests.ps1       Tests automatiques de l'API
~~~

## Installation

Prerequis : Docker Desktop, .NET SDK 10, Flutter SDK, Android Studio (emulateur Android).

1. Base de donnees :

~~~powershell
cd StudyApp
docker compose up -d
~~~

2. Backend (applique les migrations puis lance l'API) :

~~~powershell
cd backend\StudyApi
dotnet ef database update
dotnet run
~~~

Pour un telephone reel sur le meme Wi-Fi : `dotnet run --urls http://0.0.0.0:5094`
et autoriser le port 5094 dans le pare-feu Windows.

3. Application mobile :

~~~powershell
cd mobile\study_timer
flutter pub get
flutter run
~~~

Emulateur Android : l'application utilise http://10.0.2.2:5094 automatiquement.
Telephone reel : `flutter build apk --release --dart-define=API_URL=http://IP_DU_PC:5094`

4. Tests de l'API (backend et Docker lances) :

~~~powershell
powershell -ExecutionPolicy Bypass -File tests\api-tests.ps1
~~~

## API REST

| Methode | Endpoint | Fonction |
|---|---|---|
| POST | /api/auth/register | Inscription |
| POST | /api/auth/login | Connexion |
| GET / PUT | /api/users/profile | Profil |
| GET / POST | /api/subjects | Matieres |
| POST | /api/sessions/start, pause, resume, stop | Gestion d'une seance |
| GET | /api/sessions/current, history | Seance en cours, historique |
| POST | /api/sessions/sync | Synchronisation des evenements hors ligne |
| GET | /api/statistics/dashboard | Statistiques |
| POST / GET | /api/challenges | Creer / lister les challenges |
| POST | /api/challenges/{id}/join, /api/challenges/join-by-code | Rejoindre |
| GET | /api/challenges/{id}/ranking | Classement |
| GET / POST | /api/achievements, /api/achievements/check | Badges |

## Regles de gestion implementees

| Regle | Application |
|---|---|
| RG01 Validation des seances | Une seance de moins d'1 minute ou de plus de 12 h est rejetee |
| RG02 Serveur source de verite | Le temps est calcule a partir des horodatages du serveur, pas d'un compteur local |
| RG03 Anti-fraude | Pas de duree negative, une seule seance active, horodatages verifies, evenements idempotents |
| RG04 Classements | Calcules a partir des seances validees de la periode du challenge |
| RG05 Streaks | Un jour compte a partir d'1 minute d'etude, fuseau horaire du telephone pris en compte |
| RG06 Challenges | Pas d'inscription apres la date limite ou la fin du challenge |

## Limites connues / evolutions

- RG07 (confidentialite), amis, Study Rooms, chat temps reel, planificateur, ambiances sonores,
  assistant IA : prevus en versions V2 / V3 du cahier des charges.
- Pour un deploiement reel : changer le mot de passe PostgreSQL et la cle JWT (appsettings.json),
  activer HTTPS, ajouter Redis / SignalR si necessaire.

## Deploiement sur un serveur local (Docker)

Le backend, PostgreSQL et un reverse proxy Nginx tournent dans Docker, sans Cloud.

~~~powershell
docker compose -p studyserver -f docker-compose.server.yml up -d --build
~~~

- API via Nginx : http://IP_DU_SERVEUR:8088 (Swagger : /swagger)
- Les migrations de la base sont appliquees automatiquement au demarrage de l'API
- Secrets : variables DB_PASSWORD et JWT_KEY (fichier .env a la racine), a changer en production
- Sauvegarde : `scripts\backup.ps1` (pg_dump dans le dossier backups, 14 copies conservees)
- Restauration : `scripts\restore.ps1 -File backups\studydb_XXXX.dump`
- Acces hors etablissement : non disponible par defaut, utiliser un VPN plutot que d'exposer les ports
- Application mobile : `flutter build apk --release --dart-define=API_URL=http://IP_DU_SERVEUR:8088`

## Fonctions sociales et organisation (V2)

| Fonction | Endpoints principaux |
|---|---|
| Amis, invitations, classement entre amis | /api/friends, /api/friends/invite, /api/friends/leaderboard/{period} |
| Confidentialite (RG07) | /api/users/privacy (statistiques : moi seulement / amis / tout le monde) |
| Classements semaine / mois / general | /api/leaderboard/{weekly, monthly, all} |
| Planificateur (taches, priorites, retards, seance liee) | /api/tasks |
| Study Rooms (statuts en etude / en pause / hors ligne) et chat | /api/rooms, /api/rooms/{id}/messages |

Le chat des Study Rooms utilise une interrogation reguliere du serveur (toutes les 3 secondes),
adaptee au reseau local. SignalR reste une evolution possible.

## Tests

Le script `tests\api-tests.ps1` exécute 46 tests automatiques de l'API
(authentification, séances, synchronisation hors ligne, challenges, Study Rooms, planificateur, badges).
Résultat : 46 réussis, 0 échoués, en développement (port 5094) et sur le serveur Docker (port 8088).
