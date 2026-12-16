package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_302 StaffDA. */
public class StaffDA {
    public static Staff readStaff(int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT staffID, email, password FROM Staff WHERE staffID = ?")) {
            ps.setInt(1, staffID);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Staff s = new Staff(); s.setStaffID(rs.getInt(1)); s.setEmail(rs.getString(2)); s.setPassword(rs.getString(3));
                return s;
            }
        } finally { DBConnection.release(con); }
    }

    public static List<Staff> readAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Staff> l = new ArrayList<Staff>();
        try (PreparedStatement ps = con.prepareStatement("SELECT staffID, email, password FROM Staff ORDER BY staffID"); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) { Staff s = new Staff(); s.setStaffID(rs.getInt(1)); s.setEmail(rs.getString(2)); s.setPassword(rs.getString(3)); l.add(s); }
        } finally { DBConnection.release(con); }
        return l;
    }
    public static boolean loginExists(String login) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM Staff WHERE LOWER(email) = ?")) {
            ps.setString(1, login.toLowerCase());
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        } finally { DBConnection.release(con); }
    }
    public static int add(String login, String passwordHash) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO Staff (email, password) VALUES (?,?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, login); ps.setString(2, passwordHash); ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static boolean resetPassword(int staffID, String passwordHash) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE Staff SET password = ? WHERE staffID = ?")) { ps.setString(1, passwordHash); ps.setInt(2, staffID); return ps.executeUpdate() > 0; }
        finally { DBConnection.release(con); }
    }
    public static boolean delete(int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("DELETE FROM Staff WHERE staffID = ?")) { ps.setInt(1, staffID); return ps.executeUpdate() > 0; }
        finally { DBConnection.release(con); }
    }
    /** Staff login name: the staffID number (e.g. 1), the e-mail, or the part of the e-mail before the @ (e.g. nik). */
    public static Staff readByLogin(String login) throws SQLException {
        String id = login == null ? "" : login.trim();
        if (id.isEmpty()) return null;
        try { return readStaff(Integer.parseInt(id)); } catch (NumberFormatException ignore) { }
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT staffID, email, password FROM Staff WHERE LOWER(email) = ? OR LOWER(email) LIKE ?")) {
            ps.setString(1, id.toLowerCase());
            ps.setString(2, id.toLowerCase() + "@%");
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Staff s = new Staff(); s.setStaffID(rs.getInt(1)); s.setEmail(rs.getString(2)); s.setPassword(rs.getString(3));
                return s;
            }
        } finally { DBConnection.release(con); }
    }
}
