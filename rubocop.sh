#!/bin/sh

SERVICE=web

# 1. Sammle Dateien und stelle sicher, dass sie noch existieren (verhindert 'No such file' Fehler)
FILES=$(git diff --name-only --cached --diff-filter=d -- '*.rb')

if [ -z "$FILES" ]; then
  echo "Keine relevanten Ruby-Dateien im Staging-Bereich."
  exit 0
fi

echo "Running RuboCop on: $FILES"

# 2. RuboCop im Container ausführen
# Wir nutzen xargs, um Probleme mit zu langen Argument-Listen oder Pfad-Formaten zu vermeiden
echo "$FILES" | xargs docker compose exec -T "$SERVICE" bundle exec rubocop -a

# 3. Nur die Dateien wieder hinzufügen, die auch wirklich existieren
git add $FILES

