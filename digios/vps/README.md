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

## Optimasi MT5 (tahap 1, runtime)

Hasil benchmark di VPS (Xeon E-2236, 2.9 GB RAM, 1 run, Algo Trading mati,
CPU/RAM = proses Wine + MT5 selama 120 detik setelah login):

| | Wine 11.0 sistem | digiOS polos | digiOS + tweak |
|---|---|---|---|
| CPU rata-rata | 72.7% | 67.8% | 18.7% |
| RAM (RSS) maks | 2264 MB | 2241 MB | 228 MB |

Login (authorized) sekitar 4 detik dan sinkron kurang dari 1 detik setelahnya di semua varian.

Penyebab utama: MT5 build baru menjalankan Microsoft EdgeWebView2 (panel web:
news, Market, asisten AI) yang memakan sekitar 1 GB RAM dan CPU terus-menerus. Dengan
`msedgewebview2.exe=d` panel-panel web itu tidak tampil (journal mencatat
"WebView2 controller creation failed"), tapi chart, trading, EA dan indikator tetap normal.

- `run-mt5.sh <prefix> "<folder terminal>"`: jalankan MT5 dengan override di atas.
- `tune-prefix.sh <prefix> "<folder terminal>"...`: simpan override ke registry prefix,
  set `MaxBars=5000` dan `NewsEnable=0` di `Config/common.ini` (backup otomatis).

ntsync: Wine digiOS sudah di-build dengan dukungan ntsync, tapi kernel VPS 6.8 (LXC)
belum punya `/dev/ntsync` (butuh kernel host 6.14+), jadi belum aktif.

### Panel Market / News / Signals

Dengan tweak hemat, panel web MT5 tidak tampil. Untuk membukanya sesekali, jalankan
dengan `run-mt5.sh --full ...`, atau pakai env
`WINEDLLOVERRIDES=msedgewebview2.exe=n,b` (env mengalahkan registry), misalnya lewat
shortcut desktop "<terminal> (Market)". Tutup lagi dan buka versi biasa kalau sudah
selesai, supaya RAM (~1 GB) kembali lega.

Jangan menjalankan `wine` versi lain (misalnya Wine 11 sistem) ke prefix yang sudah
di-upgrade ke Wine digiOS 12: Wine lama akan mencoba meng-upgrade prefix, gagal, dan
memunculkan jendela rundll32/winedbg.
