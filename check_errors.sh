#!/bin/bash

# Aller à la racine du projet
cd "$(dirname "$0")" || exit 1

echo "🔍 Vérification des dépendances..."
flutter pub get
if [ $? -ne 0 ]; then
  echo "❌ Erreur lors de l'installation des dépendances"
  exit 1
fi

echo "🔎 Analyse globale du projet avec flutter analyze..."
flutter analyze
if [ $? -ne 0 ]; then
  echo "❌ Erreurs détectées par flutter analyze"
else
  echo "✅ Aucune erreur détectée par flutter analyze"
fi

echo ""
echo "📂 Parcours manuel de tous les fichiers du projet..."

# Lister tous les fichiers du projet
find . -type f | while read -r file; do
  # Vérifier uniquement les fichiers Dart
  if [[ "$file" == *.dart ]]; then
    echo "➡️ Vérification du fichier: $file"
    dart analyze "$file" >/dev/null 2>&1
    if [ $? -ne 0 ]; then
      echo "   ❌ Erreurs dans $file"
    else
      echo "   ✅ OK"
    fi
  fi
done

echo ""
echo "🛠️ Vérification compilation Android (dry run)..."
flutter build apk --debug --dry-run >/dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "❌ Erreurs détectées pendant la build Android"
else
  echo "✅ Build Android OK"
fi

echo "🛠️ Vérification compilation iOS (dry run)..."
flutter build ios --debug --no-codesign --dry-run >/dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "❌ Erreurs détectées pendant la build iOS"
else
  echo "✅ Build iOS OK"
fi

echo ""
echo "🎉 Analyse complète terminée !"
