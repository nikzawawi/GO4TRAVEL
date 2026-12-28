package com.go4travel.da;

import com.go4travel.connection.DBConnection;
import com.go4travel.domain.*;
import java.sql.*;
import java.util.*;

/** SDD_PKG_304 BookingDA. */
public class BookingDA {
    private static final String SELECT =
        "SELECT b.*, p.destination AS pDest, p.packageName AS pName, p.price AS pPrice, p.depositAmount AS pDep, p.staffID AS pStaff, c.name AS cName " +
        "FROM Booking b JOIN TravelPackage p ON p.packageID = b.packageID JOIN Customer c ON c.customerID = b.customerID ";

    private static Booking map(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setBookingID(rs.getInt("bookingID")); b.setBookingDate(rs.getTimestamp("bookingDate")); b.setStatus(rs.getString("status"));
        b.setPaymentCategory(rs.getString("paymentCategory")); b.setPaymentStatus(rs.getString("paymentStatus")); b.setTotalPax(rs.getInt("totalPax"));
        b.setTotalAmount(rs.getDouble("totalAmount")); b.setAmountPaid(rs.getDouble("amountPaid")); b.setBalanceDue(rs.getDouble("balanceDue"));
        b.setDueDate(rs.getDate("dueDate")); b.setFollowUpStatus(rs.getString("followUpStatus")); b.setFlightPNR(rs.getString("flightPNR"));
        b.setHotelRoomNo(rs.getString("hotelRoomNo")); b.setBusNo(rs.getString("busNo")); b.setRefundAmount(rs.getDouble("refundAmount"));
        b.setRefundStatus(rs.getString("refundStatus")); b.setCustomerID(rs.getInt("customerID")); b.setPackageID(rs.getInt("packageID"));
        b.setDestination(rs.getString("pDest")); b.setPackageName(rs.getString("pName")); b.setUnitPrice(rs.getDouble("pPrice"));
        b.setUnitDeposit(rs.getDouble("pDep")); b.setPackageStaffID(rs.getInt("pStaff")); b.setCustomerName(rs.getString("cName"));
        return b;
    }
    private static void fillDates(List<Booking> l) throws SQLException {
        Map<Integer, TripCalendar> cache = new HashMap<Integer, TripCalendar>();
        for (Booking b : l) {
            if (!cache.containsKey(b.getPackageID())) cache.put(b.getPackageID(), TripCalendarDA.readNextForPackage(b.getPackageID()));
            TripCalendar t = cache.get(b.getPackageID());
            if (t != null) { b.setDepartDate(t.getDepartureDate()); b.setReturnDate(t.getReturnDate()); }
        }
    }
    private static List<Booking> list(String where, Object... args) throws SQLException {
        Connection con = DBConnection.getConnection();
        List<Booking> l = new ArrayList<Booking>();
        try (PreparedStatement ps = con.prepareStatement(SELECT + where)) {
            for (int i = 0; i < args.length; i++) ps.setObject(i + 1, args[i]);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) l.add(map(rs)); }
        } finally { DBConnection.release(con); }
        fillDates(l);
        return l;
    }
    /** G1: saveBooking(aB) */
    public static int saveBooking(Booking b) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Booking (status, paymentCategory, paymentStatus, totalPax, totalAmount, amountPaid, balanceDue, dueDate, customerID, packageID) VALUES (?,?,?,?,?,?,?,?,?,?)",
                Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, b.getStatus()); ps.setString(2, b.getPaymentCategory()); ps.setString(3, b.getPaymentStatus()); ps.setInt(4, b.getTotalPax());
            ps.setDouble(5, b.getTotalAmount()); ps.setDouble(6, b.getAmountPaid()); ps.setDouble(7, b.getBalanceDue()); Sql.date(ps, 8, b.getDueDate());
            ps.setInt(9, b.getCustomerID()); ps.setInt(10, b.getPackageID());
            ps.executeUpdate();
            b.setBookingID(Sql.key(ps));
            return b.getBookingID();
        } finally { DBConnection.release(con); }
    }
    /** G1: readBooking(bookingID) */
    public static Booking readBooking(int bookingID) throws SQLException {
        List<Booking> l = list("WHERE b.bookingID = ?", bookingID);
        return l.isEmpty() ? null : l.get(0);
    }
    public static List<Booking> readByCustomer(int custID) throws SQLException { return list("WHERE b.customerID = ? ORDER BY b.bookingID DESC", custID); }
    public static List<Booking> readAll() throws SQLException { return list("ORDER BY b.bookingID DESC"); }
    public static List<Booking> readAwaitingReview() throws SQLException { return list("WHERE b.status IN ('Pending Approval','Balance Review') ORDER BY b.bookingID"); }
    public static List<Booking> readRefundDue() throws SQLException { return list("WHERE b.status = 'Cancelled' AND b.refundAmount > 0 ORDER BY b.bookingID DESC"); }

    private static boolean exec(String sql, Object... args) throws SQLException {
        Connection con = DBConnection.getConnection();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) { if (args[i] == null) ps.setNull(i + 1, Types.VARCHAR); else ps.setObject(i + 1, args[i]); }
            return ps.executeUpdate() > 0;
        } finally { DBConnection.release(con); }
    }
    /** G1: updateBooking(bookingID, status) - moves a booking into the review queue after a receipt upload. */
    public static boolean updateBooking(int bookingID, String status) throws SQLException {
        if ("Balance Review".equals(status))
            return exec("UPDATE Booking SET status = 'Balance Review' WHERE bookingID = ? AND status IN ('Approved','Confirmed')", bookingID);
        if ("Pending Approval".equals(status))
            return exec("UPDATE Booking SET paymentStatus = 'Partial', status = 'Pending Approval' WHERE bookingID = ? AND status IN ('Awaiting Payment','Rejected')", bookingID);
        return exec("UPDATE Booking SET status = ? WHERE bookingID = ?", status, bookingID);
    }
    public static boolean verifyPayment(int bookingID) throws SQLException {
        Booking b = readBooking(bookingID);
        if (b == null) return false;
        boolean settle = "Balance Review".equals(b.getStatus()) || "Full".equals(b.getPaymentCategory());
        return settle
            ? exec("UPDATE Booking SET paymentStatus='Paid', status='Approved', followUpStatus='Completed', amountPaid=totalAmount, balanceDue=0 WHERE bookingID=?", bookingID)
            : exec("UPDATE Booking SET paymentStatus='Partial', status='Approved', followUpStatus='Balance Pending', amountPaid=(totalAmount-balanceDue) WHERE bookingID=?", bookingID);
    }
    public static boolean rejectPayment(int bookingID, String reason) throws SQLException {
        return exec("UPDATE Booking SET paymentStatus='Rejected', status='Rejected', followUpStatus=? WHERE bookingID=?", Booking.REJECT_PREFIX + reason, bookingID);
    }
    public static boolean cancelBooking(int bookingID, double refund, String refundStatus) throws SQLException {
        return exec("UPDATE Booking SET status='Cancelled', refundAmount=?, refundStatus=? WHERE bookingID=?", refund, refundStatus, bookingID);
    }
    public static boolean setRefundDone(int bookingID) throws SQLException {
        return exec("UPDATE Booking SET refundStatus='Refunded' WHERE bookingID=? AND status='Cancelled'", bookingID);
    }
    /** Staff cancels a booking for an internal reason: everything paid so far is queued for a manual refund. */
    public static boolean cancelInternal(int bookingID, String reason) throws SQLException {
        return exec("UPDATE Booking SET status='Cancelled', followUpStatus=?, refundAmount=amountPaid, refundStatus='Refund Pending' WHERE bookingID=? AND status<>'Cancelled'", Booking.CANCEL_PREFIX + reason, bookingID);
    }
    public static boolean markTripSent(int bookingID) throws SQLException {
        return exec("UPDATE Booking SET followUpStatus='Trip Sent' WHERE bookingID=?", bookingID);
    }
    public static boolean updateTripInfo(int bookingID, String pnr, String room, String bus) throws SQLException {
        return exec("UPDATE Booking SET flightPNR=?, hotelRoomNo=?, busNo=? WHERE bookingID=?", pnr, room, bus, bookingID);
    }
}
