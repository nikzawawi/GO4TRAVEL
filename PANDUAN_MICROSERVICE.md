# GO4TRAVEL - Microservice (trial): Package Service

## Apa yang ada
- `package-service/` : program Java kecil yang berasingan. Kerjanya satu sahaja: beri data pakej sebagai JSON.
  - `GET /health`          -> status servis
  - `GET /packages`        -> semua pakej  (boleh tapis: `/packages?status=Available`)
  - `GET /packages/1`      -> satu pakej
- `web/microservice-demo.jsp` : halaman dalam aplikasi utama yang memanggil servis tu dan menunjukkan hasilnya.

```
Pelayar  -->  Aplikasi utama (GO4TRAVEL, Render servis 1)
Pelayar  -->  Package Service (Render servis 2)  -->  TiDB (jadual TravelPackage)
```

## A. Hantar ke GitHub
1. Letak folder `ISP551` daripada zip ke dalam folder projek (Replace).
2. GitHub Desktop: Summary `Tambah Package Service (microservice)`, Commit, Push origin.
   (Aplikasi utama akan deploy semula sendiri. Tak ada masalah.)

## B. Buat servis kedua di Render
1. Render > **New +** > **Web Service** > repo `GO4TRAVEL` > Connect.
2. Isi:
   - **Name**: `go4travel-packages`
   - **Language**: Docker
   - **Branch**: main
   - **Region**: Singapore
   - **Root Directory**: KOSONGKAN
   - **Instance Type**: Free ($0)
3. Buka **Advanced** > **Dockerfile Path** : `package-service/Dockerfile`
4. **Environment Variables** (sama nilai dengan servis pertama):
   - `DB_URL`  = `jdbc:mysql://HOST:4000/go4travel_2?sslMode=VERIFY_IDENTITY&enabledTLSProtocols=TLSv1.2,TLSv1.3&serverTimezone=Asia/Kuala_Lumpur`
   - `DB_USER` = username TiDB
   - `DB_PASSWORD` = password TiDB
5. Deploy. Bila "Live", buka `https://go4travel-packages.onrender.com/health` (alamat sebenar ada di bawah nama servis).
   Patut keluar `{"status":"UP",...}`. Kemudian cuba `/packages`.

## C. Sambungkan aplikasi utama
1. Render > servis `go4travel` (yang utama) > **Environment** > Add:
   - `PACKAGE_SERVICE_URL` = `https://go4travel-packages.onrender.com`  (tanpa `/` di hujung)
2. Save. Render deploy semula.
3. Buka `https://go4travel.onrender.com/microservice-demo.jsp`  (guna alamat aplikasi utama kau).

## Nota
- Kedua-dua servis percuma akan "tidur" selepas 15 minit. Buka dahulu `/health` servis kedua sebelum demo.
- Servis ini HANYA membaca jadual TravelPackage. Ia tidak mengubah data.
- Ini versi cuba-cuba: satu servis dipisahkan. Servis lain (Booking, Payment, Notification) boleh dipisahkan dengan cara yang sama.
