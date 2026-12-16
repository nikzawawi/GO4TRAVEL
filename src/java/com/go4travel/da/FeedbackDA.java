package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_310 FeedbackDA (one feedback per booking). */
public class FeedbackDA {
    public static boolean exists(int bookingID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT feedbackID FROM Feedback WHERE bookingID = ?")) {
            ps.setInt(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        } finally { DBConnection.release(con); }
    }
    public static int save(Feedback f) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO Feedback (bookingID, rating, commentText) VALUES (?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, f.getBookingID()); ps.setInt(2, f.getRating()); Sql.str(ps, 3, f.getCommentText());
            ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static List<Feedback> readAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Feedback> l = new ArrayList<Feedback>();
        try (PreparedStatement ps = con.prepareStatement("SELECT f.*, p.destination AS dest, c.name AS cname FROM Feedback f JOIN Booking b ON b.bookingID = f.bookingID JOIN TravelPackage p ON p.packageID = b.packageID JOIN Customer c ON c.customerID = b.customerID ORDER BY f.feedbackID DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Feedback f = new Feedback();
                f.setFeedbackID(rs.getInt("feedbackID")); f.setBookingID(rs.getInt("bookingID")); f.setRating(rs.getInt("rating"));
                f.setCommentText(rs.getString("commentText")); f.setSubmitDate(rs.getTimestamp("submitDate"));
                f.setDestination(rs.getString("dest")); f.setCustomerName(rs.getString("cname"));
                l.add(f);
            }
        } finally { DBConnection.release(con); }
        return l;
    }
}
