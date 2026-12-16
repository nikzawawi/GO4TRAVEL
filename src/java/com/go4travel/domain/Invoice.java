package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_221 Invoice. */
public class Invoice implements java.io.Serializable {

    private int invoiceID;
    private int bookingID;
    private double totalAmount;
    private double depositAmount;
    private String bankName;
    private String bankAccName;
    private String bankAccNo;
    private Date issuedDate;

    public int getInvoiceID() { return invoiceID; }
    public void setInvoiceID(int invoiceID) { this.invoiceID = invoiceID; }
    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public double getDepositAmount() { return depositAmount; }
    public void setDepositAmount(double depositAmount) { this.depositAmount = depositAmount; }
    public String getBankName() { return bankName; }
    public void setBankName(String bankName) { this.bankName = bankName; }
    public String getBankAccName() { return bankAccName; }
    public void setBankAccName(String bankAccName) { this.bankAccName = bankAccName; }
    public String getBankAccNo() { return bankAccNo; }
    public void setBankAccNo(String bankAccNo) { this.bankAccNo = bankAccNo; }
    public Date getIssuedDate() { return issuedDate; }
    public void setIssuedDate(Date issuedDate) { this.issuedDate = issuedDate; }

    public String getInvoiceNo() {
        java.util.Date d = issuedDate == null ? new java.util.Date() : issuedDate;
        return "RCPT/GRP/" + new java.text.SimpleDateFormat("yyMMdd").format(d) + "/" + String.format("%03d", bookingID);
    }
    /** G1: createInvoice(aB) */
    public static Invoice createInvoice(Booking aB) {
        Invoice i = new Invoice();
        i.bookingID = aB.getBookingID();
        i.totalAmount = aB.getTotalAmount();
        i.depositAmount = aB.getDepositTotal();
        i.bankName = "Maybank"; i.bankAccName = "AL ALAMIYYAH TRAVEL & TOURS SDN BHD"; i.bankAccNo = "564548189227";
        i.issuedDate = new Date(System.currentTimeMillis());
        return i;
    }

}
