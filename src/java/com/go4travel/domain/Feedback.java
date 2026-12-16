package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_216 Feedback. */
public class Feedback implements java.io.Serializable {

    private int feedbackID;
    private int bookingID;
    private int rating;
    private String commentText;
    private Timestamp submitDate;
    private String destination;
    private String customerName;

    public int getFeedbackID() { return feedbackID; }
    public void setFeedbackID(int feedbackID) { this.feedbackID = feedbackID; }
    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }
    public String getCommentText() { return commentText; }
    public void setCommentText(String commentText) { this.commentText = commentText; }
    public Timestamp getSubmitDate() { return submitDate; }
    public void setSubmitDate(Timestamp submitDate) { this.submitDate = submitDate; }
    public String getDestination() { return destination; }
    public void setDestination(String destination) { this.destination = destination; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

}
