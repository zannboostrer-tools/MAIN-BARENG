# MAIN BARENG — MASA KECIL

Project game 3D ringan berbasis Godot 4 untuk Android landscape dan desktop. Tema: permainan tradisional Indonesia dalam satu dunia kampung.

## Fitur pada build ini
- Dunia 3D kampung dengan rumah, sekolah, taman, lapangan, pepohonan, dan area aktivitas.
- Pilihan karakter Cowok/Cewek serta pilihan warna baju.
- Kamera third-person dengan putaran 360°, sensitivitas sentuh, dan zoom roda mouse.
- Joystick virtual, lompat, jongkok, interaksi, dan kontrol keyboard desktop.
- Menu pilihan lima permainan: Petak Umpet, Polisi-Polisian, Lempar Sandal, Petak Jongkok, dan Engklek.
- Sistem koneksi multiplayer awal berbasis ENet: host room atau join menggunakan IP host, maksimal 20 peer, serta sinkronisasi posisi avatar dasar.

## Menjalankan
1. Ekstrak ZIP.
2. Buka Godot 4.3 atau lebih baru.
3. Import `project.godot`, lalu tekan Play.

## Kontrol
- Android: joystick kiri untuk bergerak, geser sisi kanan layar untuk kamera, tombol LOMPAT/JONGKOK/INTERAKSI.
- Desktop: WASD untuk bergerak, mouse untuk kamera, scroll untuk zoom, tombol Escape melepas kursor.

## Multiplayer — catatan penting
Fitur host/join ini merupakan fondasi koneksi ENet langsung melalui IP dan port UDP 24560. Agar teman dari jaringan internet berbeda dapat terhubung, host perlu alamat publik dan port forwarding atau server/VPS. Sinkronisasi avatar masih dasar; belum ada relay room-code, matchmaking, akun tersimpan, friends list, chat, sistem anti-cheat, atau server publik permanen.

## Status permainan
Lima mode sudah tersedia sebagai pilihan konsep/informasi di menu. Aturan pertandingan lengkap, sistem skor, tim, ronde, dan kondisi menang-kalah masih tahap pengembangan berikutnya. Model karakter saat ini masih placeholder 3D, bukan aset karakter final.

## Ekspor Android
Project ini belum berupa APK. Ekspor APK dilakukan dari Godot setelah memasang Android build template dan Android SDK/JDK yang sesuai.
