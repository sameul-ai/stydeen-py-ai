#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

echo "=== STYDEEN PY AI - Preparation Termux ==="
pkg update -y
pkg install -y nodejs git python openssl

echo "Verification anti-emoji..."
python3 scripts/check_no_emoji.py

if [ ! -f backend/.env ]; then
  cp backend/.env.example backend/.env
  echo "Fichier backend/.env cree. Remplissez vos vraies cles avant de lancer le serveur."
fi

echo "Installation des dependances backend..."
cd backend
npm install

echo "Configuration terminee."
echo "Etape suivante : editez backend/.env puis lancez : cd backend && npx prisma generate && npm run build && npm run start:prod"
echo "Pour compiler l'APK Android : poussez ce depot sur GitHub et lancez le workflow Build STYDEEN PY AI APK."
