-- ============ GO4TRAVEL untuk TiDB Cloud (MySQL-compatible): schema + data demo ============
-- Cara guna: TiDB Cloud > instance anda > SQL Editor, tampal SEMUA dan Run.
-- Atau guna HeidiSQL (sambung dengan SSL) / mana-mana klien MySQL.
-- Ini bina database go4travel_2 (kalau dah ada, jadual lama dipadam dahulu di bahagian paling atas).

CREATE DATABASE IF NOT EXISTS go4travel_2 DEFAULT CHARACTER SET utf8mb4;
USE go4travel_2;

DROP TABLE IF EXISTS StoredFile;
DROP TABLE IF EXISTS Notification;
DROP TABLE IF EXISTS Feedback;
DROP TABLE IF EXISTS Invoice;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS BookingTraveler;
DROP TABLE IF EXISTS Booking;
DROP TABLE IF EXISTS TripCalendar;
DROP TABLE IF EXISTS TripDetails;
DROP TABLE IF EXISTS TravelPackage;
DROP TABLE IF EXISTS Traveler;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Staff;

-- Fail upload (resit, dokumen passport, gambar package) disimpan di sini bila STORAGE=db (Render).
CREATE TABLE StoredFile (
 fileName VARCHAR(255) NOT NULL,
 kind VARCHAR(20) NOT NULL,
 data LONGBLOB NOT NULL,
 createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY (fileName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- For a clean reset, uncomment and run these DROP statements first,
-- in this exact order:
-- DROP TABLE Notification;
-- DROP TABLE Feedback;
-- DROP TABLE Invoice;
-- DROP TABLE Payment;
-- DROP TABLE BookingTraveler;
-- DROP TABLE Booking;
-- DROP TABLE TripCalendar;
-- DROP TABLE TripDetails;
-- DROP TABLE TravelPackage;
-- DROP TABLE Traveler;
-- DROP TABLE Customer;
-- DROP TABLE Staff;

CREATE TABLE Customer (
 customerID INT NOT NULL AUTO_INCREMENT,
 username VARCHAR(50) NOT NULL,
 password VARCHAR(255) NOT NULL,
 name VARCHAR(150) NOT NULL,
 email VARCHAR(150) NOT NULL,
 phoneNo VARCHAR(30),
 dateOfBirth DATE,
 nationality VARCHAR(80),
 passportNo VARCHAR(30),
 passportIssueDate DATE,
 passportExpiryDate DATE,
 bankName VARCHAR(100),
 accountName VARCHAR(150),
 accountNo VARCHAR(50),
 CONSTRAINT pk_Customer PRIMARY KEY (customerID),
 CONSTRAINT uq_Customer_username UNIQUE (username),
 CONSTRAINT uq_Customer_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Traveler (
 travelerID INT NOT NULL AUTO_INCREMENT,
 fullName VARCHAR(150) NOT NULL,
 fatherName VARCHAR(150),
 motherName VARCHAR(150),
 grandfatherName VARCHAR(150),
 familyName VARCHAR(150),
 icNo VARCHAR(30),
 passportNo VARCHAR(30),
 passportIssueDate DATE,
 passportExpiryDate DATE,
 nationality VARCHAR(80),
 dateOfBirth DATE,
 gender VARCHAR(20),
 religion VARCHAR(60),
 maritalStatus VARCHAR(40),
 placeOfBirth VARCHAR(120),
 occupation VARCHAR(100),
 address TEXT,
 email VARCHAR(150),
 phoneNo VARCHAR(30),
 kinName VARCHAR(150),
 kinRelationship VARCHAR(80),
 kinICNo VARCHAR(30),
 kinPhoneNo VARCHAR(30),
 kinAddress TEXT,
 icImageFile VARCHAR(255),
 passportImageFile VARCHAR(255),
 photoImageFile VARCHAR(255),
 CONSTRAINT pk_Traveler PRIMARY KEY (travelerID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Staff (
 staffID INT NOT NULL AUTO_INCREMENT,
 email VARCHAR(150) NOT NULL,
 password VARCHAR(255) NOT NULL,
 CONSTRAINT pk_Staff PRIMARY KEY (staffID),
 CONSTRAINT uq_Staff_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE TravelPackage (
 packageID INT NOT NULL AUTO_INCREMENT,
 packageName VARCHAR(150) NOT NULL,
 itinerary TEXT,
 accommodation TEXT,
 transportation VARCHAR(150),
 duration VARCHAR(50),
 price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 availableSlots INT NOT NULL DEFAULT 0,
 status VARCHAR(30) NOT NULL DEFAULT 'Available',
 depositAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 destination VARCHAR(150),
 imageFile VARCHAR(255),
 staffID INT NOT NULL,
 CONSTRAINT pk_TravelPackage PRIMARY KEY (packageID),
 CONSTRAINT fk_Package_Staff FOREIGN KEY (staffID)
   REFERENCES Staff(staffID) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE TripDetails (
 detailsID INT NOT NULL AUTO_INCREMENT,
 packageName VARCHAR(150),
 destination VARCHAR(150),
 notes TEXT,
 packageID INT NOT NULL,
 CONSTRAINT pk_TripDetails PRIMARY KEY (detailsID),
 CONSTRAINT fk_TripDetails_Package FOREIGN KEY (packageID)
   REFERENCES TravelPackage(packageID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE TripCalendar (
 calendarID INT NOT NULL AUTO_INCREMENT,
 packageID INT NOT NULL,
 departureDate DATE NOT NULL,
 returnDate DATE NOT NULL,
 tripStatus VARCHAR(40) NOT NULL DEFAULT 'Upcoming',
 reminderDate TIMESTAMP NULL DEFAULT NULL,
 staffID INT NOT NULL,
 CONSTRAINT pk_TripCalendar PRIMARY KEY (calendarID),
 CONSTRAINT fk_Calendar_Package FOREIGN KEY (packageID)
   REFERENCES TravelPackage(packageID) ON DELETE CASCADE,
 CONSTRAINT fk_Calendar_Staff FOREIGN KEY (staffID)
   REFERENCES Staff(staffID) ON DELETE RESTRICT,
 CONSTRAINT chk_Trip_Dates CHECK (returnDate >= departureDate)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Booking (
 bookingID INT NOT NULL AUTO_INCREMENT,
 bookingDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status VARCHAR(40) NOT NULL DEFAULT 'Pending',
 paymentCategory VARCHAR(50),
 paymentStatus VARCHAR(40) NOT NULL DEFAULT 'Unpaid',
 totalPax INT NOT NULL DEFAULT 1,
 totalAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 amountPaid DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 balanceDue DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 dueDate DATE,
 followUpStatus VARCHAR(40),
 flightPNR VARCHAR(50),
 hotelRoomNo VARCHAR(50),
 busNo VARCHAR(50),
 refundAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 refundStatus VARCHAR(40),
 customerID INT NOT NULL,
 packageID INT NOT NULL,
 CONSTRAINT pk_Booking PRIMARY KEY (bookingID),
 CONSTRAINT fk_Booking_Customer FOREIGN KEY (customerID)
   REFERENCES Customer(customerID) ON DELETE RESTRICT,
 CONSTRAINT fk_Booking_Package FOREIGN KEY (packageID)
   REFERENCES TravelPackage(packageID) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE BookingTraveler (
 bookingID INT NOT NULL,
 travelerID INT NOT NULL,
 CONSTRAINT pk_BookingTraveler PRIMARY KEY (bookingID, travelerID),
 CONSTRAINT fk_BT_Booking FOREIGN KEY (bookingID)
   REFERENCES Booking(bookingID) ON DELETE CASCADE,
 CONSTRAINT fk_BT_Traveler FOREIGN KEY (travelerID)
   REFERENCES Traveler(travelerID) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Payment (
 proofID INT NOT NULL AUTO_INCREMENT,
 bookingID INT NOT NULL,
 paymentCategory VARCHAR(50),
 amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 fileName VARCHAR(255),
 fileType VARCHAR(100),
 fileSize BIGINT,
 uploadDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 verifyStatus VARCHAR(40) NOT NULL DEFAULT 'Pending',
 staffID INT,
 CONSTRAINT pk_Payment PRIMARY KEY (proofID),
 CONSTRAINT uq_Payment_Booking UNIQUE (bookingID),
 CONSTRAINT fk_Payment_Booking FOREIGN KEY (bookingID)
   REFERENCES Booking(bookingID) ON DELETE CASCADE,
 CONSTRAINT fk_Payment_Staff FOREIGN KEY (staffID)
   REFERENCES Staff(staffID) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Invoice (
 invoiceID INT NOT NULL AUTO_INCREMENT,
 bookingID INT NOT NULL,
 totalAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 depositAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
 bankName VARCHAR(100),
 bankAccName VARCHAR(150),
 bankAccNo VARCHAR(50),
 issuedDate DATE NOT NULL,
 CONSTRAINT pk_Invoice PRIMARY KEY (invoiceID),
 CONSTRAINT uq_Invoice_Booking UNIQUE (bookingID),
 CONSTRAINT fk_Invoice_Booking FOREIGN KEY (bookingID)
   REFERENCES Booking(bookingID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Feedback (
 feedbackID INT NOT NULL AUTO_INCREMENT,
 bookingID INT NOT NULL,
 rating SMALLINT,
 commentText TEXT,
 submitDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT pk_Feedback PRIMARY KEY (feedbackID),
 CONSTRAINT uq_Feedback_Booking UNIQUE (bookingID),
 CONSTRAINT fk_Feedback_Booking FOREIGN KEY (bookingID)
   REFERENCES Booking(bookingID) ON DELETE CASCADE,
 CONSTRAINT chk_Feedback_Rating CHECK (rating IS NULL OR rating BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Notification (
 notificationID INT NOT NULL AUTO_INCREMENT,
 type VARCHAR(60),
 message TEXT NOT NULL,
 sentDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status VARCHAR(40) NOT NULL DEFAULT 'Unread',
 bookingID INT,
 staffID INT NOT NULL,
 CONSTRAINT pk_Notification PRIMARY KEY (notificationID),
 CONSTRAINT fk_Notification_Booking FOREIGN KEY (bookingID)
   REFERENCES Booking(bookingID) ON DELETE CASCADE,
 CONSTRAINT fk_Notification_Staff FOREIGN KEY (staffID)
   REFERENCES Staff(staffID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_Booking_Date ON Booking(bookingDate);
CREATE INDEX idx_Booking_Status ON Booking(status);
CREATE INDEX idx_Package_Status ON TravelPackage(status);
CREATE INDEX idx_Calendar_Departure ON TripCalendar(departureDate);
CREATE INDEX idx_Notification_Status ON Notification(status);


-- DATA DEMO
-- Demo logins
--   Customer : username  ali / siti / hafiz   password: password
--   Staff    : Staff ID  1 (staff1@go4travel.com)  password: staff123
--              Staff ID  2 (staff2@go4travel.com)  password: staff123
--              Staff ID  3 (manager@go4travel.com) password: manager123
-- Passwords are stored as SHA-256 hex (see util/PasswordUtil).

INSERT INTO Staff (email, password) VALUES ('staff1@go4travel.com', '10176e7b7b24d317acfcf8d2064cfd2f24e154f7b5a96603077d5ef813d6a6b6');
INSERT INTO Staff (email, password) VALUES ('staff2@go4travel.com', '10176e7b7b24d317acfcf8d2064cfd2f24e154f7b5a96603077d5ef813d6a6b6');
INSERT INTO Staff (email, password) VALUES ('manager@go4travel.com', '866485796cfa8d7c0cf7111640205b83076433547577511d81f8030ae99ecea5');
INSERT INTO Staff (email, password) VALUES ('nik@go4travel.com', 'a7ae4bc6b7b18daeeae2bae6513b02e8eb720514e2e38fd7503c387e17ecb531');

INSERT INTO Customer (username, password, name, email, phoneNo, dateOfBirth, nationality, passportNo, passportIssueDate, passportExpiryDate, bankName, accountName, accountNo)
 VALUES ('ali', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'Ali bin Abu', 'ali@example.com', '0123456789', DATE('1998-05-15'), 'Malaysian', 'A12345678', DATE('2022-06-10'), DATE('2032-06-10'), 'Maybank', 'Ali bin Abu', '1122334455');
INSERT INTO Customer (username, password, name, email, phoneNo, dateOfBirth, nationality, passportNo, passportIssueDate, passportExpiryDate, bankName, accountName, accountNo)
 VALUES ('siti', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'Siti Aminah binti Hassan', 'siti@example.com', '0134567890', DATE('2000-11-02'), 'Malaysian', 'B87654321', DATE('2023-01-20'), DATE('2033-01-20'), 'CIMB', 'Siti Aminah', '9988776655');
-- hafiz has NOT completed his profile yet (to demo the "complete your profile" reminder)
INSERT INTO Customer (username, password, name, email) VALUES ('hafiz', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'Hafiz bin Rahman', 'hafiz@example.com');

INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Tokyo Spring Explorer', 'Day 1: Arrive at Narita and transfer to the hotel.
Day 2: Asakusa, Senso-ji Temple and Nakamise Street.
Day 3: Mount Fuji and Lake Kawaguchi.
Day 4: Shibuya, Harajuku and Shinjuku.
Day 5: Free time for shopping.
Day 6: Departure.', '4-Star Hotel (twin sharing)', 'Return flight + tour bus', '6 Days', 3500.00, 20, 'Available', 1500.00, 'Tokyo, Japan', 1);
INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Umrah Package Makkah and Madinah', 'Makkah: Umrah rituals, Tawaf and Sai.
Madinah: Masjid Nabawi, Quba Mosque, ziarah.
Guided by a mutawwif throughout.', '5-Star hotel walking distance to the Haram', 'Return flight + private coach', '9 Days', 4500.00, 30, 'Available', 1000.00, 'Makkah and Madinah, Saudi Arabia', 1);
INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Bali Escape', 'Day 1: Arrival, Kuta beach sunset.
Day 2: Ubud rice terrace and monkey forest.
Day 3: Nusa Penida day trip.
Day 4: Departure.', '4-Star resort', 'Return flight + private van', '4 Days', 1450.00, 15, 'Available', 500.00, 'Bali, Indonesia', 2);
INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Italy Highlights', 'Day 1: Arrive in Rome, transfer to the hotel and welcome dinner.
Day 2: Colosseum, Roman Forum and Trevi Fountain with a local guide.
Day 3: Vatican Museums and St. Peter Basilica.
Day 4: High speed train to Florence, Duomo and Ponte Vecchio.
Day 5: Day trip to Pisa and the Tuscan countryside.
Day 6: Train to Venice, gondola ride and St. Mark Square.
Day 7: Murano and Burano islands, free time for shopping.
Day 8: Departure.', '4-Star city hotels', 'Return flight + high speed train', '8 Days', 5200.00, 8, 'Available', 1000.00, 'Italy', 2);
INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Mount Kinabalu Trek', 'Day 1: Arrive in Kota Kinabalu, transfer to Kundasang and briefing.
Day 2: Summit trail to Laban Rata, overnight at the mountain lodge.
Day 3: Early summit push, descent, Poring Hot Spring and departure.', 'Mountain lodge', 'Return flight + van', '3 Days', 980.00, 10, 'Available', 300.00, 'Mount Kinabalu, Sabah', 3);
INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID)
 VALUES ('Istanbul Heritage Tour', 'Day 1: Arrive in Istanbul and transfer to the hotel.
Day 2: Hagia Sophia, Blue Mosque and Grand Bazaar.
Day 3: Bosphorus cruise and Topkapi Palace.
Day 4: Fly to Cappadocia, Goreme open air museum.
Day 5: Hot air balloon ride (optional) and underground city.
Day 6: Return to Istanbul, free time.
Day 7: Departure.', '4-Star hotel', 'Return flight + coach', '7 Days', 4200.00, 9, 'Available', 1200.00, 'Istanbul, Turkey', 3);

-- Trip calendar (packageID follows the order above)
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (1, DATE('2027-03-15'), DATE('2027-03-20'), 'Upcoming', TIMESTAMP('2027-03-08 09:00:00'), 1);
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (2, DATE('2027-02-10'), DATE('2027-02-18'), 'Upcoming', TIMESTAMP('2027-02-03 09:00:00'), 1);
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (3, DATE('2027-02-01'), DATE('2027-02-04'), 'Upcoming', TIMESTAMP('2027-01-25 09:00:00'), 2);
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (4, DATE('2027-05-05'), DATE('2027-05-12'), 'Upcoming', TIMESTAMP('2027-04-28 09:00:00'), 2);
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (5, DATE('2027-01-22'), DATE('2027-01-24'), 'Upcoming', TIMESTAMP('2027-01-15 09:00:00'), 3);
INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (6, DATE('2026-10-10'), DATE('2026-10-16'), 'Completed', TIMESTAMP('2026-10-03 09:00:00'), 3);

INSERT INTO TripDetails (packageName, destination, notes, packageID)
 VALUES ('Tokyo Spring Explorer', 'Tokyo, Japan', 'Meet at KLIA Terminal 1 three hours before departure. Bring a jacket and a travel adapter (Type A).', 1);

-- Travelers
INSERT INTO Traveler (fullName, fatherName, motherName, icNo, passportNo, passportIssueDate, passportExpiryDate, nationality, dateOfBirth, gender, religion, maritalStatus, placeOfBirth, occupation, address, email, phoneNo, kinName, kinRelationship, kinICNo, kinPhoneNo, kinAddress)
 VALUES ('Ali bin Abu', 'Abu bin Salleh', 'Aminah binti Yusof', '980515-10-5533', 'A12345678', DATE('2022-06-10'), DATE('2032-06-10'), 'Malaysian', DATE('1998-05-15'), 'Male', 'Islam', 'Single', 'Shah Alam', 'Engineer', 'No 1 Jalan Mawar, Shah Alam', 'ali@example.com', '0123456789', 'Abu bin Salleh', 'Father', '700101-10-1111', '0129998888', 'No 1 Jalan Mawar, Shah Alam');
INSERT INTO Traveler (fullName, fatherName, motherName, icNo, passportNo, passportIssueDate, passportExpiryDate, nationality, dateOfBirth, gender, religion, maritalStatus, placeOfBirth, occupation, address, email, phoneNo, kinName, kinRelationship, kinICNo, kinPhoneNo, kinAddress)
 VALUES ('Siti Aminah binti Hassan', 'Hassan bin Omar', 'Zainab binti Ahmad', '001102-14-6120', 'B87654321', DATE('2023-01-20'), DATE('2033-01-20'), 'Malaysian', DATE('2000-11-02'), 'Female', 'Islam', 'Single', 'Kuala Lumpur', 'Teacher', 'No 8 Jalan Melur, Kuala Lumpur', 'siti@example.com', '0134567890', 'Hassan bin Omar', 'Father', '690202-14-2222', '0137776666', 'No 8 Jalan Melur, Kuala Lumpur');
INSERT INTO Traveler (fullName, fatherName, motherName, icNo, passportNo, passportIssueDate, passportExpiryDate, nationality, dateOfBirth, gender, religion, maritalStatus, placeOfBirth, occupation, address, email, phoneNo, kinName, kinRelationship, kinICNo, kinPhoneNo, kinAddress)
 VALUES ('Nur Aisyah binti Ali', 'Ali bin Abu', 'Fatimah binti Rahim', '020723-14-6120', 'C11223344', DATE('2023-03-01'), DATE('2033-03-01'), 'Malaysian', DATE('2002-07-23'), 'Female', 'Islam', 'Single', 'Johor Bahru', 'Student', 'No 1 Jalan Mawar, Shah Alam', 'aisyah@example.com', '0145556666', 'Ali bin Abu', 'Father', '980515-10-5533', '0123456789', 'No 1 Jalan Mawar, Shah Alam');

-- Bookings. 1: Ali, Tokyo, 2 pax, deposit, still awaiting payment
INSERT INTO Booking (bookingDate, status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, customerID, packageID)
 VALUES (TIMESTAMP('2026-12-10 10:00:00'), 'Awaiting Payment', 'Deposit', 'Pending', 2, 7000.00, 0.00, 7000.00, DATE('2027-01-09'), 1, 1);
-- 2: Siti, Bali, 1 pax, deposit paid + verified (balance still due)
INSERT INTO Booking (bookingDate, status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, followUpStatus, flightPNR, hotelRoomNo, customerID, packageID)
 VALUES (TIMESTAMP('2026-12-01 14:30:00'), 'Approved', 'Deposit', 'Partial', 1, 1450.00, 500.00, 950.00, DATE('2027-01-05'), 'Balance Pending', 'X7K9PL', 'Room 512', 2, 3);
-- 3: Siti, Istanbul (trip finished), fully paid
INSERT INTO Booking (bookingDate, status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, customerID, packageID)
 VALUES (TIMESTAMP('2026-08-20 09:15:00'), 'Approved', 'Full', 'Paid', 1, 4200.00, 4200.00, 0.00, DATE('2026-09-19'), 2, 6);
-- 4: Ali, Umrah, uploaded a receipt that waits for staff review
INSERT INTO Booking (bookingDate, status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, customerID, packageID)
 VALUES (TIMESTAMP('2026-12-12 16:45:00'), 'Pending Approval', 'Deposit', 'Pending', 1, 4500.00, 0.00, 4500.00, DATE('2027-01-11'), 1, 2);

INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (1, 1);
INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (1, 3);
INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (2, 2);
INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (3, 2);
INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (4, 1);

INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (1, 7000.00, 3000.00, 'Maybank', 'AL ALAMIYYAH TRAVEL & TOURS SDN BHD', '564548189227', DATE('2026-12-10'));
INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (2, 1450.00, 500.00, 'Maybank', 'AL ALAMIYYAH TRAVEL & TOURS SDN BHD', '564548189227', DATE('2026-12-01'));
INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (3, 4200.00, 1200.00, 'Maybank', 'AL ALAMIYYAH TRAVEL & TOURS SDN BHD', '564548189227', DATE('2026-08-20'));
INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (4, 4500.00, 1000.00, 'Maybank', 'AL ALAMIYYAH TRAVEL & TOURS SDN BHD', '564548189227', DATE('2026-12-12'));

-- Payment proofs (the receipt files are not part of the seed; "View receipt" will say not found for these demo rows)
INSERT INTO Payment (bookingID, paymentCategory, amount, fileName, fileType, fileSize, uploadDate, verifyStatus, staffID) VALUES (2, 'Deposit', 500.00, 'proof_2_demo.png', 'image/png', 1024, TIMESTAMP('2026-12-02 10:00:00'), 'Verified', 2);
INSERT INTO Payment (bookingID, paymentCategory, amount, fileName, fileType, fileSize, uploadDate, verifyStatus, staffID) VALUES (3, 'Full', 4200.00, 'proof_3_demo.png', 'image/png', 1024, TIMESTAMP('2026-08-21 11:00:00'), 'Verified', 3);
INSERT INTO Payment (bookingID, paymentCategory, amount, fileName, fileType, fileSize, uploadDate, verifyStatus) VALUES (4, 'Deposit', 1000.00, 'proof_4_demo.png', 'image/png', 1024, TIMESTAMP('2026-12-13 09:30:00'), 'Pending');

-- 5: Ali, Istanbul (trip finished), fully paid, no feedback yet -> "Give feedback" button shows in My Bookings
INSERT INTO Booking (bookingDate, status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, customerID, packageID)
 VALUES (TIMESTAMP('2026-08-25 12:00:00'), 'Approved', 'Full', 'Paid', 1, 4200.00, 4200.00, 0.00, DATE('2026-09-24'), 1, 6);
INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (5, 1);
INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (5, 4200.00, 1200.00, 'Maybank', 'AL ALAMIYYAH TRAVEL & TOURS SDN BHD', '564548189227', DATE('2026-08-25'));
INSERT INTO Payment (bookingID, paymentCategory, amount, fileName, fileType, fileSize, uploadDate, verifyStatus, staffID) VALUES (5, 'Full', 4200.00, 'proof_5_demo.png', 'image/png', 1024, TIMESTAMP('2026-08-26 10:00:00'), 'Verified', 3);

INSERT INTO Feedback (bookingID, rating, commentText, submitDate) VALUES (3, 5, 'Great guide and smooth trip. Hotel was lovely.', TIMESTAMP('2026-10-20 18:00:00'));

INSERT INTO Notification (type, message, status, bookingID, staffID, sentDate) VALUES ('new_booking', 'New booking #1 for Tokyo, Japan (2 pax) by Ali bin Abu is awaiting payment.', 'Unread', 1, 1, TIMESTAMP('2026-12-10 10:00:00'));
INSERT INTO Notification (type, message, status, bookingID, staffID, sentDate) VALUES ('proof_to_review', 'Customer uploaded a deposit payment proof for booking #4. Please review and approve/reject it.', 'Unread', 4, 1, TIMESTAMP('2026-12-13 09:30:00'));
