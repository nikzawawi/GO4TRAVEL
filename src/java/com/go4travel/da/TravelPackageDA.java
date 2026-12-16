package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_303 TravelPackageDA. */
public class TravelPackageDA {
    private static TravelPackage map(ResultSet rs) throws SQLException {
        TravelPackage p = new TravelPackage();
        p.setPackageID(rs.getInt("packageID")); p.setPackageName(rs.getString("packageName")); p.setItinerary(rs.getString("itinerary"));
        p.setAccommodation(rs.getString("accommodation")); p.setTransportation(rs.getString("transportation")); p.setDuration(rs.getString("duration"));
        p.setPrice(rs.getDouble("price")); p.setAvailableSlots(rs.getInt("availableSlots")); p.setStatus(rs.getString("status"));
        p.setDepositAmount(rs.getDouble("depositAmount")); p.setDestination(rs.getString("destination")); p.setStaffID(rs.getInt("staffID"));
        try { p.setImageFile(rs.getString("imageFile")); } catch (SQLException noColumnYet) { p.setImageFile(null); }   // column added by ALTER_TravelPackage_image.sql
        return p;
    }
    private static void fillTrip(TravelPackage p) throws SQLException {
        TripCalendar t = TripCalendarDA.readNextForPackage(p.getPackageID());
        if (t != null) { p.setDepartureDate(t.getDepartureDate()); p.setReturnDate(t.getReturnDate()); }
    }
    /** G1: readPackage(packageID) */
    public static TravelPackage readPackage(int packageID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM TravelPackage WHERE packageID = ?")) {
            ps.setInt(1, packageID);
            TravelPackage p;
            try (ResultSet rs = ps.executeQuery()) { p = rs.next() ? map(rs) : null; }
            if (p != null) fillTrip(p);
            return p;
        } finally { DBConnection.release(con); }
    }
    public static List<TravelPackage> readAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        List<TravelPackage> l = new ArrayList<TravelPackage>();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM TravelPackage ORDER BY packageID DESC"); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) l.add(map(rs));
        } finally { DBConnection.release(con); }
        for (TravelPackage p : l) fillTrip(p);
        return l;
    }
    /** Packages customers may book: open, and not departed more than 7 days ago. */
    public static List<TravelPackage> readOpenPackages() throws SQLException {
        List<TravelPackage> out = new ArrayList<TravelPackage>();
        for (TravelPackage p : readAll()) {
            boolean old = p.getDepartureDate() != null && p.getDepartureDate().getTime() < System.currentTimeMillis() - 7L * 86400000L;
            if (TravelPackage.isOpen(p.getStatus()) && !old) out.add(p);
        }
        return out;
    }
    /** G1: updatePackage(packageID) - reduce slots (never below zero). */
    public static boolean updatePackage(int packageID, int totalPax) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TravelPackage SET availableSlots = availableSlots - ? WHERE packageID = ? AND availableSlots >= ?")) {
            ps.setInt(1, totalPax); ps.setInt(2, packageID); ps.setInt(3, totalPax);
            return ps.executeUpdate() > 0;
        } finally { DBConnection.release(con); }
    }
    public static void restoreSlots(int packageID, int pax) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TravelPackage SET availableSlots = availableSlots + ? WHERE packageID = ?")) {
            ps.setInt(1, pax); ps.setInt(2, packageID); ps.executeUpdate();
        } finally { DBConnection.release(con); }
    }
    public static int savePackage(TravelPackage p) throws SQLException {
        Connection con = DBConnection.getConnection();
        boolean insert = p.getPackageID() == 0;
        String sql = insert
            ? "INSERT INTO TravelPackage (packageName, itinerary, accommodation, transportation, duration, price, availableSlots, status, depositAmount, destination, staffID) VALUES (?,?,?,?,?,?,?,?,?,?,?)"
            : "UPDATE TravelPackage SET packageName=?, itinerary=?, accommodation=?, transportation=?, duration=?, price=?, availableSlots=?, status=?, depositAmount=?, destination=? WHERE packageID=?";
        try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            Sql.str(ps, 1, p.getPackageName()); Sql.str(ps, 2, p.getItinerary()); Sql.str(ps, 3, p.getAccommodation()); Sql.str(ps, 4, p.getTransportation());
            Sql.str(ps, 5, p.getDuration()); ps.setDouble(6, p.getPrice()); ps.setInt(7, p.getAvailableSlots()); Sql.str(ps, 8, p.getStatus());
            ps.setDouble(9, p.getDepositAmount()); Sql.str(ps, 10, p.getDestination());
            ps.setInt(11, insert ? p.getStaffID() : p.getPackageID());
            ps.executeUpdate();
            return insert ? Sql.key(ps) : p.getPackageID();
        } finally { DBConnection.release(con); }
    }
    /** Saves the file name of the package photo (needs the imageFile column). */
    public static void setImage(int packageID, String fileName) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TravelPackage SET imageFile = ? WHERE packageID = ?")) { ps.setString(1, fileName); ps.setInt(2, packageID); ps.executeUpdate(); }
        finally { DBConnection.release(con); }
    }
    public static boolean deletePackage(int packageID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("DELETE FROM TravelPackage WHERE packageID = ?")) { ps.setInt(1, packageID); return ps.executeUpdate() > 0; }
        finally { DBConnection.release(con); }
    }
    public static void setStatus(int packageID, String status) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TravelPackage SET status = ? WHERE packageID = ?")) { ps.setString(1, status); ps.setInt(2, packageID); ps.executeUpdate(); }
        finally { DBConnection.release(con); }
    }
}
