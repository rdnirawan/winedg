#!/bin/sh
# Build & install Wine digiOS langsung di VPS Debian 13 (trixie), tanpa Flatpak.
# Semua hasil masuk ke $PREFIX, jadi uninstall cukup hapus folder itu.
set -eu

PREFIX=${PREFIX:-/opt/wine-digios}
SRC=${SRC:-$HOME/winedg}
JOBS=${JOBS:-$(nproc)}
REPO=https://github.com/rdnirawan/winedg.git
BRANCH=digios

MONO_VER=11.3.0
MONO_SHA=54a1b0111c3fe4b785eae688af94d27e64995707ad648b6fee8000381b80d298
GECKO_VER=2.47.4
GECKO_X86_SHA=2cfc8d5c948602e21eff8a78613e1826f2d033df9672cace87fed56e8310afb6
GECKO_X64_SHA=fd88fc7e537d058d7a8abf0c1ebc90c574892a466de86706a26d254710a82814

DEPS="git ca-certificates wget xz-utils build-essential flex bison gcc-mingw-w64 pkg-config
libx11-dev libfreetype-dev libxext-dev libxrandr-dev libxi-dev libxcursor-dev
libxinerama-dev libxcomposite-dev libgl-dev libegl-dev libvulkan-dev libwayland-dev
libxkbcommon-dev libasound2-dev libpulse-dev libdbus-1-dev libfontconfig-dev
libgnutls28-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev libsdl2-dev
libudev-dev libusb-1.0-0-dev libcups2-dev libkrb5-dev libpcap-dev libunwind-dev"

# 1. Dependensi build (daftarnya disimpan untuk dibersihkan nanti)
sudo apt-get update
# shellcheck disable=SC2086
sudo apt-get install -y --no-install-recommends $DEPS
sudo mkdir -p "$PREFIX"
echo "$DEPS" | tr ' ' '\n' | grep -v '^$' | sudo tee "$PREFIX/build-deps.txt" >/dev/null

# 2. Ambil source (shallow clone branch digios)
if [ -d "$SRC/.git" ]; then
    git -C "$SRC" pull --ff-only
else
    git clone --depth 1 -b "$BRANCH" "$REPO" "$SRC"
fi

# 3. Build out-of-tree, WoW64 (tidak perlu multiarch i386)
mkdir -p "$SRC/build"
cd "$SRC/build"
../configure --prefix="$PREFIX" --enable-archs=i386,x86_64 --disable-tests
nice make -j"$JOBS"
sudo make install

# 4. wine-mono & wine-gecko (cek sha256), supaya prefix baru tidak minta download
fetch() { # url sha256 tujuan
    tmp=$(mktemp)
    wget -q -O "$tmp" "$1"
    echo "$2  $tmp" | sha256sum -c - >/dev/null || { echo "sha256 salah: $1" >&2; rm -f "$tmp"; exit 1; }
    sudo mkdir -p "$3"
    sudo tar -xJf "$tmp" -C "$3"
    rm -f "$tmp"
}
fetch "https://dl.winehq.org/wine/wine-mono/$MONO_VER/wine-mono-$MONO_VER-x86.tar.xz" "$MONO_SHA" "$PREFIX/share/wine/mono"
fetch "https://dl.winehq.org/wine/wine-gecko/$GECKO_VER/wine-gecko-$GECKO_VER-x86.tar.xz" "$GECKO_X86_SHA" "$PREFIX/share/wine/gecko"
fetch "https://dl.winehq.org/wine/wine-gecko/$GECKO_VER/wine-gecko-$GECKO_VER-x86_64.tar.xz" "$GECKO_X64_SHA" "$PREFIX/share/wine/gecko"

# 5. Selesai
cat <<MSG

Wine digiOS terpasang di $PREFIX
  Cek versi : $PREFIX/bin/wine --version
  Konfigurasi: WINEPREFIX=\$HOME/.wine-digios $PREFIX/bin/winecfg

Uninstall bersih:
  cp $PREFIX/build-deps.txt ~/wine-digios-deps.txt
  sudo rm -rf $PREFIX $SRC \$HOME/.wine-digios
  # opsional, hapus dependensi build:
  sudo apt-get purge \$(cat ~/wine-digios-deps.txt) && sudo apt-get autoremove
  # (hati-hati: git/wget/ca-certificates mungkin dipakai hal lain, hapus dari daftar dulu kalau perlu)
MSG
