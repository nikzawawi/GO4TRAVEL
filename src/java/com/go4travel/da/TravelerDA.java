package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_305 TravelerDA - Traveler + BookingTraveler. */
public class TravelerDA {
    private static final String COLS = "fullName,fatherName,motherName,grandfatherName,familyName,icNo,passportNo,passportIssueDate,passportExpiryDate,nationality,dateOfBirth,gender,religion,maritalStatus,placeOfBirth,occupation,address,email,phoneNo,kinName,kinRelationship,kinICNo,kinPhoneNo,kinAddress";

    private static void bind(PreparedStatement ps, Traveler t) throws SQLException {
        int i = 1;
        Sql.str(ps, i++, t.getFullName()); Sql.str(ps, i++, t.getFatherName()); Sql.str(ps, i++, t.getMotherName()); Sql.str(ps, i++, t.getGrandfatherName());
        Sql.str(ps, i++, t.getFamilyName()); Sql.str(ps, i++, t.getIcNo()); Sql.str(ps, i++, t.getPassportNo()); Sql.date(ps, i++, t.getPassportIssueDate());
        Sql.date(ps, i++, t.getPassportExpiryDate()); Sql.str(ps, i++, t.getNationality()); Sql.date(ps, i++, t.getDateOfBirth()); Sql.str(ps, i++, t.getGender());
        Sql.str(ps, i++, t.getReligion()); Sql.str(ps, i++, t.getMaritalStatus()); Sql.str(ps, i++, t.getPlaceOfBirth()); Sql.str(ps, i++, t.getOccupation());
        Sql.str(ps, i++, t.getAddress()); Sql.str(ps, i++, t.getEmail()); Sql.str(ps, i++, t.getPhoneNo()); Sql.str(ps, i++, t.getKinName());
        Sql.str(ps, i++, t.getKinRelationship()); Sql.str(ps, i++, t.getKinICNo()); Sql.str(ps, i++, t.getKinPhoneNo()); Sql.str(ps, i++, t.getKinAddress());
    }
    private static Traveler map(ResultSet rs) throws SQLException {
        Traveler t = new Traveler();
        t.setTravelerID(rs.getInt("travelerID")); t.setFullName(rs.getString("fullName")); t.setFatherName(rs.getString("fatherName"));
        t.setMotherName(rs.getString("motherName")); t.setGrandfatherName(rs.getString("grandfatherName")); t.setFamilyName(rs.getString("familyName"));
        t.setIcNo(rs.getString("icNo")); t.setPassportNo(rs.getString("passportNo")); t.setPassportIssueDate(rs.getDate("passportIssueDate"));
        t.setPassportExpiryDate(rs.getDate("passportExpiryDate")); t.setNationality(rs.getString("nationality")); t.setDateOfBirth(rs.getDate("dateOfBirth"));
        t.setGender(rs.getString("gender")); t.setReligion(rs.getString("religion")); t.setMaritalStatus(rs.getString("maritalStatus"));
        t.setPlaceOfBirth(rs.getString("placeOfBirth")); t.setOccupation(rs.getString("occupation")); t.setAddress(rs.getString("address"));
        t.setEmail(rs.getString("email")); t.setPhoneNo(rs.getString("phoneNo")); t.setKinName(rs.getString("kinName"));
        t.setKinRelationship(rs.getString("kinRelationship")); t.setKinICNo(rs.getString("kinICNo")); t.setKinPhoneNo(rs.getString("kinPhoneNo"));
        t.setKinAddress(rs.getString("kinAddress"));
        t.setIcImageFile(optional(rs, "icImageFile")); t.setPassportImageFile(optional(rs, "passportImageFile")); t.setPhotoImageFile(optional(rs, "photoImageFile"));
        return t;
    }
    /** Reads a document column; null if the column does not exist yet (ALTER TABLE not run). */
    private static String optional(ResultSet rs, String col) {
        try { return rs.getString(col); } catch (SQLException e) { return null; }
    }
    /** Saves the document file names, only for the pictures that were uploaded (old pictures stay if nothing new was uploaded). */
    private static void saveDocuments(Connection con, int id, Traveler t) throws SQLException {
        String[] cols = {"icImageFile", "passportImageFile", "photoImageFile"};
        String[] vals = {t.getIcImageFile(), t.getPassportImageFile(), t.getPhotoImageFile()};
        for (int i = 0; i < cols.length; i++) {
            if (vals[i] == null) continue;
            try (PreparedStatement ps = con.prepareStatement("UPDATE Traveler SET " + cols[i] + " = ? WHERE travelerID = ?")) {
                ps.setString(1, vals[i]); ps.setInt(2, id); ps.executeUpdate();
            } catch (SQLException e) {
                throw new SQLException("The Traveler table has no document columns yet. Run sql/ALTER_Traveler_documents.sql first. (" + e.getMessage() + ")", e);
            }
        }
    }
    private static String qm(int n) { StringBuilder sb = new StringBuilder(); for (int i = 0; i < n; i++) sb.append(i == 0 ? "?" : ",?"); return sb.toString(); }

    /** Existing traveler of this customer with the same passport number (earlier booking), or 0. */
    private static int findExisting(Connection con, int custID, String passportNo) throws SQLException {
        if (passportNo == null || passportNo.trim().isEmpty()) return 0;
        try (PreparedStatement ps = con.prepareStatement("SELECT DISTINCT t.travelerID FROM Traveler t JOIN BookingTraveler bt ON bt.travelerID = t.travelerID JOIN Booking b ON b.bookingID = bt.bookingID WHERE b.customerID = ? AND t.passportNo = ?")) {
            ps.setInt(1, custID); ps.setString(2, passportNo.trim());
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getInt(1) : 0; }
        }
    }
    /** G1: saveTraveler(aT) - inserts, or updates the customer's earlier record of the same passport. Returns travelerID. */
    public static int saveTraveler(Traveler t, int custID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try {
            int existing = findExisting(con, custID, t.getPassportNo());
            if (existing > 0) {
                StringBuilder set = new StringBuilder();
                for (String c : COLS.split(",")) { if (set.length() > 0) set.append(", "); set.append(c).append("=?"); }
                try (PreparedStatement ps = con.prepareStatement("UPDATE Traveler SET " + set + " WHERE travelerID = ?")) {
                    bind(ps, t); ps.setInt(25, existing); ps.executeUpdate();
                }
                saveDocuments(con, existing, t);
                return existing;
            }
            try (PreparedStatement ps = con.prepareStatement("INSERT INTO Traveler (" + COLS + ") VALUES (" + qm(24) + ")", Statement.RETURN_GENERATED_KEYS)) {
                bind(ps, t); ps.executeUpdate();
                int id = Sql.key(ps);
                saveDocuments(con, id, t);
                return id;
            }
        } finally { DBConnection.release(con); }
    }
    public static void linkToBooking(int bookingID, int travelerID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO BookingTraveler (bookingID, travelerID) VALUES (?,?)")) {
            ps.setInt(1, bookingID); ps.setInt(2, travelerID); ps.executeUpdate();
        } finally { DBConnection.release(con); }
    }
    public static List<Traveler> readByBooking(int bookingID) throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Traveler> l = new ArrayList<Traveler>();
        try (PreparedStatement ps = con.prepareStatement("SELECT t.* FROM Traveler t JOIN BookingTraveler bt ON bt.travelerID = t.travelerID WHERE bt.bookingID = ? ORDER BY t.travelerID")) {
            ps.setInt(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) l.add(map(rs)); }
        } finally { DBConnection.release(con); }
        return l;
    }
    /** "Saved travelers": everybody this customer has travelled with before (one row per passport, newest first). */
    public static List<Traveler> readSaved(int custID) throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Traveler> l = new ArrayList<Traveler>();
        Set<String> seen = new HashSet<String>();
        try (PreparedStatement ps = con.prepareStatement("SELECT t.*, bt.bookingID AS bkID FROM Traveler t JOIN BookingTraveler bt ON bt.travelerID = t.travelerID JOIN Booking b ON b.bookingID = bt.bookingID WHERE b.customerID = ? ORDER BY bt.bookingID DESC")) {
            ps.setInt(1, custID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Traveler t = map(rs);
                    String key = t.getPassportNo() == null ? "id" + t.getTravelerID() : t.getPassportNo();
                    if (seen.add(key)) l.add(t);
                }
            }
        } finally { DBConnection.release(con); }
        return l;
    }
}
