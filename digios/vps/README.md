# Wine digiOS di VPS (Debian 13, tanpa Flatpak)

Di VPS (container LXC, Flatpak tidak bisa jalan) Wine di-build langsung
dari branch `digios` dan dipasang ke `/opt/wine-digios`.

```bash
wget https://raw.githubusercontent.com/rdnirawan/winedg/digios/digios/vps/build-debian13.sh
sh build-debian13.sh
```

Variabel opsional: `PREFIX` (default `/opt/wine-digios`), `SRC` (default
`~/winedg`), `JOBS` (default `nproc`), misalnya `JOBS=2 sh build-debian13.sh`.

Pemakaian:

```bash
/opt/wine-digios/bin/wine --version
WINEPREFIX=$HOME/.wine-digios /opt/wine-digios/bin/winecfg
```

Uninstall bersih: hapus `/opt/wine-digios`, `~/winedg` dan `~/.wine-digios`;
daftar dependensi build ada di `/opt/wine-digios/build-deps.txt` kalau mau
di-`apt-get purge` (salin dulu sebelum menghapus folder). Langkah lengkapnya
dicetak di akhir script.

Di PC lokal tetap pakai Flatpak: lihat `../flatpak/README.md`.
