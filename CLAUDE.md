# Netpulse: kecepatan internet di menu bar

App menu bar macOS 15, SwiftUI, teks Inggris, pakai sendiri. Pola project mengikuti `~/Projects/usage-indicator` (Nearcap).

## Kode dan cara menjalankan
- `Core/` paket Swift (penghitung byte, meter, jaringan aktif); tes: `cd Core && swift test`.
- `App/` + `project.yml`: `xcodegen -q && xcodebuild -project Netpulse.xcodeproj -scheme Netpulse -derivedDataPath build -quiet build`,
  lalu `open build/Build/Products/Debug/Netpulse.app`.

## Keputusan
- Sumber data: `sysctl NET_RT_IFLIST2`. Untuk app biasa macOS memberi penghitung **modulo 2³²** (langkah 1 KiB),
  jadi selisih harus dihitung dengan `&-`.
- Hanya antarmuka `en*` yang dijumlahkan (lalu lintas VPN lewat situ juga). Termasuk lalu lintas jaringan lokal.
- Total hari ini hanya dihitung saat app berjalan, disimpan di `UserDefaults`.
- Nama Wi-Fi (SSID) tidak ditampilkan karena butuh izin lokasi.
- Ikon dari `~/Projects/_ikon`.

## Log progres
- 2026-12-29: versi pertama jadi (status item dua baris, window: kecepatan, grafik 60 detik, total hari ini, jaringan
  aktif, Open at Login). 6 tes lolos; window diperiksa terang/gelap dengan unduhan uji.
- 2026-12-29: build Release disalin ke `/Applications/Netpulse.app`. Setelah ada perubahan: build dengan
  `-configuration Release`, tutup app, `ditto build/Build/Products/Release/Netpulse.app /Applications/Netpulse.app`.
