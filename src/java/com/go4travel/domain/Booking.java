package com.go4travel.domain;

import com.go4travel.util.PaymentDetails;
import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_213 Booking. The last fields are helper values joined from the package/customer/trip calendar (not columns). */
public class Booking implements java.io.Serializable {

    private int bookingID;
    private Timestamp bookingDate;
    private String status;
    private String paymentCategory;
    private String paymentStatus;
    private int totalPax;
    private double totalAmount;
    private double amountPaid;
    private double balanceDue;
    private Date dueDate;
    private String followUpStatus;
    private String flightPNR;
    private String hotelRoomNo;
    private String busNo;
    private double refundAmount;
    private String refundStatus;
    private int customerID;
    private int packageID;
    private String destination;
    private String packageName;
    private String customerName;
    private double unitPrice;
    private double unitDeposit;
    private Date departDate;
    private Date returnDate;
    private int packageStaffID;

    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public Timestamp getBookingDate() { return bookingDate; }
    public void setBookingDate(Timestamp bookingDate) { this.bookingDate = bookingDate; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getPaymentCategory() { return paymentCategory; }
    public void setPaymentCategory(String paymentCategory) { this.paymentCategory = paymentCategory; }
    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }
    public int getTotalPax() { return totalPax; }
    public void setTotalPax(int totalPax) { this.totalPax = totalPax; }
    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public double getAmountPaid() { return amountPaid; }
    public void setAmountPaid(double amountPaid) { this.amountPaid = amountPaid; }
    public double getBalanceDue() { return balanceDue; }
    public void setBalanceDue(double balanceDue) { this.balanceDue = balanceDue; }
    public Date getDueDate() { return dueDate; }
    public void setDueDate(Date dueDate) { this.dueDate = dueDate; }
    /** Reasons staff can choose when they cancel a booking. The chosen reason is kept in followUpStatus as "Cancelled: <reason>" (column is 40 characters). */
    public static final String CANCEL_PREFIX = "Cancelled: ";
    public static final String[] STAFF_CANCEL_REASONS = {"Package cancelled by company", "Trip date changed", "Not enough participants", "Payment issue", "Operational reason"};
    public static final String REJECT_PREFIX = "Rejected: ";
    public static final String[] STAFF_REJECT_REASONS = {"Receipt is unclear", "Wrong amount paid", "Payment not received", "Receipt not for this booking", "Duplicate or invalid receipt"};
    public static boolean isStaffRejectReason(String r) { return java.util.Arrays.asList(STAFF_REJECT_REASONS).contains(r); }
    public String getStaffRejectReason() { return followUpStatus != null && followUpStatus.startsWith(REJECT_PREFIX) ? followUpStatus.substring(REJECT_PREFIX.length()) : null; }
    public static boolean isStaffCancelReason(String r) { return java.util.Arrays.asList(STAFF_CANCEL_REASONS).contains(r); }
    /** Staff cancelled the booking (followUpStatus = "Cancelled: <reason>"; older rows use "Internal Cancellation"). */
    public boolean isCancelledByStaff() { return "Cancelled".equals(status) && followUpStatus != null && (followUpStatus.startsWith(CANCEL_PREFIX) || followUpStatus.equals("Internal Cancellation")); }
    /** The reason staff chose, or null for older cancellations that have none. */
    public String getStaffCancelReason() { return followUpStatus != null && followUpStatus.startsWith(CANCEL_PREFIX) ? followUpStatus.substring(CANCEL_PREFIX.length()) : null; }
    public String getFollowUpStatus() { return followUpStatus; }
    public void setFollowUpStatus(String followUpStatus) { this.followUpStatus = followUpStatus; }
    public String getFlightPNR() { return flightPNR; }
    public void setFlightPNR(String flightPNR) { this.flightPNR = flightPNR; }
    public String getHotelRoomNo() { return hotelRoomNo; }
    public void setHotelRoomNo(String hotelRoomNo) { this.hotelRoomNo = hotelRoomNo; }
    public String getBusNo() { return busNo; }
    public void setBusNo(String busNo) { this.busNo = busNo; }
    public double getRefundAmount() { return refundAmount; }
    public void setRefundAmount(double refundAmount) { this.refundAmount = refundAmount; }
    public String getRefundStatus() { return refundStatus; }
    public void setRefundStatus(String refundStatus) { this.refundStatus = refundStatus; }
    public int getCustomerID() { return customerID; }
    public void setCustomerID(int customerID) { this.customerID = customerID; }
    public int getPackageID() { return packageID; }
    public void setPackageID(int packageID) { this.packageID = packageID; }
    public String getDestination() { return destination; }
    public void setDestination(String destination) { this.destination = destination; }
    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }
    public double getUnitDeposit() { return unitDeposit; }
    public void setUnitDeposit(double unitDeposit) { this.unitDeposit = unitDeposit; }
    public Date getDepartDate() { return departDate; }
    public void setDepartDate(Date departDate) { this.departDate = departDate; }
    public Date getReturnDate() { return returnDate; }
    public void setReturnDate(Date returnDate) { this.returnDate = returnDate; }
    public int getPackageStaffID() { return packageStaffID; }
    public void setPackageStaffID(int packageStaffID) { this.packageStaffID = packageStaffID; }

    public double getDepositTotal() { return unitDeposit * totalPax; }

    /** G1: createBooking(custID, packageID, paymentCategory, totalPax) - new booking, not yet saved. */
    public static Booking createBooking(int custID, int packageID, String paymentCategory, int totalPax) throws java.sql.SQLException {
        TravelPackage pkg = com.go4travel.da.TravelPackageDA.readPackage(packageID);
        if (pkg == null) throw new java.sql.SQLException("Package not found: " + packageID);
        Customer c = com.go4travel.da.CustomerDA.readCustomer(custID);
        Booking b = new Booking();
        b.customerID = custID; b.packageID = packageID;
        b.paymentCategory = "Full".equals(paymentCategory) ? "Full" : "Deposit";
        b.totalPax = totalPax;
        b.status = "Awaiting Payment"; b.paymentStatus = "Pending";
        b.customerName = c == null ? "" : c.getName();
        b.destination = pkg.getDestination(); b.packageName = pkg.getPackageName();
        b.unitPrice = pkg.getPrice(); b.unitDeposit = pkg.getDepositAmount();
        b.departDate = pkg.getDepartureDate(); b.returnDate = pkg.getReturnDate();
        b.packageStaffID = pkg.getStaffID();
        b.dueDate = new Date(System.currentTimeMillis() + 30L * 24 * 60 * 60 * 1000);
        b.calculateAmounts();
        return b;
    }
    /** G1: calculateAmounts() */
    public void calculateAmounts() {
        totalAmount = unitPrice * totalPax;
        balanceDue = totalAmount - getPayNow();
        amountPaid = 0;
    }
    public double getPayNow() { return "Full".equals(paymentCategory) ? unitPrice * totalPax : unitDeposit * totalPax; }

    /** G1: getPaymentDetails(bookingID) */
    public static PaymentDetails getPaymentDetails(int bookingID) throws java.sql.SQLException {
        Booking b = com.go4travel.da.BookingDA.readBooking(bookingID);
        return b == null ? null : b.currentPaymentDetails();
    }
    /** Stage and fixed amount of the next payment (decided on the server, never taken from the form). */
    public PaymentDetails currentPaymentDetails() {
        PaymentDetails d = new PaymentDetails();
        d.setBookingID(bookingID);
        if (isDepositApproved()) { d.setPaymentCategory("Balance"); d.setAmount(balanceDue); }
        else if ("Full".equals(paymentCategory)) { d.setPaymentCategory("Full"); d.setAmount(totalAmount); }
        else { d.setPaymentCategory("Deposit"); d.setAmount(totalAmount - balanceDue); }
        return d;
    }
    public boolean isDepositApproved() { return ("Approved".equals(status) || "Confirmed".equals(status)) && balanceDue > 0; }
    /** Staff has sent the flight / hotel / room details to the customer (followUpStatus = "Trip Sent"). */
    public boolean isTripSent() { return "Trip Sent".equals(followUpStatus); }
    /** Booking is paid in full (used before trip details can be sent). */
    public boolean isPaidInFull() { return ("Paid".equals(paymentStatus) || "Verified".equals(paymentStatus)) && balanceDue <= 0; }
    public boolean isInReview() { return "Pending Approval".equals(status) || "Balance Review".equals(status); }

    /** G1: checkUploadAllowed() */
    public boolean checkUploadAllowed() {
        if ("Paid".equals(paymentStatus) || "Cancelled".equals(status) || isInReview()) return false;
        if (("Approved".equals(status) || "Confirmed".equals(status)) && balanceDue <= 0) return false;
        return true;
    }
    /** G1: updateStatus(bookingID, newStatus) */
    public static boolean updateStatus(int bookingID, String newStatus) throws java.sql.SQLException {
        return com.go4travel.da.BookingDA.updateBooking(bookingID, newStatus);
    }

    /** Customers can cancel only until this many days before departure (the Cancel button disappears after that). */
    public static final int CANCEL_CUTOFF_DAYS = 30;
    public long daysToDeparture() {
        return departDate == null ? Long.MAX_VALUE : java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(), departDate.toLocalDate());
    }
    /** Refund policy: 60 days or more = 75%, 30 - 59 days = 50%. Less than 30 days = the Cancel button is hidden. */
    public int refundPercent() {
        return daysToDeparture() >= 60 ? 75 : 50;
    }
    /** Slots are taken only after staff verify the first payment (amountPaid > 0), so only then do they go back. */
    public boolean holdsSlots() { return amountPaid > 0; }
    public double refundAmountByPolicy() { return Math.round(amountPaid * refundPercent()) / 100.0; }
    public boolean canCancel() {
        if ("Cancelled".equalsIgnoreCase(status)) return false;
        return daysToDeparture() >= CANCEL_CUTOFF_DAYS;
    }
    public boolean isTripFinished() {
        Date end = returnDate != null ? returnDate : departDate;
        return end != null && end.getTime() < System.currentTimeMillis() - 86400000L;
    }

}
