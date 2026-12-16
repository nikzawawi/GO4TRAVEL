package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_214 Payment (one proof row per booking, as in the schema). */
public class Payment implements java.io.Serializable {

    private int proofID;
    private int bookingID;
    private String paymentCategory;
    private double amount;
    private String fileName;
    private String fileType;
    private long fileSize;
    private Timestamp uploadDate;
    private String verifyStatus;
    private int staffID;

    public int getProofID() { return proofID; }
    public void setProofID(int proofID) { this.proofID = proofID; }
    public int getBookingID() { return bookingID; }
    public void setBookingID(int bookingID) { this.bookingID = bookingID; }
    public String getPaymentCategory() { return paymentCategory; }
    public void setPaymentCategory(String paymentCategory) { this.paymentCategory = paymentCategory; }
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }
    public String getFileType() { return fileType; }
    public void setFileType(String fileType) { this.fileType = fileType; }
    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }
    public Timestamp getUploadDate() { return uploadDate; }
    public void setUploadDate(Timestamp uploadDate) { this.uploadDate = uploadDate; }
    public String getVerifyStatus() { return verifyStatus; }
    public void setVerifyStatus(String verifyStatus) { this.verifyStatus = verifyStatus; }
    public int getStaffID() { return staffID; }
    public void setStaffID(int staffID) { this.staffID = staffID; }

    public static final long MAX_SIZE = 5L * 1024 * 1024;
    private transient com.go4travel.util.UploadedFile receiptFile;
    private transient String error;
    public com.go4travel.util.UploadedFile getReceiptFile() { return receiptFile; }
    public String getError() { return error; }

    /** G1: createPayment(bookingID, paymentCategory, amount, receiptFile) */
    public static Payment createPayment(int bookingID, String paymentCategory, double amount, com.go4travel.util.UploadedFile receiptFile) {
        Payment p = new Payment();
        p.bookingID = bookingID; p.paymentCategory = paymentCategory; p.amount = amount; p.receiptFile = receiptFile;
        if (receiptFile != null) { p.fileName = receiptFile.getOriginalName(); p.fileType = receiptFile.getContentType(); p.fileSize = receiptFile.getSize(); }
        p.verifyStatus = "Pending";
        return p;
    }
    /** G1: validateFile() */
    public boolean validateFile() {
        error = null;
        if (receiptFile == null || receiptFile.getSize() <= 0 || receiptFile.getOriginalName().trim().isEmpty()) { error = "Please choose a receipt file."; return false; }
        if (receiptFile.getSize() > MAX_SIZE) { error = "File is too large. Maximum 5MB."; return false; }
        String e = receiptFile.getExtension();
        if (!(e.equals("pdf") || e.equals("png") || e.equals("jpg") || e.equals("jpeg"))) { error = "File type not allowed. Only PDF, PNG, JPG."; return false; }
        return true;
    }

}
