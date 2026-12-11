
#!/usr/bin/env bash
set -euo pipefail

if [[ $(id -u) -ne 0 ]]; then
    echo "[error] this script must run as root!"
    exit 1
fi

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_DIR="$PROJECT_DIR/src/"

if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "[error] source directory does not exist!"
    exit 1
fi

echo "[info] checking prerequisites"

if [[ -d /boot/grub ]]; then
    GRUB_PATH="/boot/grub"
elif [[ -d /boot/grub2 ]]; then
    GRUB_PATH="/boot/grub2"
else
    echo "[error] couldn't find a GRUB directory!"
    exit 1
fi

DEST_DIR="$GRUB_PATH/themes/la-peace-grub/"

echo "[info] hi im la peace"

echo "[warn] you are currently installing the la-peace-grub theme onto your computer."
echo "please review these directories manually before continuing..."
echo ""
echo "GRUB_PATH=$GRUB_PATH, SOURCE_DIR=$SOURCE_DIR, DEST_DIR=$DEST_DIR"
echo
read -rp "continue? [y/N] " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "[info] installation cancelled!"
    exit 0
fi

echo "[info] generating theme configuration"
TEMP_THEME="$(mktemp)"
trap 'rm -f "$TEMP_THEME"' EXIT

cat >> "$TEMP_THEME" <<EOF
loadfont $DEST_DIR/fonts/NunitoExtraLarge.pf2
loadfont $DEST_DIR/fonts/NunitoLarge.pf2
loadfont $DEST_DIR/fonts/NunitoMedium.pf2
loadfont $DEST_DIR/fonts/NunitoSmall.pf2
EOF

cat "$SOURCE_DIR/theme.txt" >> "$TEMP_THEME"

echo "[info] creating destination directory at $DEST_DIR"
mkdir -p "$DEST_DIR"

echo "[info] copying theme files from $SOURCE_DIR to $DEST_DIR"
rm -rf "${DEST_DIR:?}"*
cp -r "$SOURCE_DIR". "$DEST_DIR"
cp "$TEMP_THEME" "$DEST_DIR/theme.txt"
rm "$TEMP_THEME"

echo "[success] done! :D"
echo "[success] now, if you want to enable this theme, you want to add/modify this line in /etc/default/grub:"
echo
echo "    GRUB_THEME=${DEST_DIR}theme.txt"
echo
echo "[success] ...and then regenerate your grub configuration. make sure to do that, duh"
