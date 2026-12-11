#!/usr/bin/env bash
# Creates the Pizza Technologies Android signing key for Lugha Zetu and sets up GitHub signing.
# Usage (Mac or Linux):  bash create-signing-key.sh
# Needs Java (keytool). Optional: GitHub CLI (gh), signed in, to add the secrets automatically.
set -euo pipefail

REPO="pizzatechies/lingo"
ALIAS="lughazetu"
FILE="pizza-technologies.jks"
DNAME="CN=Pizza Technologies, O=Pizza Technologies, C=KE"

say() { printf '\n\033[1m%s\033[0m\n' "$1"; }

if ! command -v keytool >/dev/null 2>&1; then
  say "Java is not installed."
  echo "Install the free Temurin JDK from https://adoptium.net (or on Mac: brew install --cask temurin), then run this again."
  exit 1
fi
if [ -e "$FILE" ]; then
  say "$FILE already exists here — not overwriting it. Move it away first if you really want a new key."
  exit 1
fi

# Password: from LUGHA_KEY_PASSWORD if set, otherwise ask (hidden, twice).
PASS="${LUGHA_KEY_PASSWORD:-}"
if [ -z "$PASS" ]; then
  while true; do
    read -r -s -p "Choose a password for the key (8+ characters): " PASS; echo
    read -r -s -p "Type it again: " PASS2; echo
    if [ "${#PASS}" -lt 8 ]; then echo "Too short, try again."; elif [ "$PASS" != "$PASS2" ]; then echo "They don't match, try again."; else break; fi
  done
fi

say "1/3  Creating the key…"
keytool -genkeypair -keystore "$FILE" -alias "$ALIAS" -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "$DNAME" -storepass "$PASS" -keypass "$PASS" -noprompt >/dev/null 2>&1
echo "Created $FILE (valid for ~27 years)."

B64=$(base64 < "$FILE" | tr -d '\n')

say "2/3  Adding it to GitHub…"
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  printf '%s' "$B64"   | gh secret set ANDROID_KEYSTORE_BASE64   --repo "$REPO"
  printf '%s' "$PASS"  | gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$REPO"
  printf '%s' "$ALIAS" | gh secret set ANDROID_KEY_ALIAS         --repo "$REPO"
  printf '%s' "$PASS"  | gh secret set ANDROID_KEY_PASSWORD      --repo "$REPO"
  echo "All four secrets were added to $REPO. Nothing else to paste."
else
  printf '%s' "$B64" > keystore-base64.txt
  if command -v pbcopy >/dev/null 2>&1; then printf '%s' "$B64" | pbcopy; COPIED=" (also copied to your clipboard)"
  elif command -v xclip >/dev/null 2>&1; then printf '%s' "$B64" | xclip -selection clipboard; COPIED=" (also copied to your clipboard)"
  else COPIED=""; fi
  echo "Open https://github.com/$REPO/settings/secrets/actions/new and add these four secrets:"
  echo "  ANDROID_KEYSTORE_BASE64   = the contents of keystore-base64.txt$COPIED"
  echo "  ANDROID_KEYSTORE_PASSWORD = your password"
  echo "  ANDROID_KEY_ALIAS         = $ALIAS"
  echo "  ANDROID_KEY_PASSWORD      = your password"
  echo "Then delete keystore-base64.txt."
fi

say "3/3  Back it up"
echo "Save $FILE AND your password in two safe places (e.g. a password manager + a USB drive)."
echo "Without them, Lugha Zetu can never be updated again."
echo
keytool -list -v -keystore "$FILE" -storepass "$PASS" 2>/dev/null | grep -E "Owner:|SHA256:" | head -2
echo
echo "Done. Tell Claude \"done\" to build the signed app."
