# Reware.ui Mobile

Aplikasi mobile (Flutter) dari **Reware.ui**, marketplace pakaian preloved yang aksesnya terbatas pada mahasiswa Universitas Indonesia terverifikasi. Aplikasi ini memindahkan transaksi thrift antarmahasiswa dari grup percakapan ke dalam satu katalog terstruktur, dengan transaksi COD di titik temu kampus, ulasan dua arah, dan indikator dampak lingkungan.

Tema: **Sustainable Living**, sub-tema **Slow Fashion & Conscious Shopping**.

## Download APK

**[⬇️ Download APK versi terbaru](https://github.com/004-Project-PBP/rewareui-mobile/releases/latest)**: buka link, lalu tap file `.apk` di bagian **Assets**. Tidak perlu login GitHub.

Saat install, Android mungkin memblokir karena aplikasi bukan dari Play Store. Izinkan **Install unknown apps** untuk browser/file manager, lalu buka lagi file APK-nya.

## Anggota Kelompok & Pembagian Modul

| No | Modul | Nama | NPM |
|---|---|---|---|
| 1 | Landing Page, Autentikasi, Profil Mahasiswa | Zhillan Baniaksa | 2506637174 |
| 2 | Katalog Brand & Referensi Harga | Abraham Imanuel | 2506554890 |
| 3 | Lapak Thrift: Listing & Inventory Management | Maglio Razzy | 2506553616 |
| 4 | Discovery, Filter & Wishlist | Kevin Nicholas Santoso | 2506637041 |
| 5 | Transaksi COD, Ulasan & Dampak Lingkungan | Nanda Athaillah Nurano | 2506557425 |

## Daftar Modul

1. **Landing Page, Autentikasi, Profil Mahasiswa** registrasi, login/logout, dan manajemen profil mahasiswa (fakultas, angkatan, titik COD favorit, brand favorit).
2. **Katalog Brand & Referensi Harga** direktori brand beserta harga ritel acuan, follow/unfollow brand, dan usulan brand baru.
3. **Lapak Thrift** seller membuat, mengubah, menghapus listing, serta mengatur status listing (Tersedia/Dibooking/Terjual/Diarsipkan).
4. **Discovery, Filter & Wishlist** penelusuran katalog dengan filter dan sorting, wishlist dengan catatan, pencarian tersimpan, dan riwayat pencarian.
5. **Transaksi COD, Ulasan & Dampak Lingkungan** pengajuan beli hingga serah terima COD, ulasan dua arah, dan dashboard dampak lingkungan.

## Peran Pengguna

- **Buyer** menelusuri katalog, menyimpan wishlist, mengajukan pembelian, dan memberi ulasan.
- **Seller** mengelola listing, menyetujui/menolak pengajuan beli, dan menerima ulasan. Satu akun dapat menjadi Buyer dan Seller sekaligus.
- **Admin** memverifikasi akun dan brand baru serta memoderasi konten (dilakukan melalui situs web).
- **Tamu** hanya dapat melihat katalog publik secara terbatas.

## Alur Integrasi dengan Web Service

Aplikasi mobile terhubung ke proyek Django Reware.ui (Proyek Tengah Semester) melalui endpoint Django REST Framework:

1. Setiap modul menyediakan endpoint DRF (serializer dan view/viewset) di proyek Django.
2. Aplikasi Flutter memanggil endpoint tersebut secara asinkron melalui HTTP.
3. Respons JSON di-parse menjadi model Dart, lalu ditampilkan pada halaman modul terkait.
4. Autentikasi dilakukan melalui endpoint login sehingga request berikutnya membawa sesi pengguna.

- **Web service:** https://zhillan-baniaksa-rewareui.pws.cs.ui.ac.id/

## Daftar Endpoint Django REST Framework

### Modul 1: Autentikasi & Profil

| Method | Endpoint | Keterangan |
|---|---|---|
| POST | `/api/auth/register/` | Registrasi akun (`full_name`, `email` @ui.ac.id, `role`, `password`) |
| POST | `/api/auth/login/` | Login (`email`, `password`), mengembalikan data profil |
| POST | `/api/auth/logout/` | Logout |
| GET, PATCH | `/api/profile/` | Lihat dan ubah profil sendiri |
| GET, POST | `/api/profile/brands/` | Lihat dan tambah brand favorit (`brand`) |
| DELETE | `/api/profile/brands/<id>/` | Hapus brand favorit |

### Modul 3: Lapak Thrift

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/lapak/api/listings/` | Daftar listing (filter: `?brand=`, `?category=`, `?status=`) |
| POST | `/lapak/api/listings/` | Buat listing baru (seller, perlu login) |
| GET | `/lapak/api/listings/<id>/` | Detail listing |
| PUT, PATCH | `/lapak/api/listings/<id>/` | Ubah listing (hanya pemilik) |
| DELETE | `/lapak/api/listings/<id>/` | Hapus listing (hanya pemilik) |
| GET | `/lapak/api/listings/mine/` | Listing milik seller yang login |
| POST | `/lapak/api/listings/<id>/status/` | Ubah status (`available`/`booked`/`sold`/`archived`) |

## Tautan

- **Figma:** _menyusul_
- **APK:** _menyusul_
