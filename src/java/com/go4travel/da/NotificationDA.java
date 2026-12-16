package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_311 NotificationDA (notifications are addressed to staff). */
public class NotificationDA {
    /** G1: saveNotification(aN) */
    public static int saveNotification(Notification n) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO Notification (type, message, status, bookingID, staffID) VALUES (?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
            Sql.str(ps, 1, n.getType()); Sql.str(ps, 2, n.getMessage()); ps.setString(3, "Unread");
            if (n.getBookingID() > 0) ps.setInt(4, n.getBookingID()); else ps.setNull(4, Types.INTEGER);
            ps.setInt(5, n.getStaffID());
            ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static List<Notification> readForStaff(int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Notification> l = new ArrayList<Notification>();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM Notification WHERE staffID = ? ORDER BY notificationID DESC")) {
            ps.setInt(1, staffID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Notification n = new Notification();
                    n.setNotificationID(rs.getInt("notificationID")); n.setType(rs.getString("type")); n.setMessage(rs.getString("message"));
                    n.setSentDate(rs.getTimestamp("sentDate")); n.setStatus(rs.getString("status")); n.setBookingID(rs.getInt("bookingID")); n.setStaffID(rs.getInt("staffID"));
                    l.add(n);
                }
            }
        } finally { DBConnection.release(con); }
        return l;
    }
    private static Notification mapN(ResultSet rs) throws SQLException {
        Notification n = new Notification();
        n.setNotificationID(rs.getInt("notificationID")); n.setType(rs.getString("type")); n.setMessage(rs.getString("message"));
        n.setSentDate(rs.getTimestamp("sentDate")); n.setStatus(rs.getString("status")); n.setBookingID(rs.getInt("bookingID")); n.setStaffID(rs.getInt("staffID"));
        return n;
    }
    /** All staff share one inbox: unread first, then newest. limit 0 = no limit. */
    public static List<Notification> readInbox(boolean unreadOnly, int limit) throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Notification> l = new ArrayList<Notification>();
        String sql = "SELECT * FROM Notification " + (unreadOnly ? "WHERE status = 'Unread' " : "") + "ORDER BY CASE WHEN status = 'Unread' THEN 0 ELSE 1 END, sentDate DESC, notificationID DESC";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next() && (limit <= 0 || l.size() < limit)) l.add(mapN(rs));
        } finally { DBConnection.release(con); }
        return l;
    }
    public static int countUnreadAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Notification WHERE status = 'Unread'"); ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getInt(1) : 0; }
        finally { DBConnection.release(con); }
    }
    private static void run(String sql, int id) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement(sql)) { if (id > 0) ps.setInt(1, id); ps.executeUpdate(); }
        finally { DBConnection.release(con); }
    }
    public static void markRead(int notificationID) throws SQLException { run("UPDATE Notification SET status = 'Read' WHERE notificationID = ?", notificationID); }
    public static void markEveryoneRead() throws SQLException { run("UPDATE Notification SET status = 'Read' WHERE status = 'Unread'", 0); }
    public static void delete(int notificationID) throws SQLException { run("DELETE FROM Notification WHERE notificationID = ?", notificationID); }
    public static void deleteRead() throws SQLException { run("DELETE FROM Notification WHERE status = 'Read'", 0); }
    public static int countUnread(int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM Notification WHERE staffID = ? AND status = 'Unread'")) {
            ps.setInt(1, staffID);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getInt(1) : 0; }
        } finally { DBConnection.release(con); }
    }
    public static void markAllRead(int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE Notification SET status = 'Read' WHERE staffID = ? AND status = 'Unread'")) { ps.setInt(1, staffID); ps.executeUpdate(); }
        finally { DBConnection.release(con); }
    }
}
