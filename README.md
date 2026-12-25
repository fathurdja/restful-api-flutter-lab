# RESTful API + Flutter Hands-on Lab

Repositori materi dan praktikum integrasi **RESTful API** pada aplikasi mobile **Flutter** menggunakan **Mock API** (cepat, ringan, dan mudah dipahami pemula).

---

## 📂 Struktur Repositori

```text
restful-api-flutter-lab/
├── README.md                              # Penjelasan konsep, Mock API, dan langkah build Flutter
├── lab/
│   └── HANDS_ON_LAB_RESTFUL_API.md        # Panduan lengkap Hands-on Lab langkah demi langkah
├── mock-api/                              # Local Mock REST API Server (Node.js, zero-dependency)
│   ├── package.json
│   └── server.js                          # CRUD /posts + CORS + live HTTP log di terminal
└── flutter_app/                           # Aplikasi Flutter CRUD langsung hit Mock API
    ├── lib/
    │   ├── main.dart                      # Entrypoint Material 3
    │   ├── models/post.dart               # Model Dart + fromJson() / toJson()
    │   ├── services/api_service.dart      # Service HTTP (GET, POST, PUT, DELETE) + HTTP Logger
    │   └── screens/post_list_screen.dart  # UI CRUD + JSON Viewer + HTTP Activity Inspector
    └── test/                              # Unit test Model, ApiService (MockClient), & Widget
```

---

## 🧠 Penjelasan Singkat RESTful API (Untuk Orang Awam)

Bayangkan **RESTful API** seperti **pelayan di sebuah restoran**:
- **Pelanggan** = Aplikasi Mobile di HP pengguna (**Flutter**).
- **Pelayan (Waiter)** = **RESTful API** — mengantar pesanan (*Request*) dan membawa hasil (*Response*) lewat HTTP.
- **Dapur** = **Server & Database** tempat data disimpan dan diolah secara aman (pelanggan tidak boleh langsung masuk dapur).

### 4 Aksi HTTP Utama (CRUD)

| Method | Fungsi | Contoh Endpoint | Status Code Sukses |
| :--- | :--- | :--- | :--- |
| `GET` | Mengambil / membaca data | `GET /posts` | `200 OK` |
| `POST` | Menambah data baru | `POST /posts` | `201 Created` |
| `PUT` | Memperbarui data | `PUT /posts/1` | `200 OK` |
| `DELETE` | Menghapus data | `DELETE /posts/1` | `200 OK` |

### Kelebihan & Kekurangan RESTful API
- **Kelebihan:** Sederhana (berbasis standar HTTP), format **JSON** ringan & hemat kuota, *stateless* (mudah diskalakan), independen platform (1 API melayani Android, iOS, Web, IoT), serta mendukung *caching*.
- **Kekurangan:** Rawan *over-fetching* (data dikirim terlalu banyak), *under-fetching* (butuh beberapa request untuk 1 halaman), tidak *real-time* secara bawaan (butuh WebSocket/SSE untuk chat live), dan butuh dokumentasi rapi (OpenAPI/Swagger).

### Kenapa RESTful API Melekat pada Aplikasi Mobile seperti Flutter?
1. **1 Codebase Flutter + 1 REST API:** Aplikasi Android, iOS, dan Web berbagi kode Dart yang sama dan memanggil endpoint JSON yang sama.
2. **Ramah Jaringan Seluler:** Payload JSON kecil & *stateless*, tetap responsif di jaringan 4G/5G yang naik-turun.
3. **Keamanan Data Terjaga:** HP pengguna tidak pernah terhubung langsung ke database — REST API menjadi gerbang aman (validasi & autentikasi token).
4. **Ekosistem Matang:** Cukup `package:http` + `dart:convert` (`fromJson`/`toJson`), aplikasi Flutter langsung hidup.

---

## 🧪 Cara Kerja Mock API di Repositori Ini

Aplikasi Flutter ini mendukung **2 mode Mock API** dengan struktur JSON yang sama persis — Anda bisa berpindah antar keduanya **langsung dari dalam aplikasi (1 klik pada banner atas layar)**:

### Opsi 1 — JSONPlaceholder (Default, Tanpa Setup!)
- **Base URL:** `https://jsonplaceholder.typicode.com`
- Langsung aktif begitu aplikasi dijalankan. Tidak perlu menyalakan backend apa pun.
- *Catatan:* `POST`, `PUT`, dan `DELETE` di JSONPlaceholder disimulasikan oleh server (mengembalikan status `201`/`200` valid, tetapi data di server publik tidak berubah permanen saat di-refresh).

### Opsi 2 — Local Mock API Server (`mock-api/server.js`)
Cocok untuk demo di kelas atau saat internet lambat — **tanpa `npm install`** (murni built-in Node.js):

```bash
cd mock-api
node server.js
```

- **Web / Desktop / iOS Simulator:** `http://localhost:3000/posts`
- **Android Emulator:** `http://10.0.2.2:3000/posts`
- **Kelebihan:** Perubahan `POST`, `PUT`, dan `DELETE` **benar-benar tersimpan di memori** selama server berjalan, dan setiap request dari Flutter langsung tercetak live di terminal.

---

## 🚀 Langkah-Langkah Menjalankan & Build Aplikasi Flutter

### Prasyarat
- **Flutter SDK** terpasang (`flutter doctor` tanpa error pada target platform yang ingin dijalankan)
- **Emulator Android / Perangkat Android / iOS Simulator / Browser Chrome**
- *(Opsional)* **Node.js 18+** jika ingin menggunakan Local Mock API

### 1. Clone Repositori & Install Dependency

```bash
git clone https://github.com/fathurdja/restful-api-flutter-lab.git
cd restful-api-flutter-lab/flutter_app
flutter pub get
```

### 2. Cek Kualitas Kode & Jalankan Unit Test

```bash
flutter analyze
flutter test
```

Pastikan semua test (`post_model_test.dart`, `api_service_test.dart`, `widget_test.dart`) lolos.

### 3. Jalankan Aplikasi (Mode Development / Debug)

```bash
# Lihat perangkat yang tersedia (Android, iOS, Chrome, dll.)
flutter devices

# Jalankan di perangkat/emulator default
flutter run

# Atau langsung jalankan cepat di browser Chrome
flutter run -d chrome
```

### 4. Build Aplikasi untuk Distribusi

#### Build Android APK (Release)
```bash
cd flutter_app
flutter build apk --release
```
Hasil file APK berada di: `flutter_app/build/app/outputs/flutter-apk/app-release.apk`

> **Catatan Android:** Izin internet (`android.permission.INTERNET`) dan `usesCleartextTraffic="true"` (untuk koneksi ke Local Mock API HTTP) sudah dikonfigurasi di `flutter_app/android/app/src/main/AndroidManifest.xml`.

#### Build Android App Bundle (Google Play)
```bash
flutter build appbundle --release
```

#### Build Flutter Web
```bash
flutter build web --release
```
Hasil static web berada di: `flutter_app/build/web/`

#### Build iOS (khusus macOS dengan Xcode)
```bash
flutter build ios --release --no-codesign
```

---

## 📝 Panduan Praktikum Lengkap (Hands-on Lab)

Untuk langkah praktikum detail dari tahap persiapan, uji `curl`, pembuatan model JSON, service HTTP, hingga eksperimen error handling, buka:

👉 **[`lab/HANDS_ON_LAB_RESTFUL_API.md`](lab/HANDS_ON_LAB_RESTFUL_API.md)**
