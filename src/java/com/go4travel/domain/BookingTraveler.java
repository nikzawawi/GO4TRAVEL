package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_222 BookingTraveler (join table). */
public class BookingTraveler implements java.io.Serializable {

    private int bookingID;
    private int travelerID;

    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public int getTravelerID() { return travelerID; }
    public void setTravelerID(int travelerID) { this.travelerID = travelerID; }

}
