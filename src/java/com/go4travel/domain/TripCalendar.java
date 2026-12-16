package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_215 TripCalendar. */
public class TripCalendar implements java.io.Serializable {

    private int calendarID;
    private int packageID;
    private Date departureDate;
    private Date returnDate;
    private String tripStatus;
    private Timestamp reminderDate;
    private int staffID;
    private String packageName;

    public int getCalendarID() { return calendarID; }
    public void setCalendarID(int calendarID) { this.calendarID = calendarID; }
    public int getPackageID() { return packageID; }
    public void setPackageID(int packageID) { this.packageID = packageID; }
    public Date getDepartureDate() { return departureDate; }
    public void setDepartureDate(Date departureDate) { this.departureDate = departureDate; }
    public Date getReturnDate() { return returnDate; }
    public void setReturnDate(Date returnDate) { this.returnDate = returnDate; }
    public String getTripStatus() { return tripStatus; }
    public void setTripStatus(String tripStatus) { this.tripStatus = tripStatus; }
    public Timestamp getReminderDate() { return reminderDate; }
    public void setReminderDate(Timestamp reminderDate) { this.reminderDate = reminderDate; }
    public int getStaffID() { return staffID; }
    public void setStaffID(int staffID) { this.staffID = staffID; }
    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }

}
