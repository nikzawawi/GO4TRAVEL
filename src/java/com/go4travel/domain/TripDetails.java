package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_219 TripDetails. */
public class TripDetails implements java.io.Serializable {

    private int detailsID;
    private String packageName;
    private String destination;
    private String notes;
    private int packageID;

    public int getDetailsID() { return detailsID; }
    public void setDetailsID(int detailsID) { this.detailsID = detailsID; }
    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }
    public String getDestination() { return destination; }
    public void setDestination(String destination) { this.destination = destination; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    public int getPackageID() { return packageID; }
    public void setPackageID(int packageID) { this.packageID = packageID; }

}
