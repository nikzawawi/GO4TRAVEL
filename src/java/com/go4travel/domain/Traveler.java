package com.go4travel.domain;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.*;

/** SDD_PKG_220 Traveler (no bookingID: linked through BookingTraveler). */
public class Traveler implements java.io.Serializable {

    private int travelerID;
    private String fullName;
    private String fatherName;
    private String motherName;
    private String grandfatherName;
    private String familyName;
    private String icNo;
    private String passportNo;
    private Date passportIssueDate;
    private Date passportExpiryDate;
    private String nationality;
    private Date dateOfBirth;
    private String gender;
    private String religion;
    private String maritalStatus;
    private String placeOfBirth;
    private String occupation;
    private String address;
    private String email;
    private String phoneNo;
    private String kinName;
    private String kinRelationship;
    private String kinICNo;
    private String kinPhoneNo;
    private String kinAddress;
    // documents: file names (stored in the Traveler table) - the picture data only exists while the booking is being made
    private String icImageFile;
    private String passportImageFile;
    private String photoImageFile;
    private Map<String, String> documents = new HashMap<String, String>();   // icImage / passportImage / photoImage -> data URL

    public int getTravelerID() { return travelerID; }
    public void setTravelerID(int travelerID) { this.travelerID = travelerID; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getFatherName() { return fatherName; }
    public void setFatherName(String fatherName) { this.fatherName = fatherName; }
    public String getMotherName() { return motherName; }
    public void setMotherName(String motherName) { this.motherName = motherName; }
    public String getGrandfatherName() { return grandfatherName; }
    public void setGrandfatherName(String grandfatherName) { this.grandfatherName = grandfatherName; }
    public String getFamilyName() { return familyName; }
    public void setFamilyName(String familyName) { this.familyName = familyName; }
    public String getIcNo() { return icNo; }
    public void setIcNo(String icNo) { this.icNo = icNo; }
    public String getPassportNo() { return passportNo; }
    public void setPassportNo(String passportNo) { this.passportNo = passportNo; }
    public Date getPassportIssueDate() { return passportIssueDate; }
    public void setPassportIssueDate(Date passportIssueDate) { this.passportIssueDate = passportIssueDate; }
    public Date getPassportExpiryDate() { return passportExpiryDate; }
    public void setPassportExpiryDate(Date passportExpiryDate) { this.passportExpiryDate = passportExpiryDate; }
    public String getNationality() { return nationality; }
    public void setNationality(String nationality) { this.nationality = nationality; }
    public Date getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(Date dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }
    public String getReligion() { return religion; }
    public void setReligion(String religion) { this.religion = religion; }
    public String getMaritalStatus() { return maritalStatus; }
    public void setMaritalStatus(String maritalStatus) { this.maritalStatus = maritalStatus; }
    public String getPlaceOfBirth() { return placeOfBirth; }
    public void setPlaceOfBirth(String placeOfBirth) { this.placeOfBirth = placeOfBirth; }
    public String getOccupation() { return occupation; }
    public void setOccupation(String occupation) { this.occupation = occupation; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPhoneNo() { return phoneNo; }
    public void setPhoneNo(String phoneNo) { this.phoneNo = phoneNo; }
    public String getKinName() { return kinName; }
    public void setKinName(String kinName) { this.kinName = kinName; }
    public String getKinRelationship() { return kinRelationship; }
    public void setKinRelationship(String kinRelationship) { this.kinRelationship = kinRelationship; }
    public String getKinICNo() { return kinICNo; }
    public void setKinICNo(String kinICNo) { this.kinICNo = kinICNo; }
    public String getKinPhoneNo() { return kinPhoneNo; }
    public void setKinPhoneNo(String kinPhoneNo) { this.kinPhoneNo = kinPhoneNo; }
    public String getKinAddress() { return kinAddress; }
    public void setKinAddress(String kinAddress) { this.kinAddress = kinAddress; }

    public String getIcImageFile() { return icImageFile; }
    public void setIcImageFile(String v) { this.icImageFile = v; }
    public String getPassportImageFile() { return passportImageFile; }
    public void setPassportImageFile(String v) { this.passportImageFile = v; }
    public String getPhotoImageFile() { return photoImageFile; }
    public void setPhotoImageFile(String v) { this.photoImageFile = v; }
    public Map<String, String> getDocuments() { return documents; }

    public static final String[] FIELDS = {"fullName","fatherName","motherName","grandfatherName","familyName","icNo","passportNo","passportIssueDate","passportExpiryDate","nationality","dateOfBirth","gender","religion","maritalStatus","placeOfBirth","occupation","address","email","phoneNo","kinName","kinRelationship","kinICNo","kinPhoneNo","kinAddress"};
    private transient List<String> errors = new ArrayList<String>();
    public List<String> getErrors() { return errors; }

    /** G1: createTraveler(travelerInfo, documents) - documents = IC / passport / photo pictures (keys icImage, passportImage, photoImage). */
    public static Traveler createTraveler(Map<String, String> travelerInfo, Map<String, String> documents) {
        Traveler t = new Traveler();
        t.fullName = v(travelerInfo, "fullName"); t.fatherName = v(travelerInfo, "fatherName"); t.motherName = v(travelerInfo, "motherName");
        t.grandfatherName = v(travelerInfo, "grandfatherName"); t.familyName = v(travelerInfo, "familyName"); t.icNo = v(travelerInfo, "icNo");
        t.passportNo = v(travelerInfo, "passportNo"); t.passportIssueDate = d(travelerInfo, "passportIssueDate"); t.passportExpiryDate = d(travelerInfo, "passportExpiryDate");
        t.nationality = v(travelerInfo, "nationality"); t.dateOfBirth = d(travelerInfo, "dateOfBirth"); t.gender = v(travelerInfo, "gender");
        t.religion = v(travelerInfo, "religion"); t.maritalStatus = v(travelerInfo, "maritalStatus"); t.placeOfBirth = v(travelerInfo, "placeOfBirth");
        t.occupation = v(travelerInfo, "occupation"); t.address = v(travelerInfo, "address"); t.email = v(travelerInfo, "email"); t.phoneNo = v(travelerInfo, "phoneNo");
        t.kinName = v(travelerInfo, "kinName"); t.kinRelationship = v(travelerInfo, "kinRelationship"); t.kinICNo = v(travelerInfo, "kinICNo");
        t.kinPhoneNo = v(travelerInfo, "kinPhoneNo"); t.kinAddress = v(travelerInfo, "kinAddress");
        if (documents != null) t.documents.putAll(documents);
        return t;
    }

    /** G1: validateTraveler() - every field is required. */
    public boolean validateTraveler() {
        errors = new ArrayList<String>();
        String[] txt = {fullName, fatherName, motherName, grandfatherName, familyName, icNo, passportNo, nationality, gender, religion, maritalStatus,
            placeOfBirth, occupation, address, email, phoneNo, kinName, kinRelationship, kinICNo, kinPhoneNo, kinAddress};
        String[] lbl = {"Full name","Father's name","Mother's name","Grandfather","Family name","IC no.","Passport no.","Nationality","Gender","Religion","Marital status",
            "Place of birth","Occupation","Address","Email","Phone","Next of kin name","Next of kin relationship","Next of kin IC","Next of kin phone","Next of kin address"};
        for (int i = 0; i < txt.length; i++) if (txt[i] == null || txt[i].trim().isEmpty()) errors.add(lbl[i] + " is required.");
        // formats (IC, passport, phone) - the values are tidied first (hyphens are removed: 900101-14-5678 -> 900101145678)
        icNo = com.go4travel.util.Formats.normIc(icNo); kinICNo = com.go4travel.util.Formats.normIc(kinICNo);
        passportNo = com.go4travel.util.Formats.normPassport(passportNo);
        phoneNo = com.go4travel.util.Formats.normPhone(phoneNo); kinPhoneNo = com.go4travel.util.Formats.normPhone(kinPhoneNo);
        if (!isBlank(icNo) && !com.go4travel.util.Formats.validIc(icNo)) errors.add("IC no.: " + com.go4travel.util.Formats.IC_HINT);
        if (!isBlank(kinICNo) && !com.go4travel.util.Formats.validIc(kinICNo)) errors.add("Next of kin IC: " + com.go4travel.util.Formats.IC_HINT);
        if (!isBlank(passportNo) && !com.go4travel.util.Formats.validPassport(passportNo)) errors.add("Passport no.: " + com.go4travel.util.Formats.PASSPORT_HINT);
        if (!isBlank(phoneNo) && !com.go4travel.util.Formats.validPhone(phoneNo)) errors.add("Phone: " + com.go4travel.util.Formats.PHONE_HINT);
        if (!isBlank(kinPhoneNo) && !com.go4travel.util.Formats.validPhone(kinPhoneNo)) errors.add("Next of kin phone: " + com.go4travel.util.Formats.PHONE_HINT);
        if (!isBlank(email) && !email.trim().matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) errors.add("Email format is not valid.");
        if (passportIssueDate == null) errors.add("Passport issue date is required.");
        if (passportExpiryDate == null) errors.add("Passport expiry date is required.");
        if (dateOfBirth == null) errors.add("Date of birth is required.");
        if (passportIssueDate != null && passportExpiryDate != null && !passportExpiryDate.after(passportIssueDate)) errors.add("Passport expiry date must be after the issue date.");
        if (dateOfBirth != null && dateOfBirth.after(new java.util.Date())) errors.add("Date of birth cannot be in the future.");
        if (passportIssueDate != null && passportIssueDate.after(new java.util.Date())) errors.add("Passport issue date cannot be in the future.");
        if (passportExpiryDate != null && !passportExpiryDate.toLocalDate().isAfter(java.time.LocalDate.now())) errors.add("Passport has expired. Expiry date must be in the future.");
        return errors.isEmpty();
    }

    private static boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }

    /** G1: saveTraveler(bookingID) - saves (or updates the customer's earlier record of the same passport) and links it to the booking. */
    public int saveTraveler(int bookingID, int customerID) throws java.sql.SQLException {
        saveDocuments(customerID);
        this.travelerID = com.go4travel.da.TravelerDA.saveTraveler(this, customerID);
        com.go4travel.da.TravelerDA.linkToBooking(bookingID, travelerID);
        return travelerID;
    }

    /** Writes the uploaded pictures (JPG/PNG data URLs from the booking form) to the upload folder and remembers the file names. */
    public void saveDocuments(int customerID) throws java.sql.SQLException {
        String[][] kinds = {{"icImage", "ic"}, {"passportImage", "pp"}, {"photoImage", "ph"}};
        for (String[] k : kinds) {
            String data = documents.get(k[0]);
            if (data == null) continue;
            String ext = data.startsWith("data:image/jpeg;base64,") ? "jpg" : (data.startsWith("data:image/png;base64,") ? "png" : null);
            if (ext == null) continue;                                   // empty, or not a picture
            byte[] bytes;
            try { bytes = java.util.Base64.getDecoder().decode(data.substring(data.indexOf(',') + 1)); }
            catch (IllegalArgumentException e) { continue; }
            if (bytes.length == 0 || bytes.length > 3 * 1024 * 1024) continue;
            String name = "doc_" + k[1] + "_" + customerID + "_" + System.nanoTime() + "." + ext;
            try {
                java.io.File dir = new java.io.File(com.go4travel.util.FileStore.docsDir());
                if (!dir.isDirectory() && !dir.mkdirs()) throw new java.io.IOException("Cannot create " + dir);
                java.nio.file.Files.write(new java.io.File(dir, name).toPath(), bytes);
            } catch (java.io.IOException e) { throw new java.sql.SQLException("Could not save the document picture: " + e.getMessage(), e); }
            if (k[1].equals("ic")) icImageFile = name; else if (k[1].equals("pp")) passportImageFile = name; else photoImageFile = name;
        }
    }

    public String getFieldValue(String f) {
        switch (f) {
            case "fullName": return fullName; case "fatherName": return fatherName; case "motherName": return motherName;
            case "grandfatherName": return grandfatherName; case "familyName": return familyName; case "icNo": return icNo; case "passportNo": return passportNo;
            case "passportIssueDate": return passportIssueDate == null ? "" : passportIssueDate.toString();
            case "passportExpiryDate": return passportExpiryDate == null ? "" : passportExpiryDate.toString();
            case "nationality": return nationality; case "dateOfBirth": return dateOfBirth == null ? "" : dateOfBirth.toString();
            case "gender": return gender; case "religion": return religion; case "maritalStatus": return maritalStatus; case "placeOfBirth": return placeOfBirth;
            case "occupation": return occupation; case "address": return address; case "email": return email; case "phoneNo": return phoneNo;
            case "kinName": return kinName; case "kinRelationship": return kinRelationship; case "kinIcNo": return kinICNo; case "kinICNo": return kinICNo;
            case "kinPhoneNo": return kinPhoneNo; case "kinAddress": return kinAddress;
            default: return "";
        }
    }
    private static String v(Map<String, String> m, String k) { String s = m == null ? null : m.get(k); return s == null ? "" : s.trim(); }
    private static Date d(Map<String, String> m, String k) {
        String s = v(m, k);
        if (s.isEmpty()) return null;
        try { return Date.valueOf(s); } catch (IllegalArgumentException e) { return null; }
    }

}
