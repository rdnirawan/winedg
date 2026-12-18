# digiOS Wine — Flatpak

Builds this repository's current checkout (branch `digios`) as the Flatpak
`id.digios.Wine`, so it installs and uninstalls cleanly without touching the
host's packages. Based on Flathub's `org.winehq.Wine` manifest, trimmed down
for a first build (WoW64 i386 + x86_64, no samba/krb5, winetricks,
wine-gecko or wine-mono yet).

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
rm -rf build-dir .flatpak-builder
```
