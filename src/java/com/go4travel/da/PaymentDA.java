package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_306 PaymentDA. The schema allows ONE payment row per booking, so a new receipt (balance, or re-upload after rejection) replaces the previous row. */
public class PaymentDA {
    private static Payment map(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setProofID(rs.getInt("proofID")); p.setBookingID(rs.getInt("bookingID")); p.setPaymentCategory(rs.getString("paymentCategory"));
        p.setAmount(rs.getDouble("amount")); p.setFileName(rs.getString("fileName")); p.setFileType(rs.getString("fileType"));
        p.setFileSize(rs.getLong("fileSize")); p.setUploadDate(rs.getTimestamp("uploadDate")); p.setVerifyStatus(rs.getString("verifyStatus")); p.setStaffID(rs.getInt("staffID"));
        return p;
    }
    public static Payment readByBooking(int bookingID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM Payment WHERE bookingID = ?")) {
            ps.setInt(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? map(rs) : null; }
        } finally { DBConnection.release(con); }
    }
    /** G1: savePayment(aP) - insert, or replace the booking's existing proof. */
    public static int savePayment(Payment p) throws SQLException {
        Payment old = readByBooking(p.getBookingID());
        Connection con = DBConnection.getConnection();
        try {
            if (old == null) {
                try (PreparedStatement ps = con.prepareStatement("INSERT INTO Payment (bookingID, paymentCategory, amount, fileName, fileType, fileSize, verifyStatus) VALUES (?,?,?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, p.getBookingID()); Sql.str(ps, 2, p.getPaymentCategory()); ps.setDouble(3, p.getAmount()); Sql.str(ps, 4, p.getFileName());
                    Sql.str(ps, 5, p.getFileType()); ps.setLong(6, p.getFileSize()); ps.setString(7, "Pending");
                    ps.executeUpdate();
                    p.setProofID(Sql.key(ps));
                }
            } else {
                try (PreparedStatement ps = con.prepareStatement("UPDATE Payment SET paymentCategory=?, amount=?, fileName=?, fileType=?, fileSize=?, uploadDate=CURRENT_TIMESTAMP, verifyStatus='Pending', staffID=NULL WHERE bookingID=?")) {
                    Sql.str(ps, 1, p.getPaymentCategory()); ps.setDouble(2, p.getAmount()); Sql.str(ps, 3, p.getFileName()); Sql.str(ps, 4, p.getFileType());
                    ps.setLong(5, p.getFileSize()); ps.setInt(6, p.getBookingID());
                    ps.executeUpdate();
                    p.setProofID(old.getProofID());
                }
            }
            return p.getProofID();
        } finally { DBConnection.release(con); }
    }
    public static void setStatus(int bookingID, String status, int staffID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE Payment SET verifyStatus = ?, staffID = ? WHERE bookingID = ?")) {
            ps.setString(1, status); ps.setInt(2, staffID); ps.setInt(3, bookingID); ps.executeUpdate();
        } finally { DBConnection.release(con); }
    }
}
