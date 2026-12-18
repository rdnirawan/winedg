# digiOS Wine — Flatpak

Builds this repository's current checkout (branch `digios`) as the Flatpak
`id.digios.Wine`, so it installs and uninstalls cleanly without touching the
host's packages. Based on Flathub's `org.winehq.Wine` manifest, trimmed down
(WoW64 i386 + x86_64, no samba/krb5 or winetricks). wine-gecko 2.47.4 and
wine-mono 11.3.0 are bundled.

## Requirements (one time)

```bash
sudo apt install flatpak flatpak-builder
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

## Build and install (per user)

Run from this folder (`digios/flatpak/`):

```bash
flatpak-builder --user --install-deps-from=flathub --force-clean --install build-dir id.digios.Wine.yml
```

## Single-file bundle (to copy to another machine)

```bash
flatpak build-export repo build-dir
flatpak build-bundle repo id.digios.Wine.flatpak id.digios.Wine --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo
# on the other machine:
flatpak install --user ./id.digios.Wine.flatpak
```

## Run

```bash
flatpak run id.digios.Wine winecfg
flatpak run id.digios.Wine /path/to/program.exe
```

The Wine prefix lives in `~/.var/app/id.digios.Wine/data/wine`.

## Uninstall cleanly

```bash
flatpak uninstall --user --delete-data id.digios.Wine
flatpak uninstall --user --unused
rm -rf build-dir .flatpak-builder repo id.digios.Wine.flatpak
```
