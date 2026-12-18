#!/bin/sh
# Tweak permanen untuk prefix MT5 (jalankan saat MT5 di prefix itu TIDAK jalan).
# Pakai: tune-prefix.sh <WINEPREFIX> [folder terminal portable ...]
#  - DllOverrides di registry: msedgewebview2.exe & winemenubuilder.exe dimatikan,
#    jadi shortcut biasa juga ikut hemat. mscoree TIDAK diubah (prefix dengan .NET
#    asli tetap native; run-mt5.sh memakai mscoree=b hanya untuk Wine digiOS).
#  - Config MT5: MaxBars=5000, news dimatikan
set -eu
WINE=${WINE:-/opt/wine-digios/bin/wine}
export WINEPREFIX="${1:?WINEPREFIX}"; shift
export WINEDEBUG=-all
K='HKCU\Software\Wine\DllOverrides'
"$WINE" reg add "$K" /v winemenubuilder.exe /d "" /f >/dev/null
"$WINE" reg add "$K" /v msedgewebview2.exe /d "" /f >/dev/null
"${WINE%/wine}/wineserver" -w
for T in "$@"; do
    INI="$T/Config/common.ini"
    [ -f "$INI" ] || { echo "lewati: $INI tidak ada" >&2; continue; }
    cp "$INI" "$INI.bak-digios"
    python3 - "$INI" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-16", newline="").read()  # newline="": jaga CRLF
s = re.sub(r"MaxBars=\d+", "MaxBars=5000", s)
s = s.replace("NewsEnable=1", "NewsEnable=0")
open(p, "w", encoding="utf-16", newline="").write(s)
PY
    echo "ok: $INI (backup: common.ini.bak-digios)"
done
