# AntrePoli - Sistem Pendaftaran Poli & Manajemen Antrean
Sebuah Studi Kasus Full-Stack Web Development yang dirancang khusus untuk mengatasi permasalahan klasik pada sistem pendaftaran layanan kesehatan (seperti rebutan kuota antrean secara bersamaan, overbooking / race condition, praktik calo digital, serta rendahnya literasi digital pengguna).
 
![Demo atau Screenshot Utama](docs/images/preview.png)

> **Live Demo:** [Link Demo](https://example.com) | **Dokumentasi API / Desain:** [Link Docs](docs/architecture.md) 

## 📌 Latar Belakang & Permasalahan Nyata
Berdasarkan riset dari berbagai pemberitaan dan keluhan masyarakat di Indonesia, beberapa masalah utama yang sering terjadi pada sistem antrean fasilitas kesehatan meliputi:
 1. Perang Kuota & Race Condition (Overbooking): Ribuan pengguna mengakses server secara bersamaan pada jam pembukaan kuota, menyebabkan server down atau jumlah antrean yang terbit melebihi kuota dokter yang tersedia.
 2. Praktik Calo Digital & Bot: Lemahnya pembatasan request (rate limiting) dan absennya pembatasan kuota per perangkat/identitas memungkinkan oknum calo memborong nomor antrean menggunakan skrip otomatis untuk diperjualbelikan.
 3. Alur UI yang Berbelit: Banyaknya menu dan alur yang rumit membuat masyarakat awam atau lansia merasa kesulitan menggunakan teknologi, yang akhirnya dimanfaatkan oleh calo sebagai perantara.
 4. Celah Keamanan Otorisasi: Risiko celah seperti Insecure Direct Object Reference (IDOR), di mana pengguna yang tidak berhak berpotensi melihat atau membatalkan nomor antrean milik pasien lain.

### 📰 Referensi Studi Kasus & Berita
 - [Kontroversi Nomor Antrean di RSMH Diduga Ada Keterlibatan Calo - Suara Publik](https://suarapublik.id/kontroversi-nomor-antrean-di-rsmh-diduga-ada-keterlibatan-calo/)
 - [Pasien Rumah Sakit Keluhkan Sistem Jual Beli Nomor Antrean BPJS oleh Oknum Calo - Kumparan](https://kumparan.com/mazjho-adriansyah/pasien-rumah-sakit-keluhkan-sistem-jual-beli-nomor-antrean-bpjs-oleh-oknum-calo)
 - [Antrian Berbelit, Pasien Menjerit - Ombudsman RI](https://ombudsman.go.id/perwakilan/news/r/pwkinternal--antrian-berbelit-pasien-menjerit)
 - [Sulitnya Daftar Online di Klinik AMC Petir, Warga Sakit Gigi 4 Hari Gagal Berobat - TribunNews86](https://www.tribunnews86.id/info-polri/3393098949/sulitnya-daftar-online-di-klinik-amc-petir-warga-sakit-gigi-4-hari-gagal-berobat)
 - [Viral Antrean Pendaftaran Pasien RSUD Wates Mengular, Ini Kata Manajemen - Detik Jogja](https://www.detik.com/jogja/berita/d-7352863/viral-antrean-pendaftaran-pasien-rsud-wates-mengular-ini-kata-manajemen)
 - [Diskusi & Laporan Warga - Instagram Reel (1)](https://www.instagram.com/reel/DgzfR8HzSYQ/)
 - [Diskusi & Laporan Warga - Instagram Reel (2)](https://www.instagram.com/reel/DT9citPkoIE/)
 - [Laporan Antrean - Suara NTB (Facebook)](https://web.facebook.com/suarantbdotcom/videos/antrean-panjang-terjadi-di-rsud-tripat-gerung-pada-senin-pagipenumpukan-terlihat/1630865911365667/)

## 🎯 Solusi Teknis & Fokus Pembelajaran
Proyek ini dibangun untuk sebagai sarana belajar sekaligus eksperimen untuk menerapkan beberapa konsep backend engineering dan web security menggunakan Node.js (Express.js):
 - Pencegahan Race Condition (Database Transaction & Row-Level Locking): Menggunakan transaksi PostgreSQL (BEGIN, SELECT ... FOR UPDATE, COMMIT/ROLLBACK) saat proses pengurangan kuota dokter agar tidak pernah terjadi overbooking meskipun ada puluhan request di milidetik yang sama.
 - Mitigasi Bot & Calo (Rate Limiting): Implementasi rate limiter pada endpoint pendaftaran untuk membatasi jumlah request per IP/perangkat dalam rentang waktu tertentu.
 - Pencegahan IDOR (Broken Object Level Authorization): Memastikan setiap endpoint sensitif (seperti melihat tiket atau membatalkan antrean) memvalidasi kepemilikan data berdasarkan identitas user yang terautentikasi (req.user.id === queue.user_id).
 - Keamanan Biometrik / Verifikasi (Konsep Passkey / WebAuthn): Eksplorasi integrasi API verifikasi biometrik perangkat (bukan menyimpan data sidik jari mentah di database atau mencocokkannya dengan data pemerintah) untuk memastikan setiap pendaftaran dilakukan oleh manusia asli di perangkat yang sah.
 - UI/UX Action-First: Menggunakan antarmuka 3 langkah (Pilih Tanggal & Poli $\rightarrow$ Pilih Dokter $\rightarrow$ Konfirmasi) yang otomatis bertransformasi menjadi Kartu Tiket / Boarding Pass Digital saat pasien sudah memiliki antrean aktif.

## 🛠️  Tech Stack
| Layer | Teknologi |
| --- | --- |
| Frontend | React, Tailwind CSS |
| Backend | Node.js (Express.js) |
| Database |  PostgreSQL |
| Infrastructure | Docker |

## 🧪 Skenario Pengujian (Security & Load Testing)
Proyek ini akan diuji dengan beberapa simulasi serangan dan beban sederhana:
 1. Simulasi Serangan Bot (Rate Limiting Test)
     - Skenario: Mengirimkan puluhan request POST /api/queues secara bersamaan dalam waktu 1 detik menggunakan skrip sederhana (misal: autocannon, k6, atau skrip Node.js Promise.all).
     - Ekspektasi: Server tidak tumbang, rate limiter memblokir request berlebih dengan status 429 Too Many Requests, dan total antrean yang berhasil terbit di database tidak melebihi kuota yang ditetapkan (zero overbooking).

 2. Pengujian Celah IDOR (Authorization Test)
     - Skenario: User A mencoba membatalkan atau mengakses detail nomor antrean milik User B dengan cara memodifikasi parameter ID pada endpoint DELETE /api/queues/:id atau GET /api/queues/:id.
     - Ekspektasi: Server menolak akses dengan status 403 Forbidden (atau 404 Not Found untuk mencegah resource enumeration).

## 🚀 Panduan Menjalankan Proyek
### Prasyarat
 - Node.js (v22+ direkomendasikan)
 - Docker
 - Git

### 1. Clone Repositori
 ```bash
 git clone https://github/gabrielsachioa/AntrePoli.git
 cd AntrePoli
 ```

### 2. Siapkan Environment Variables
 ```bash
 cp .env.example .env
 ``` 

### 3. Jalankan dengan Docker Compose
 Pertama kali menjalankan, pakai perintah ini:
 ```bash
 docker compose up --build
 ```

 Seterusnya pakai perintah berikut:
 ```bash
 docker compose up -d
 ```


## 📝 Lisensi
Proyek ini menggunakan lisensi **MIT**. Lihat file [LICENSE](LICENSE) untuk detail lengkapnya.
