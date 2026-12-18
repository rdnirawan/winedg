#!/bin/sh
# Jalankan MT5 (portable) dengan Wine digiOS + tweak runtime.
# Pakai: run-mt5.sh [--full] <WINEPREFIX> "<folder terminal, mis. C:/Program Files/FBS MetaTrader 5>"
#   --full : nyalakan EdgeWebView2 (tab Market, News, Signals, asisten AI) - lebih berat (~1 GB RAM)
set -eu
FULL=0
[ "${1:-}" = "--full" ] && { FULL=1; shift; }
WINE=${WINE:-/opt/wine-digios/bin/wine}
export WINEPREFIX="${1:?WINEPREFIX}"
TERM_DIR="${2:-$WINEPREFIX/drive_c/Program Files/MetaTrader 5}"
case "$TERM_DIR" in [A-Za-z]:/*) TERM_DIR="$WINEPREFIX/drive_c/${TERM_DIR#?:/}";; esac
export DISPLAY="${DISPLAY:-:1}"
export WINEDEBUG="${WINEDEBUG:--all}"
# mscoree=b      : pakai .NET bawaan Wine (prefix lama dengan .NET asli bikin error saat upgrade)
# winemenubuilder: tidak bikin shortcut/menu
# msedgewebview2 : panel web MT5 (news/market/AI) dimatikan -> hemat ~1 GB RAM dan CPU
# (env WINEDLLOVERRIDES mengalahkan registry yang diset tune-prefix.sh)
if [ "$FULL" = 1 ]; then
    export WINEDLLOVERRIDES="${WINEDLLOVERRIDES:-mscoree=b;winemenubuilder.exe=d;msedgewebview2.exe=n,b}"
else
    export WINEDLLOVERRIDES="${WINEDLLOVERRIDES:-mscoree=b;winemenubuilder.exe=d;msedgewebview2.exe=d}"
fi
cd "$TERM_DIR"
exec "$WINE" terminal64.exe /portable
