package com.go4travel.handler;

import com.go4travel.domain.Traveler;
import java.util.ArrayList;
import java.util.List;

/** Booking being filled in; kept in the HttpSession between BookingWindow, ConfirmBookingWindow and the confirm step. */
public class PendingBooking implements java.io.Serializable {
    private int packageID;
    private String paymentCategory = "Deposit";
    private boolean accountHolderTravelling = true;
    private List<Traveler> travelers = new ArrayList<Traveler>();
    public int getPackageID() { return packageID; }
    public void setPackageID(int v) { packageID = v; }
    public String getPaymentCategory() { return paymentCategory; }
    public void setPaymentCategory(String v) { paymentCategory = v; }
    public boolean isAccountHolderTravelling() { return accountHolderTravelling; }
    public void setAccountHolderTravelling(boolean v) { accountHolderTravelling = v; }
    public List<Traveler> getTravelers() { return travelers; }
    public void setTravelers(List<Traveler> v) { travelers = v; }
    public int getTotalPax() { return travelers.size(); }
}
