#!/bin/sh
# ZERO-X for macOS / Linux - double-click to uninstall.
# Downloads the installer and injects the prompt into every client it finds.
SELF_DIR=$(cd "$(dirname "$0")" && pwd)
SCRIPT="$HOME/.zerox-mac/zerox-mac.sh"
mkdir -p "$HOME/.zerox-mac"

echo "ZERO-X - downloading the uninstaller ..."
if ! curl -fsSL "https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh" -o "$SCRIPT"; then
  echo "Download failed. Check your internet connection and try again."
  printf "Press Return to close this window ..."
  read _x
  exit 1
fi

sh "$SCRIPT" uninstall all
echo
printf "Press Return to close this window ..."
read _x
