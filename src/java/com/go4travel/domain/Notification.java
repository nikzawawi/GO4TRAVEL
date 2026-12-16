package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_217 Notification (the schema addresses notifications to staff). */
public class Notification implements java.io.Serializable {

    private int notificationID;
    private String type;
    private String message;
    private Timestamp sentDate;
    private String status;
    private int bookingID;
    private int staffID;

    public int getNotificationID() { return notificationID; }
    public void setNotificationID(int notificationID) { this.notificationID = notificationID; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public Timestamp getSentDate() { return sentDate; }
    public void setSentDate(Timestamp sentDate) { this.sentDate = sentDate; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public int getStaffID() { return staffID; }
    public void setStaffID(int staffID) { this.staffID = staffID; }

    /** G1: createNotification(bookingID) */
    public static Notification createNotification(int bookingID, int staffID) {
        return createNotification(bookingID, staffID, "booking_update", "Booking #" + bookingID + " was updated.");
    }
    public static Notification createNotification(int bookingID, int staffID, String type, String message) {
        Notification n = new Notification();
        n.bookingID = bookingID; n.staffID = staffID; n.type = type; n.message = message; n.status = "Unread";
        return n;
    }

}
