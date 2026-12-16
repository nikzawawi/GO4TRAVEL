package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_301 CustomerDA. */
public class CustomerDA {
    private static Customer map(ResultSet rs) throws SQLException {
        Customer c = new Customer();
        c.setCustomerID(rs.getInt("customerID")); c.setUsername(rs.getString("username")); c.setPassword(rs.getString("password"));
        c.setName(rs.getString("name")); c.setEmail(rs.getString("email")); c.setPhoneNo(rs.getString("phoneNo"));
        c.setDateOfBirth(rs.getDate("dateOfBirth")); c.setNationality(rs.getString("nationality")); c.setPassportNo(rs.getString("passportNo"));
        c.setPassportIssueDate(rs.getDate("passportIssueDate")); c.setPassportExpiryDate(rs.getDate("passportExpiryDate"));
        c.setBankName(rs.getString("bankName")); c.setAccountName(rs.getString("accountName")); c.setAccountNo(rs.getString("accountNo"));
        return c;
    }
    private static Customer one(String sql, Object... args) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) ps.setObject(i + 1, args[i]);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? map(rs) : null; }
        } finally { DBConnection.release(con); }
    }
    /** G1: readCustomer(custID) */
    public static Customer readCustomer(int custID) throws SQLException { return one("SELECT * FROM Customer WHERE customerID = ?", custID); }
    public static Customer readByLogin(String login) throws SQLException { return one("SELECT * FROM Customer WHERE username = ? OR email = ?", login, login); }
    public static boolean exists(String username, String email, int exceptID) throws SQLException {
        return one("SELECT * FROM Customer WHERE (username = ? OR email = ?) AND customerID <> ?", username, email, exceptID) != null;
    }
    public static List<Customer> readAll() throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Customer> l = new ArrayList<Customer>();
        try (PreparedStatement ps = con.prepareStatement("SELECT * FROM Customer ORDER BY customerID"); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) l.add(map(rs));
        } finally { DBConnection.release(con); }
        return l;
    }
    public static int saveCustomer(Customer c) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("INSERT INTO Customer (username, password, name, email, phoneNo) VALUES (?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
            Sql.str(ps, 1, c.getUsername()); Sql.str(ps, 2, c.getPassword()); Sql.str(ps, 3, c.getName()); Sql.str(ps, 4, c.getEmail()); Sql.str(ps, 5, c.getPhoneNo());
            ps.executeUpdate();
            return Sql.key(ps);
        } finally { DBConnection.release(con); }
    }
    public static boolean updateProfile(Customer c) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement("UPDATE Customer SET name=?, email=?, phoneNo=?, dateOfBirth=?, nationality=?, passportNo=?, passportIssueDate=?, passportExpiryDate=?, bankName=?, accountName=?, accountNo=? WHERE customerID=?")) {
            Sql.str(ps, 1, c.getName()); Sql.str(ps, 2, c.getEmail()); Sql.str(ps, 3, c.getPhoneNo()); Sql.date(ps, 4, c.getDateOfBirth());
            Sql.str(ps, 5, c.getNationality()); Sql.str(ps, 6, c.getPassportNo()); Sql.date(ps, 7, c.getPassportIssueDate()); Sql.date(ps, 8, c.getPassportExpiryDate());
            Sql.str(ps, 9, c.getBankName()); Sql.str(ps, 10, c.getAccountName()); Sql.str(ps, 11, c.getAccountNo()); ps.setInt(12, c.getCustomerID());
            return ps.executeUpdate() > 0;
        } finally { DBConnection.release(con); }
    }
}
