# Panduan deploy GO4TRAVEL: Render + TiDB Cloud (percuma)

Rantaian: **GitHub (kod) -> Render (jalankan sistem) -> TiDB Cloud (database MySQL)**

Kod yang sama masih jalan di laptop (NetBeans + MySQL + db.properties). Di Render, tetapan database dan storan fail datang daripada **environment variable**, dan fail upload (resit, dokumen passport, gambar package) disimpan dalam database.

## Bahagian A: database di TiDB Cloud

1. Daftar di https://tidbcloud.com
2. Buat instance baharu: pelan **Starter** (percuma), pilih **MySQL-compatible**, rantau **Singapore**.
3. Bila siap, tekan **Connect**. Pilih sambungan **Public**. Catat:
   - **Host** (contoh `gateway01.ap-southeast-1.prod.aws.tidbcloud.com`)
   - **Port** (biasanya `4000`)
   - **Username** (contoh `3abc123xyz.root`, ada awalan sebelum `.root`)
   - **Password**: tekan **Generate Password** dan simpan di Notepad (hanya nampak sekali)
4. Import jadual dan data demo: buka **SQL Editor** dalam TiDB Cloud, tampal **semua isi fail `sql/TIDB_import.sql`**, dan tekan **Run**. Ia bina database `go4travel_2`, semua jadual (termasuk `StoredFile`) dan akaun demo.
5. Semak: jalankan `SELECT COUNT(*) FROM go4travel_2.TravelPackage;`. Sepatutnya ada beberapa baris.

## Bahagian B: letak kod baharu dalam GitHub

1. Salin semua fail dalam zip ini ke folder projek `ISP551` kau (Replace kalau ditanya).
2. **Uji di laptop dulu**: NetBeans Clean and Build, Run, log masuk `ali` / `password`. Kod baharu sepatutnya jalan sama macam sebelum ini, kerana tanpa environment variable ia guna `db.properties` dan folder fail.
3. Dalam GitHub Desktop: tulis mesej (contoh `Render + TiDB`), tekan **Commit to main**, kemudian **Push origin**.
4. Semak di github.com: ada fail `Dockerfile` di akar repository, dan **tiada `db.properties`**.

## Bahagian C: deploy di Render

1. Daftar di https://render.com dengan akaun GitHub kau.
2. Tekan **New +** -> **Web Service** -> pilih repository kau (benarkan Render baca repository kalau diminta).
3. Isi:
   - **Language**: **Docker** (Render jumpa `Dockerfile` sendiri)
   - **Branch**: `main`
   - **Region**: Singapore
   - **Instance Type**: **Free**
4. Bahagian **Environment Variables**, tambah:

   | Key | Value |
   |---|---|
   | `DB_URL` | `jdbc:mysql://HOST:4000/go4travel_2?sslMode=VERIFY_IDENTITY&enabledTLSProtocols=TLSv1.2,TLSv1.3&serverTimezone=Asia/Kuala_Lumpur` (tukar `HOST` kepada host TiDB kau) |
   | `DB_USER` | username TiDB (yang ada `.root`) |
   | `DB_PASSWORD` | password TiDB |
   | `STORAGE` | `db` |

5. Tekan **Create Web Service**. Build pertama ambil kira-kira 5 hingga 10 minit. Lihat tab **Logs**.
6. Bila log tunjuk `Server startup in ...`, buka link `https://nama-servis.onrender.com` dan log masuk `ali` / `password`.

Pautan Render tidak ada `/ISP551/`, terus di akar.

## Perkara yang perlu tahu

- Servis percuma **tidur selepas 15 minit** tanpa pelawat, dan bangun semula ambil masa sehingga seminit atau lebih (Tomcat perlu bermula). Buka link sendiri 2 minit sebelum madam.
- Render percuma ada **512 MB RAM dan 0.1 CPU**. Halaman JSP kali pertama dibuka agak lambat (dikompil dahulu), kemudian laju.
- TiDB Starter berhenti sendiri bila tak digunakan dan bangun semula dalam beberapa saat.
- Jangan letak kata laluan dalam GitHub. Semuanya dalam environment variable Render.

## Kalau ada masalah

| Tanda | Punca biasa | Penyelesaian |
|---|---|---|
| Build gagal di Render | Ralat compile atau tag Docker | Salin log merah, hantar kepada Claude |
| `Access denied for user` | Username tak lengkap | Guna username penuh daripada TiDB (dengan awalan `xxxx.root`) |
| `Communications link failure` atau ralat SSL | URL salah atau SSL | Pastikan `DB_URL` ada `sslMode=VERIFY_IDENTITY`, host dan port betul |
| `Table 'StoredFile' doesn't exist` | SQL belum diimport | Ulang Bahagian A langkah 4 |
| `JDBC driver not found` | `DB_URL` tak diset | Semak environment variable di Render |
| Halaman putih atau 502 lama | Servis sedang bangun atau kehabisan memori | Tunggu 1 hingga 2 minit; kalau berulang, lihat Logs untuk `OutOfMemoryError` |
