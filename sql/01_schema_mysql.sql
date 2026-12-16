-- MySQL / MariaDB version of the SAME schema (use this if you prefer HeidiSQL + MySQL instead of Java DB).
-- Differences from the Derby script: AUTO_INCREMENT instead of GENERATED ALWAYS AS IDENTITY, TEXT instead of CLOB.
-- Run in HeidiSQL, then run 02_seed_derby.sql (the seed works on MySQL too).
CREATE DATABASE IF NOT EXISTS travel DEFAULT CHARACTER SET utf8mb4;
USE travel;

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
