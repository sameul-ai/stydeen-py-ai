# STYDEEN PY AI

Depot source complet (application mobile Flutter 3.x / Dart 3 + backend NestJS / PostgreSQL `pgvector` / Redis) conforme au cahier des charges STYDEEN PY AI.

Principes respectes dans tout le code :
- Nom unique : STYDEEN PY AI.
- Zero simulation : aucune donnee fictive, aucune reponse pre-ecrite, aucun delai artificiel (`sleep`), aucun prix ou nom de plan code en dur.
- Zero emoji : verifie automatiquement par `scripts/check_no_emoji.py`.
- Secrets uniquement cote serveur : aucune cle API dans l'application mobile.
- Reprises reseau : delai maximal, 3 tentatives avec attente exponentielle, messages d'erreur en francais.

## Demarrage sur Termux (recommande)

Termux est parfait pour heberger ou tester le backend Node.js et pour lancer la compilation automatique de l'APK signe via GitHub Actions. Compiler Flutter + SDK Android nativement sur Termux consomme beaucoup de RAM et necessite des binaires x86_64 non supportes officiellement ; le workflow GitHub Actions compile le vrai APK gratuitement en quelques minutes.

### 1. Extraire le projet et preparer Termux

```bash
pkg update && pkg upgrade -y
pkg install -y unzip git nodejs python
unzip stydeen-py-ai.zip -d ~/stydeen-py-ai
cd ~/stydeen-py-ai
bash scripts/termux_setup.sh
```

### 2. Configurer le backend (cles API reelles cote serveur)

```bash
cd ~/stydeen-py-ai/backend
cp .env.example .env
nano .env
```

Renseignez les vraies variables :
- `DATABASE_URL` : URL PostgreSQL 16 avec extension `pgvector`.
- `JWT_ACCESS_SECRET` et `JWT_REFRESH_SECRET` : chaines aleatoires longues.
- `MODEL_API_URL`, `MODEL_API_KEY`, `MODEL_NAME` : votre fournisseur compatible OpenAI/chat-completions en streaming SSE.
- `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM` : serveur SMTP reel pour envoyer le code OTP a 6 chiffres.

Lancer les migrations Prisma puis le serveur :

```bash
npm install
npx prisma generate
npx prisma migrate deploy
npm run build
npm run start:prod
```

Pour lancer toute l'infrastructure (PostgreSQL `pgvector`, Redis, MinIO S3) sur un VPS ou PC :

```bash
docker compose up -d
```

### 3. Compiler et installer le vrai APK via GitHub Actions depuis Termux

```bash
cd ~/stydeen-py-ai
git init
git add .
git commit -m "Initial STYDEEN PY AI"
git branch -M main
git remote add origin https://github.com/VOTRE_COMPTE/stydeen-py-ai.git
git push -u origin main
```

Dans votre depot GitHub :
1. Allez dans **Settings > Secrets and variables > Actions** et ajoutez la variable `API_BASE_URL` (ex. `https://api.votre-domaine.com`).
2. Allez dans **Actions > Build STYDEEN PY AI APK** puis lancez **Run workflow**.
3. Telechargez l'artefact `stydeen-py-ai-release.apk` sur votre telephone Android et installez-le.

### 4. Verification anti-emoji obligatoire

```bash
python3 scripts/check_no_emoji.py
```

## Structure du depot

- `backend/` : API NestJS (TypeScript), schema Prisma PostgreSQL + `pgvector`, modules `auth`, `chat` (SSE), `me`, `conversations`, `projects`, `memories`, `plans`.
- `mobile/` : Application Flutter 3.x / Dart 3, design system exact (Part 4), icones SVG Lucide, fichiers ARB multilingues (`fr`, `en`, `ar` RTL, `es`, `pt`, `sw`, `ln`), navigation `go_router` et ecrans A1-A6, B1-B2, C1, F1, G1, G6, G7.
- `docs/openapi.yaml` : Specification OpenAPI 3.1.
- `scripts/check_no_emoji.py` : Test automatique anti-emoji.
- `scripts/termux_setup.sh` : Script d'installation rapide pour Termux.
- `.github/workflows/build-apk.yml` : Compilation automatique de l'APK Android.
