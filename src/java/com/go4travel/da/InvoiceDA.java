package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_307 InvoiceDA. */
public class InvoiceDA {
    /** G1: saveInvoice(aI) */
    public static int saveInvoice(Invoice i) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO Invoice (bookingID, totalAmount, depositAmount, bankName, bankAccName, bankAccNo, issuedDate) VALUES (?,?,?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, i.getBookingID()); ps.setDouble(2, i.getTotalAmount()); ps.setDouble(3, i.getDepositAmount());
            Sql.str(ps, 4, i.getBankName()); Sql.str(ps, 5, i.getBankAccName()); Sql.str(ps, 6, i.getBankAccNo()); Sql.date(ps, 7, i.getIssuedDate());
            ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static Invoice readByBooking(int bookingID) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM Invoice WHERE bookingID = ?")) {
            ps.setInt(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Invoice i = new Invoice();
                i.setInvoiceID(rs.getInt("invoiceID")); i.setBookingID(rs.getInt("bookingID")); i.setTotalAmount(rs.getDouble("totalAmount"));
                i.setDepositAmount(rs.getDouble("depositAmount")); i.setBankName(rs.getString("bankName")); i.setBankAccName(rs.getString("bankAccName"));
                i.setBankAccNo(rs.getString("bankAccNo")); i.setIssuedDate(rs.getDate("issuedDate"));
                return i;
            }
        } finally { DBConnection.release(con); }
    }
}
