package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_308 TripCalendarDA. */
public class TripCalendarDA {
    private static TripCalendar map(ResultSet rs) throws SQLException {
        TripCalendar t = new TripCalendar();
        t.setCalendarID(rs.getInt("calendarID")); t.setPackageID(rs.getInt("packageID")); t.setDepartureDate(rs.getDate("departureDate"));
        t.setReturnDate(rs.getDate("returnDate")); t.setTripStatus(rs.getString("tripStatus")); t.setReminderDate(rs.getTimestamp("reminderDate"));
        t.setStaffID(rs.getInt("staffID"));
        return t;
    }
    /** The trip used for a package: nearest departure from 7 days ago onwards, otherwise the latest one. */
    public static TripCalendar readNextForPackage(int packageID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try {
            try (PreparedStatement ps = con.prepareStatement("SELECT * FROM TripCalendar WHERE packageID = ? AND departureDate >= ? ORDER BY departureDate")) {
                ps.setInt(1, packageID);
                ps.setDate(2, new java.sql.Date(System.currentTimeMillis() - 7L * 86400000L));
                try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return map(rs); }
            }
            try (PreparedStatement ps = con.prepareStatement("SELECT * FROM TripCalendar WHERE packageID = ? ORDER BY departureDate DESC")) {
                ps.setInt(1, packageID);
                try (ResultSet rs = ps.executeQuery()) { return rs.next() ? map(rs) : null; }
            }
        } finally { DBConnection.release(con); }
    }
    public static List<TripCalendar> readAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        List<TripCalendar> l = new ArrayList<TripCalendar>();
        try (PreparedStatement ps = con.prepareStatement("SELECT c.*, p.packageName FROM TripCalendar c JOIN TravelPackage p ON p.packageID = c.packageID ORDER BY c.departureDate");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) { TripCalendar t = map(rs); t.setPackageName(rs.getString("packageName")); l.add(t); }
        } finally { DBConnection.release(con); }
        return l;
    }
    public static int save(TripCalendar t) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO TripCalendar (packageID, departureDate, returnDate, tripStatus, reminderDate, staffID) VALUES (?,?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, t.getPackageID()); Sql.date(ps, 2, t.getDepartureDate()); Sql.date(ps, 3, t.getReturnDate()); Sql.str(ps, 4, t.getTripStatus());
            Sql.ts(ps, 5, t.getReminderDate()); ps.setInt(6, t.getStaffID());
            ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static void updateDates(int calendarID, java.sql.Date dep, java.sql.Date ret) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TripCalendar SET departureDate = ?, returnDate = ?, reminderDate = ? WHERE calendarID = ?")) {
            ps.setDate(1, dep); ps.setDate(2, ret); ps.setTimestamp(3, new Timestamp(dep.getTime() - 7L * 86400000L)); ps.setInt(4, calendarID); ps.executeUpdate();
        } finally { DBConnection.release(con); }
    }
    public static void updateStatus(int calendarID, String status) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE TripCalendar SET tripStatus = ? WHERE calendarID = ?")) {
            ps.setString(1, status); ps.setInt(2, calendarID); ps.executeUpdate();
        } finally { DBConnection.release(con); }
    }
    public static void delete(int calendarID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("DELETE FROM TripCalendar WHERE calendarID = ?")) { ps.setInt(1, calendarID); ps.executeUpdate(); }
        finally { DBConnection.release(con); }
    }
}
