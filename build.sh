#!/bin/bash
set -e

WORK_DIR="$PWD/work"
OUT_DIR="$PWD/out"
PROFILE_DIR="$PWD/profile"
REPO_DIR="$PWD/local-repo/x86_64"
AUR_DIR="$PWD/aur-build"
ISO_NAME="ShinobiOS-1.0-x86_64.iso"
ZIP_NAME="ShinobiOS-1.0-x86_64.zip"

echo "=== [1/5] Проверка зависимостей на хост-системе ==="
sudo pacman -S --needed --noconfirm archiso base-devel git zip

mkdir -p "$WORK_DIR" "$OUT_DIR" "$REPO_DIR" "$AUR_DIR"

echo "=== [2/5] Подготовка AUR-пакетов (yay-bin, protonup-qt, calamares) ==="
if ! command -v yay &> /dev/null; then
    echo "Установка yay..."
    cd "$AUR_DIR"
    rm -rf yay-bin
    git clone https://archlinux.org
    cd yay-bin
    makepkg -si --noconfirm
    cp *.pkg.tar.zst "$REPO_DIR/"
fi

if [ -z "$(ls -A "$REPO_DIR"/*.pkg.tar.zst 2>/dev/null)" ]; then
    echo "Сборка protonup-qt и calamares через yay..."
    yay -S --noconfirm protonup-qt calamares
    find ~/.cache/yay/ -name "*.pkg.tar.zst" -exec cp {} "$REPO_DIR/" \;
    cp "$AUR_DIR"/yay-bin/*.pkg.tar.zst "$REPO_DIR/" 2>/dev/null || true
fi

repo-add "$REPO_DIR/shinobi-repo.db.tar.gz" "$REPO_DIR"/*.pkg.tar.zst

echo "=== [3/5] Настройка пути локального репозитория в pacman.conf ==="
sed -i '/\[shinobi-repo\]/,$d' "$PROFILE_DIR/pacman.conf"
cat << PACMAN >> "$PROFILE_DIR/pacman.conf"
[shinobi-repo]
SigLevel = Optional TrustAll
Server = file://$REPO_DIR
PACMAN

echo "=== [4/5] Сборка ISO-образа ShinobiOS ==="
sudo rm -rf "$WORK_DIR"/*
sudo mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

mv -f "$OUT_DIR"/archlinux-*-x86_64.iso "$OUT_DIR/$ISO_NAME"

echo "=== [5/5] Упаковка ISO в ZIP-архив ==="
cd "$OUT_DIR"
rm -f "$ZIP_NAME"
zip -1 "$ZIP_NAME" "$ISO_NAME"

echo "=========================================="
echo "Готово! Образ: $OUT_DIR/$ISO_NAME"
echo "Архив: $OUT_DIR/$ZIP_NAME"
echo "=========================================="
