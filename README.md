# ✈️ TripFit

> Your Budget-Friendly Travel Companion 🇮🇩

**TripFit** adalah aplikasi rekomendasi perjalanan wisata di Indonesia yang membantu pengguna menyusun rencana liburan berdasarkan kota tujuan, kategori wisata, anggaran, dan durasi perjalanan. TripFit dirancang untuk membantu mahasiswa dan pelajar menemukan destinasi yang relevan tanpa mengabaikan keterbatasan biaya.

## ✨ Fitur Utama

- 🧭 **Rekomendasi Destinasi** — rekomendasi wisata berdasarkan kota dan kategori pilihan pengguna.
- 🗓️ **Itinerary Harian** — susunan perjalanan untuk durasi 1–3 hari dengan batas anggaran harian.
- 🔄 **Alternatif Destinasi** — pilihan alternatif berdasarkan kategori maupun anggaran.
- 💰 **Estimasi Biaya** — perkiraan biaya destinasi dan ringkasan anggaran perjalanan.
- 🗺️ **Peta Destinasi** — membantu pengguna melihat lokasi tempat wisata.
- ❤️ **Favorit** — menyimpan destinasi yang ingin dikunjungi.
- 🎒 **Trips** — menyimpan rencana perjalanan pengguna.

## 🛠️ Teknologi yang Digunakan

| Bagian | Teknologi |
|---|---|
| 📱 Mobile Frontend | Flutter (Dart) |
| ⚙️ Backend | Laravel (PHP) |
| 🗄️ Database | MySQL |
| 🧪 API Testing | Postman |
| 🔧 Database Management | HeidiSQL |
| 🌍 Peta | OpenStreetMap |

## 🧠 Metode Rekomendasi

TripFit menerapkan pendekatan **Content-Based Recommendation** dengan representasi kategori menggunakan **One-Hot Encoding** dan pengukuran kedekatan menggunakan **Euclidean Distance**.

Alur rekomendasi:

1. 🧩 Kategori pilihan pengguna dan kategori setiap destinasi diubah menjadi vektor biner (*One-Hot Encoding*).
2. 📐 Sistem menghitung jarak Euclidean antara vektor preferensi pengguna dan vektor setiap destinasi di kota yang dipilih.
3. 📊 Destinasi diurutkan berdasarkan jarak terkecil. Jika jarak sama, sistem mempertimbangkan rating, kemudian estimasi biaya.
4. 🎯 Sistem membedakan rekomendasi utama dan alternatif kategori, serta menyediakan alternatif anggaran jika biaya destinasi melebihi batas harian.
5. 🗓️ Itinerary disusun dengan memilih destinasi secara berurutan berdasarkan ketersediaan kandidat dan sisa anggaran harian.

> **Catatan:** Mekanisme pemeringkatan TripFit memiliki kemiripan dengan prinsip K-Nearest Neighbors (KNN), yaitu memanfaatkan kedekatan jarak untuk menemukan destinasi yang paling dekat dengan preferensi pengguna. Namun, implementasinya bukan KNN klasik karena tidak menetapkan nilai *K* maupun melakukan voting kelas. Sistem menghitung jarak terhadap seluruh destinasi yang tersedia, kemudian mengurutkannya untuk memperoleh destinasi terdekat.

## 🏞️ Kategori Wisata

- 🌄 Alam & Pegunungan
- 🏖️ Pantai & Bahari
- 🏛️ Budaya & Sejarah
- 🍜 Kuliner
- 🎡 Hiburan & Rekreasi
- 🕌 Religi

## 🚀 Menjalankan Project

TripFit terdiri dari dua bagian, yaitu backend Laravel dan frontend Flutter.

### 1. ⚙️ Backend

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Atur koneksi database MySQL pada file `.env`, lalu jalankan:

```bash
php artisan migrate --seed
php artisan serve
```

> Sesuaikan proses migrasi dan seeding dengan konfigurasi database project.

### 2. 📱 Frontend

```bash
cd frontend
flutter pub get
flutter run
```

Pastikan konfigurasi base URL API pada aplikasi mengarah ke backend yang sedang berjalan. Untuk emulator atau perangkat fisik, gunakan alamat host yang sesuai.

## 📁 Struktur Direktori

```text
TripFit/
├── backend/     # Laravel REST API
└── frontend/    # Flutter mobile application
```

## 📌 Status Project

TripFit dikembangkan sebagai project tugas akhir semester (UAS) dengan aplikasi mobile Flutter, backend REST API Laravel, dan database MySQL.

---

<p align="center">
  ✈️ <b>Explore Indonesia, Within Your Budget!</b> 🇮🇩
</p>
