-- Tambah lajur gambar package dalam jadual TravelPackage (jalankan SEKALI sahaja pada database yang dah ada).
-- MySQL (HeidiSQL): pilih database go4travel_2 dulu. Derby: sambung ke database travel. Sintaks sama.
ALTER TABLE TravelPackage ADD COLUMN imageFile VARCHAR(255);
