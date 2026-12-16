package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_211 Customer. */
public class Customer implements java.io.Serializable {

    private int customerID;
    private String username;
    private String password;
    private String name;
    private String email;
    private String phoneNo;
    private Date dateOfBirth;
    private String nationality;
    private String passportNo;
    private Date passportIssueDate;
    private Date passportExpiryDate;
    private String bankName;
    private String accountName;
    private String accountNo;

    public int getCustomerID() { return customerID; }
    public void setCustomerID(int customerID) { this.customerID = customerID; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPhoneNo() { return phoneNo; }
    public void setPhoneNo(String phoneNo) { this.phoneNo = phoneNo; }
    public Date getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(Date dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    public String getNationality() { return nationality; }
    public void setNationality(String nationality) { this.nationality = nationality; }
    public String getPassportNo() { return passportNo; }
    public void setPassportNo(String passportNo) { this.passportNo = passportNo; }
    public Date getPassportIssueDate() { return passportIssueDate; }
    public void setPassportIssueDate(Date passportIssueDate) { this.passportIssueDate = passportIssueDate; }
    public Date getPassportExpiryDate() { return passportExpiryDate; }
    public void setPassportExpiryDate(Date passportExpiryDate) { this.passportExpiryDate = passportExpiryDate; }
    public String getBankName() { return bankName; }
    public void setBankName(String bankName) { this.bankName = bankName; }
    public String getAccountName() { return accountName; }
    public void setAccountName(String accountName) { this.accountName = accountName; }
    public String getAccountNo() { return accountNo; }
    public void setAccountNo(String accountNo) { this.accountNo = accountNo; }

    /** G1: getProfile(custID) */
    public static Customer getProfile(int custID) throws java.sql.SQLException { return com.go4travel.da.CustomerDA.readCustomer(custID); }

    public List<String> getMissingProfileFields() {
        List<String> m = new ArrayList<String>();
        if (blank(name)) m.add("Full name");
        if (blank(email)) m.add("Email");
        if (blank(phoneNo)) m.add("Phone number");
        if (dateOfBirth == null) m.add("Date of birth");
        if (blank(nationality)) m.add("Nationality");
        if (blank(passportNo)) m.add("Passport number");
        if (passportIssueDate == null) m.add("Passport issue date");
        if (passportExpiryDate == null) m.add("Passport expiry date");
        if (blank(bankName)) m.add("Bank name");
        if (blank(accountName)) m.add("Account holder name");
        if (blank(accountNo)) m.add("Account number");
        return m;
    }
    /** G1: checkProfileComplete() */
    public boolean checkProfileComplete() { return getMissingProfileFields().isEmpty(); }
    private static boolean blank(String s) { return s == null || s.trim().isEmpty(); }

}
