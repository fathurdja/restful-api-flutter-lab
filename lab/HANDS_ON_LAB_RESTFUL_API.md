# Hands-on Lab: Integrasi RESTful API di Flutter Menggunakan Mock API

> **Durasi:** 45–60 Menit  
> **Level:** Pemula – Menengah  
> **Stack:** Flutter (Dart), Package `http`, Mock REST API (JSONPlaceholder & Local Node.js Mock Server)

---

## 🎯 Tujuan Pembelajaran

Setelah menyelesaikan lab ini, peserta mampu:
1. Memahami alur kerja **RESTful API** (Request, Response, HTTP Method, Status Code, dan JSON).
2. Menguji endpoint **Mock API** secara langsung sebelum menghubungkannya ke aplikasi mobile.
3. Membuat **Model Dart** dengan serialisasi JSON (`fromJson` & `toJson`) secara type-safe.
4. Mengimplementasikan operasi **CRUD lengkap** (`GET`, `POST`, `PUT`, `DELETE`) dari aplikasi Flutter menggunakan package `http`.
5. Menangani state **Loading**, **Success**, dan **Error** dengan baik di UI Flutter serta memverifikasinya lewat **Unit Test**.

---

## 🧠 Ringkasan Konsep Singkat

Bayangkan **RESTful API** seperti **pelayan restoran**:
- **Pelanggan** = Aplikasi Flutter di HP pengguna.
- **Pelayan** = RESTful API (membawa pesanan & mengantar makanan lewat protokol HTTP).
- **Dapur** = Server & Database tempat data disimpan dan diolah.

| HTTP Method | Operasi CRUD | Contoh Endpoint | Status Code Sukses |
| :--- | :--- | :--- | :--- |
| `GET` | **Read** (Ambil data) | `GET /posts` | `200 OK` |
| `POST` | **Create** (Tambah data baru) | `POST /posts` | `201 Created` |
| `PUT` | **Update** (Ubah data) | `PUT /posts/1` | `200 OK` |
| `DELETE` | **Delete** (Hapus data) | `DELETE /posts/1` | `200 OK` |

---

## 🛠️ Tahap 0: Persiapan Environment

Pastikan perangkat sudah terpasang:
- **Flutter SDK** (disarankan versi 3.24+ / terbaru)
- Editor (**VS Code** atau **Android Studio**)
- **Emulator Android / iOS Simulator / Chrome** (untuk menjalankan Flutter)
- *(Opsional)* **Node.js 18+** jika ingin menjalankan Mock Server lokal (`mock-api/server.js`)

Cek instalasi di terminal:

```bash
flutter --version
flutter doctor
```

---

## 🌐 Tahap 1: Mengenal & Menguji Mock API

Kenapa memakai **Mock API**? Agar kita bisa langsung fokus belajar integrasi HTTP di Flutter tanpa harus membuat backend & database dari nol.

Di lab ini tersedia **2 opsi Mock API** yang memiliki struktur JSON persis sama:

### Opsi A — JSONPlaceholder (Default, Tanpa Setup!)
Langsung tersedia di internet secara gratis:
- **Base URL:** `https://jsonplaceholder.typicode.com`
- **Endpoint utama:** `https://jsonplaceholder.typicode.com/posts`
- **Catatan:** Operasi `POST`, `PUT`, dan `DELETE` di JSONPlaceholder disimulasikan (mengembalikan status `201`/`200` dengan respons JSON yang valid, namun tidak mengubah database server secara permanen).

Uji cepat lewat browser atau terminal (`curl`):

```bash
# 1. GET daftar postingan (ambil 3 teratas)
curl "https://jsonplaceholder.typicode.com/posts?_limit=3"

# 2. POST membuat data baru
curl -X POST "https://jsonplaceholder.typicode.com/posts" \
  -H "Content-Type: application/json" \
  -d '{"userId": 1, "title": "Halo REST API", "body": "Request pertama saya!"}'
```

### Opsi B — Local Mock API Server (Disertakan di Repo Ini!)
Jika ingin **melihat log HTTP secara live di terminal** dan **data benar-benar tersimpan selama sesi demo** (atau saat internet terbatas), jalankan server lokal tanpa dependency tambahan (`node_modules` tidak perlu di-install):

```bash
cd mock-api
node server.js
```

Output yang muncul:
```text
======================================================
  Mock RESTful API Server siap digunakan!
  URL Lokal       : http://localhost:3000/posts
  Android Emulator: http://10.0.2.2:3000/posts
======================================================
```

> **Penting untuk Android Emulator:**  
> `localhost` di dalam Android Emulator merujuk ke emulator itu sendiri, bukan laptop Anda. Gunakan `http://10.0.2.2:3000` saat mengakses server lokal dari Android Emulator!

---

## 📱 Tahap 2: Setup Proyek Flutter & Izin Jaringan

Jika Anda ingin mengikuti dari awal (atau langsung pelajari kode yang sudah jadi di folder `flutter_app/`):

### 1. Buat Proyek Baru & Tambah Package `http`

```bash
flutter create restful_api_lab
cd restful_api_lab
flutter pub add http
```

### 2. Pastikan Izin Internet Aktif

- **Android** — pastikan baris ini ada di `android/app/src/main/AndroidManifest.xml` di dalam tag `<manifest>`:
  ```xml
  <uses-permission android:name="android.permission.INTERNET" />
  ```
- **macOS** — pastikan entitlement jaringan ada di `macos/Runner/DebugProfile.entitlements` dan `macos/Runner/Release.entitlements`:
  ```xml
  <key>com.apple.security.network.client</key>
  <true/>
  ```

---

## 📦 Tahap 3: Membuat Model Data (`lib/models/post.dart`)

Server mengirim data dalam bentuk teks **JSON**. Di Flutter/Dart, kita ubah JSON menjadi class model agar aman dari typo (*type-safe*) dan mendapat *autocompletion*.

Contoh JSON dari Mock API:
```json
{
  "userId": 1,
  "id": 1,
  "title": "Apa itu RESTful API?",
  "body": "Bayangkan RESTful API seperti pelayan restoran..."
}
```

Buat file `lib/models/post.dart`:

```dart
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Mengubah Map JSON dari server menjadi objek Dart [Post].
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
    );
  }

  /// Mengubah objek Dart [Post] menjadi Map JSON untuk dikirim ke server.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }
}
```

---

## 🔌 Tahap 4: Membuat Service RESTful API (`lib/services/api_service.dart`)

Pisahkan logika jaringan dari UI agar kode bersih, mudah dirawat, dan mudah diuji (*testable*).

Poin penting di `ApiService`:
1. Parse URL dengan `Uri.parse(...)`.
2. Selalu sertakan header `'Content-Type': 'application/json; charset=UTF-8'` untuk `POST` dan `PUT`.
3. Periksa `response.statusCode` (`200` untuk `GET`/`PUT`/`DELETE`, `201` untuk `POST`).
4. **Lempar `Exception`** jika gagal — jangan kembalikan `null` agar UI bisa menampilkan pesan error yang jelas.
5. Gunakan `compute()` dari `package:flutter/foundation.dart` saat mem-parsing daftar JSON besar agar UI tetap mulus 60fps.

Cuplikan inti method di `lib/services/api_service.dart`:

```dart
// GET /posts
Future<List<Post>> fetchPosts({int limit = 15}) async {
  final uri = Uri.parse('$baseUrl/posts?_limit=$limit');
  final response = await _client.get(uri, headers: _headers);

  if (response.statusCode == 200) {
    return compute(parsePosts, response.body);
  }
  throw ApiException('Gagal memuat data', statusCode: response.statusCode);
}

// POST /posts
Future<Post> createPost({required String title, required String body}) async {
  final uri = Uri.parse('$baseUrl/posts');
  final response = await _client.post(
    uri,
    headers: _headers,
    body: jsonEncode({'userId': 1, 'title': title, 'body': body}),
  );

  if (response.statusCode == 201 || response.statusCode == 200) {
    final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
    return Post.fromJson(jsonMap);
  }
  throw ApiException('Gagal menambah data', statusCode: response.statusCode);
}
```

> Lihat implementasi lengkap termasuk `updatePost` (`PUT`), `deletePost` (`DELETE`), dan pencatatan log HTTP di [api_service.dart](../flutter_app/lib/services/api_service.dart).

---

## 🎨 Tahap 5: Membangun UI Flutter & HTTP Inspector (`lib/screens/post_list_screen.dart`)

Aplikasi Flutter di repositori ini (`flutter_app/`) dilengkapi dengan fitur edukatif agar peserta bisa **melihat langsung** proses hit API:

1. **Daftar Post (`GET /posts`)** dengan *Pull-to-Refresh* dan indikator loading.
2. **Tombol Tambah (`POST /posts`)** melalui modal form.
3. **Tombol Edit (`PUT /posts/:id`)** dan **Hapus (`DELETE /posts/:id`)** pada setiap kartu.
4. **API Source Switcher** di bagian atas layar: pindah 1 klik antara **JSONPlaceholder (Publik)** dan **Local Mock API (`localhost:3000` / `10.0.2.2:3000`)**.
5. **HTTP Activity Log Panel**: menampilkan riwayat real-time setiap request (`Method`, `URL`, `Status Code`, dan `Durasi ms`) langsung di dalam aplikasi!

---

## 🚀 Tahap 6: Menjalankan & Menguji Aplikasi

Jalankan proyek Flutter yang sudah tersedia di folder `flutter_app/`:

```bash
cd flutter_app
flutter pub get
flutter run
```

> **Tip Cepat:** Jika tidak membuka emulator Android/iOS, Anda bisa langsung jalankan di browser Chrome dengan `flutter run -d chrome`!

### Skenario Eksperimen di Kelas:
1. **Amati Request Pertama (`GET`):** Saat aplikasi dibuka, buka panel **Log HTTP** (ikon terminal di AppBar) dan lihat status `200 OK` beserta waktu respons (ms).
2. **Coba Tambah Data (`POST`):** Tekan tombol **+ Tambah Post**, isi judul & isi, lalu simpan. Amati log `POST /posts -> 201 Created`.
3. **Coba Edit (`PUT`) & Hapus (`DELETE`):** Edit satu kartu dan hapus kartu lainnya. Amati perubahan status code di log.
4. **Bandingkan dengan Local Mock API:**
   - Jalankan `node mock-api/server.js` di terminal terpisah.
   - Di aplikasi Flutter, pilih menu sumber API → **Local Mock API**.
   - Tambah/hapus data lalu tarik layar ke bawah (*Pull-to-Refresh*) — lihat data **benar-benar bertahan** di server lokal dan log HTTP muncul langsung di terminal!
5. **Simulasi Error Handling:** Matikan koneksi internet (atau matikan Local Mock Server) lalu tekan Refresh → amati bagaimana aplikasi menampilkan tampilan error dengan tombol **Coba Lagi** (bukan layar crash atau loading tanpa henti).

---

## ✅ Tahap 7: Verifikasi Otomatis dengan Unit Test

Jalankan unit test yang sudah disediakan di `flutter_app/test/`:

```bash
cd flutter_app
flutter test
```

Test yang dijalankan:
- `post_model_test.dart`: Memastikan `Post.fromJson()` dan `Post.toJson()` bekerja akurat.
- `api_service_test.dart`: Menguji `GET`, `POST`, `PUT`, `DELETE`, dan penanganan error (`404`/`500`) menggunakan `MockClient` dari package `http` (tanpa bergantung pada koneksi internet).

---

## 🏆 Tantangan Tambahan (Challenge)

Sudah selesai lebih cepat? Coba modifikasi `flutter_app/` dengan tantangan berikut:
1. **Pencarian (Search):** Tambahkan kolom pencarian untuk memfilter daftar `Post` berdasarkan `title`.
2. **Halaman Detail + Komentar:** Saat kartu diklik, buka layar detail dan hit endpoint `GET /posts/{id}/comments`!
3. **Timeout & Retry:** Tambahkan `.timeout(const Duration(seconds: 10))` pada setiap request HTTP agar aplikasi tidak menggantung saat jaringan lambat.

---

## 🩺 Troubleshooting Umum

| Masalah | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| `SocketException: Failed host lookup` di Android | Izin internet belum ditambahkan atau emulator offline | Tambahkan `<uses-permission android:name="android.permission.INTERNET" />` di `AndroidManifest.xml` |
| Tidak bisa akses `localhost:3000` dari Android Emulator | `localhost` menunjuk ke emulator, bukan komputer host | Gunakan `http://10.0.2.2:3000` (sudah otomatis tersedia di switcher aplikasi) |
| Data baru hilang setelah *Pull-to-Refresh* di JSONPlaceholder | JSONPlaceholder adalah mock statis (tidak menyimpan perubahan) | Beralih ke **Local Mock API** (`node mock-api/server.js`) agar perubahan tersimpan di memori |
| `CORS error` di Flutter Web | Server lokal tidak mengirim header `Access-Control-Allow-Origin` | `mock-api/server.js` sudah mengaktifkan header CORS secara default |
