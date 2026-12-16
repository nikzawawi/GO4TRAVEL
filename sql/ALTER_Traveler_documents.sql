-- Tambah 3 lajur dokumen dalam jadual Traveler (jalankan SEKALI sahaja pada database yang dah ada).
-- MySQL (HeidiSQL): pilih database go4travel_2 dulu. Derby: sambung ke database travel. Sintaks sama.
ALTER TABLE Traveler ADD COLUMN icImageFile VARCHAR(255);
ALTER TABLE Traveler ADD COLUMN passportImageFile VARCHAR(255);
ALTER TABLE Traveler ADD COLUMN photoImageFile VARCHAR(255);
