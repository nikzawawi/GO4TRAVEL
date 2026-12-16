package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_212 TravelPackage. departureDate/returnDate come from the next TripCalendar row (not columns). */
public class TravelPackage implements java.io.Serializable {

    private int packageID;
    private String packageName;
    private String itinerary;
    private String accommodation;
    private String transportation;
    private String duration;
    private double price;
    private int availableSlots;
    private String status;
    private double depositAmount;
    private String destination;
    private int staffID;
    private Date departureDate;
    private Date returnDate;
    private String imageFile;            // file name of the photo uploaded by staff (null = use the automatic picture)
    private static String ctx = "";      // web app context path (set once at start-up by AppContextListener)
    public static void setContextPath(String c) { ctx = c == null ? "" : c; }
    public static final int MAX_IMAGES = 5;   // photos per package (file names are stored comma-separated in imageFile)
    /** File names of the photos uploaded by staff (cover photo first). Empty when none. */
    public java.util.List<String> getImageFiles() {
        java.util.List<String> out = new java.util.ArrayList<String>();
        if (imageFile != null) for (String s : imageFile.split(",")) if (!s.trim().isEmpty()) out.add(s.trim());
        return out;
    }
    /** Links of the uploaded photos (empty when staff uploaded none). */
    public java.util.List<String> getImageUrls() {
        java.util.List<String> out = new java.util.ArrayList<String>();
        for (String f : getImageFiles()) out.add(ctx + "/files/" + f);
        return out;
    }
    public String getImageFile() { return imageFile; }
    public void setImageFile(String imageFile) { this.imageFile = imageFile; }

    public int getPackageID() { return packageID; }
    public void setPackageID(int packageID) { this.packageID = packageID; }
    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }
    public String getItinerary() { return itinerary; }
    public void setItinerary(String itinerary) { this.itinerary = itinerary; }
    public String getAccommodation() { return accommodation; }
    public void setAccommodation(String accommodation) { this.accommodation = accommodation; }
    public String getTransportation() { return transportation; }
    public void setTransportation(String transportation) { this.transportation = transportation; }
    public String getDuration() { return duration; }
    public void setDuration(String duration) { this.duration = duration; }
    public void setPrice(double price) { this.price = price; }
    public int getAvailableSlots() { return availableSlots; }
    public void setAvailableSlots(int availableSlots) { this.availableSlots = availableSlots; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public double getDepositAmount() { return depositAmount; }
    public void setDepositAmount(double depositAmount) { this.depositAmount = depositAmount; }
    public String getDestination() { return destination; }
    public void setDestination(String destination) { this.destination = destination; }
    public int getStaffID() { return staffID; }
    public void setStaffID(int staffID) { this.staffID = staffID; }
    public Date getDepartureDate() { return departureDate; }
    public void setDepartureDate(Date departureDate) { this.departureDate = departureDate; }
    public Date getReturnDate() { return returnDate; }
    public void setReturnDate(Date returnDate) { this.returnDate = returnDate; }

    public static boolean isOpen(String status) {
        return status != null && (status.equalsIgnoreCase("Available") || status.equalsIgnoreCase("active"));
    }
    /** G1: checkAvailability(packageID) */
    public static boolean checkAvailability(int packageID) throws java.sql.SQLException {
        TravelPackage p = com.go4travel.da.TravelPackageDA.readPackage(packageID);
        return p != null && isOpen(p.getStatus()) && p.getAvailableSlots() > 0;
    }
    /** G1: validateSlots(packageID, totalPax) */
    public static boolean validateSlots(int packageID, int totalPax) throws java.sql.SQLException {
        TravelPackage p = com.go4travel.da.TravelPackageDA.readPackage(packageID);
        return p != null && totalPax >= 1 && p.getAvailableSlots() >= totalPax;
    }
    /** G1: getPrice() */
    public double getPrice() { return price; }
    /** New bookings close this many days before departure. */
    public static final int BOOKING_CLOSE_DAYS = 30;
    /** Closer to departure than this (days), only full payment is allowed (no deposit). */
    public static final int FULL_PAYMENT_ONLY_DAYS = 60;
    public long daysToDeparture() {
        return departureDate == null ? Long.MAX_VALUE : java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(), departureDate.toLocalDate());
    }
    public boolean isBookingClosed() { return daysToDeparture() < BOOKING_CLOSE_DAYS; }
    public boolean isFullPaymentOnly() { return daysToDeparture() < FULL_PAYMENT_ONLY_DAYS; }

    /** G1: updateSlots(totalPax) - atomic, never below zero. */
    public boolean updateSlots(int totalPax) throws java.sql.SQLException {
        boolean ok = com.go4travel.da.TravelPackageDA.updatePackage(packageID, totalPax);
        if (ok) availableSlots -= totalPax;
        return ok;
    }
    public String getCategory() {
        String d = ((destination == null ? "" : destination) + " " + (packageName == null ? "" : packageName)).toLowerCase();
        if (d.matches(".*(mecca|makkah|madinah|medina|umrah|hajj).*")) return "Religious";
        if (d.matches(".*(istanbul|turkey|italy|rome|heritage).*")) return "Cultural";
        if (d.matches(".*(dubai|maldives|luxury|swiss).*")) return "Luxury";
        if (d.matches(".*(petra|jordan|adventure|egypt|japan|korea|alps).*")) return "Adventure";
        return "All";
    }
    public String getImageUrl() {
        java.util.List<String> up = getImageUrls();
        if (!up.isEmpty()) return up.get(0);          // cover photo = first uploaded photo
        String d = ((destination == null ? "" : destination) + " " + (packageName == null ? "" : packageName)).toLowerCase();
        String[][] m = {{"makkah","photo-1564769625905-50e93615e769"},{"mecca","photo-1564769625905-50e93615e769"},{"umrah","photo-1591604442256-90c5e0e3f0bd"},
            {"madinah","photo-1518544801976-3e159e50e5bb"},{"istanbul","photo-1524231757912-21f4fe3a7200"},{"turkey","photo-1541432901042-2d8bd64b4a9b"},
            {"dubai","photo-1512453979798-5ea266f8880c"},{"danang","photo-1559592413-7cec4d0cae2b"},{"vietnam","photo-1559592413-7cec4d0cae2b"},
            {"korea","photo-1538485399081-7191377e8241"},{"tokyo","photo-1493976040374-85c8e12f0c0e"},{"japan","photo-1493976040374-85c8e12f0c0e"},
            {"bali","photo-1528181304800-259b08848526"},{"italy","photo-1516483638261-f4dbaf036963"},{"swiss","photo-1500530855697-b586d89ba3ee"}};
        for (String[] k : m) if (d.contains(k[0])) return "https://images.unsplash.com/" + k[1] + "?w=1200&auto=format&fit=crop";
        return "https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=1200&auto=format&fit=crop";
    }

}
