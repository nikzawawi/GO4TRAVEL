# GO4TRAVEL - ISP551 (NetBeans 8.2, Ant, GlassFish 4.1.1, Java DB)

Projek ni ikut struktur projek kawan (Ant web project, `src/java`, `web/`, `views/customer`) dan guna **schema database kawan** (`travel_booking_schema.sql`) tanpa ubah jadual.

## 1. Buka projek
1. NetBeans 8.2 > File > Open Project > pilih folder `ISP551`.
2. Kalau NetBeans tanya server, pilih **GlassFish Server 4.1.1** (JDK 7 atau 8).
3. Kalau ada tanda merah "missing library", right-click projek > Properties > Libraries > Add Library > **Java DB Driver**. (Ini bagi `org.apache.derby.jdbc.ClientDriver` masuk dalam WAR.)

## 2. Sediakan database (Java DB)
1. Services > Databases > Java DB > **Start Server**.
2. Right-click Java DB > Create Database: nama `travel`, user `travel`, password `travel`.
3. Connect ke database tu, buka `sql/01_schema_derby.sql` (schema kawan, tak diubah) > Run SQL.
4. Buka `sql/02_seed_derby.sql` > Run SQL (data demo: 3 staff, 3 customer, 6 package, 5 booking).

Setting sambungan ada dalam `src/java/db.properties`. Nak guna MySQL/HeidiSQL pula: run `sql/01_schema_mysql.sql` kemudian `sql/02_seed_derby.sql`, tukar 4 baris dalam `db.properties` (contoh dah ada dalam komen), dan tambah jar `mysql-connector-java` dalam Libraries.

## 3. Run
Right-click projek > Run. Buka `http://localhost:8080/ISP551/` (akan redirect ke `/login`).

| Peranan | Login | Password |
|---|---|---|
| Customer | username `ali` / `siti` / `hafiz` (atau email) | `password` |
| Staff | Staff ID `1` atau `2` | `staff123` |
| Manager | Staff ID `3` | `manager123` |

`hafiz` profil belum lengkap, jadi boleh tengok reminder "complete your profile" dan block booking.

## 4. Flow (ikut flow kawan: JSP view -> Handler servlet -> DA -> database)
- `LoginHandler` `/login /logout /register` - guna borang `role` / `identifier` / `password` kawan.
- `CustomerHandler`, `ManageProfileHandler`, `TravelPackageHandler` - dashboard, profil, senarai & butiran package, itinerary.
- `BookingHandler` (UC112): `bookPackage` > `addTraveler` > `reviewBooking` > `confirmBooking` (satu transaksi: booking + traveler + invoice + tolak slot). Juga My Bookings, invoice, cancel + refund 75/50/25/0%.
- `PaymentHandler` (UC113): muat naik resit (JPG/PNG/PDF, max 5MB). Peringkat Deposit / Full / Balance ditentukan server, bukan borang.
- `PendingPaymentHandler`: staff verify / reject resit.
- `TripCalendarHandler`, `FeedbackHandler`, `NotificationHandler`, `StaffDashboardHandler`, `FileHandler` (`/files/...` serve resit, customer hanya boleh tengok resit sendiri).
- `PageRouter` (filter): kalau orang buka terus `/views/....jsp`, dia dihantar ke handler yang betul.
- Folder: `connection/` `da/` `domain/` `handler/` `util/` dalam `src/java/com/go4travel/`. Page staff ada dalam `web/views/staff/` (kawan tak buat, saya tambah dalam gaya Tailwind yang sama).

Resit yang di-upload disimpan di folder `go4travel_uploads` dalam user folder (boleh tukar `upload.dir`).

## 5. Beza dengan schema kawan (kena tahu, sebab schema tak diubah)
1. **Payment: satu baris sahaja setiap booking** (`bookingID` UNIQUE). Bila customer bayar baki atau upload semula, baris lama diganti. Sejarah bayaran lama tak disimpan.
2. **Dokumen (IC, passport, gambar passport) disimpan sebagai fail** dalam folder `go4travel_uploads/documents`, dan nama fail dalam 3 lajur BARU jadual `Traveler`: `icImageFile`, `passportImageFile`, `photoImageFile`. Kalau database kau dah wujud, jalankan `sql/ALTER_Traveler_documents.sql` sekali. Hanya JPG/PNG (PDF tak disokong). Staff tengok dokumen dalam Booking Detail.
3. **Notifikasi customer tak wujud dalam schema** (`Notification.staffID` NOT NULL, jadi untuk staff sahaja). Loceng customer dikira daripada status booking (resit ditolak, deposit lulus, refund, minta feedback). Staff dapat notifikasi sebenar dalam jadual `Notification`.
4. Tarikh trip diambil daripada `TripCalendar` (trip akan datang terdekat untuk package tu). Staff tambah tarikh dalam Trip Calendar.
5. Gambar package guna URL Unsplash ikut destinasi (tiada lajur gambar). Perlu internet untuk lihat gambar, Tailwind dan ikon (sama macam page kawan).
6. Nombor invoice dikira (`RCPT/GRP/yyMMdd/nnn`), tarikh akhir bayar = tarikh booking + 30 hari.
7. Password disimpan sebagai SHA-256 (kawan asal banding teks biasa).

## 6. Status ujian
Semua Java dan semua JSP (termasuk logik scriptlet) dikompil dengan `--release 8`, dan logik tulen (refund, status, hash) lulus ujian. **Belum dijalankan atas GlassFish, Derby atau MySQL sebenar** sebab tiada dalam persekitaran saya. Kalau ada ralat masa run, hantar mesej ralat (tab Output GlassFish) dan saya betulkan.


## Gambar package (staff)
Staff boleh muat naik sehingga 5 gambar package (JPG/PNG, max 5 MB setiap satu; gambar pertama = kulit) di Manage Packages. Fail disimpan dalam folder `go4travel_uploads/packages`, nama fail dalam lajur BARU `imageFile` jadual `TravelPackage`. Kalau database kau dah wujud, jalankan `sql/ALTER_TravelPackage_image.sql` SEKALI. Kalau tiada gambar dimuat naik, gambar automatik ikut destinasi digunakan.
