package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** Stage + amount of the next payment. */
public class PaymentDetails implements java.io.Serializable {

    private int bookingID;
    private String paymentCategory;
    private double amount;

    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public String getPaymentCategory() { return paymentCategory; }
    public void setPaymentCategory(String paymentCategory) { this.paymentCategory = paymentCategory; }
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }

}
