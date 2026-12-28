package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.da.PaymentDA;
import com.go4travel.da.TravelPackageDA;
import com.go4travel.domain.Booking;
import com.go4travel.domain.Payment;
import com.go4travel.domain.TravelPackage;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.SQLException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_207 PendingPaymentHandler - staff verify / reject uploaded receipts (boundary: PendingPaymentListWindow.jsp). */
@WebServlet(name = "PendingPaymentHandler", urlPatterns = {"/PendingPaymentHandler"})
public class PendingPaymentHandler extends HttpServlet {

    /** action = verify | reject. Same transitions as the PHP version. */
    public boolean decide(int bookingID, String action, int staffID, String reason) throws SQLException {
        Booking b = BookingDA.readBooking(bookingID);
        if (b == null || !b.isInReview()) return false;
        if ("verify".equals(action)) {
            // The slots are deducted now (first verified payment), not when the booking is created.
            if (!b.holdsSlots()) {
                TravelPackage pkg = TravelPackageDA.readPackage(b.getPackageID());
                if (pkg == null || !pkg.updateSlots(b.getTotalPax())) throw new SQLException("Not enough slots left on this package to approve booking #" + bookingID + ".");
            }
            BookingDA.verifyPayment(bookingID); PaymentDA.setStatus(bookingID, "Verified", staffID);
        }
        else { BookingDA.rejectPayment(bookingID, reason); PaymentDA.setStatus(bookingID, "Rejected", staffID); }
        return true;
    }

    /** Internal cancellation: everything paid so far is queued for a manual refund and the seats go back to the package. */
    public boolean cancelWithRefund(int bookingID, String reason) throws SQLException {
        Booking b = BookingDA.readBooking(bookingID);
        if (b == null || "Cancelled".equals(b.getStatus())) return false;
        if (!BookingDA.cancelInternal(bookingID, reason)) return false;
        if (b.holdsSlots()) TravelPackageDA.restoreSlots(b.getPackageID(), b.getTotalPax());
        return true;
    }

    /** "Bookings" page = bookings that have a payment receipt and are not fully settled yet (same rule as the PHP staffdash.php). */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (Web.requireStaff(req, resp) == 0) return;
        try {
            Web.pullFlash(req, "success", "error");
            List<Booking> rows = new ArrayList<Booking>();
            Map<Integer, Payment> proofs = new HashMap<Integer, Payment>();
            for (Booking b : BookingDA.readAll()) {
                if ("Awaiting Payment".equals(b.getStatus()) || "Cancelled".equals(b.getStatus())) continue;
                Payment p = PaymentDA.readByBooking(b.getBookingID());
                if (p == null) continue;
                if (b.isPaidInFull() && b.isTripSent()) continue;            // fully settled -> Booking Records
                rows.add(b); proofs.put(b.getBookingID(), p);
            }
            Collections.sort(rows, new Comparator<Booking>() {
                int rank(Booking b) {
                    if (b.isInReview()) return 0;
                    if (b.getBalanceDue() > 0 && b.getDueDate() != null && b.getDueDate().getTime() < System.currentTimeMillis()) return 1;
                    return 2;
                }
                public int compare(Booking a, Booking b) { int c = rank(a) - rank(b); return c != 0 ? c : a.getBookingID() - b.getBookingID(); }
            });
            req.setAttribute("bookings", rows);
            req.setAttribute("proofs", proofs);
            Web.forward(req, resp, "staff/PendingPaymentListWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int staffID = Web.requireStaff(req, resp);
        if (staffID == 0) return;
        try {
            int id = Web.intParam(req, "bookingID");
            String action = Web.param(req, "action");
            if (action.equals("cancel_refund")) {
                String reason = Web.param(req, "reason").trim();
                if (!Booking.isStaffCancelReason(reason)) { Web.flash(req, "error", "Please choose the reason for cancelling booking #" + id + "."); Web.redirect(req, resp, "/PendingPaymentHandler"); return; }
                boolean ok = cancelWithRefund(id, reason);
                if (ok) Web.flash(req, "success", "Booking #" + id + " cancelled. A manual refund has been recorded - see the Refunds page.");
                else Web.flash(req, "error", "Booking #" + id + " could not be cancelled (already cancelled?).");
            } else {
                boolean verify = action.equals("verify");
                String rejectReason = Web.param(req, "reason").trim();
                Booking cur = BookingDA.readBooking(id);
                if (!verify && !Booking.isStaffRejectReason(rejectReason)) { Web.flash(req, "error", "Please choose the reason for rejecting booking #" + id + "."); Web.redirect(req, resp, "/PendingPaymentHandler"); return; }
                if (cur != null && !cur.isInReview()) Web.flash(req, "error", "This booking has already been approved and can no longer be changed.");
                else {
                    boolean ok;
                    try { ok = decide(id, verify ? "verify" : "reject", staffID, rejectReason); }
                    catch (SQLException ex) { Web.flash(req, "error", ex.getMessage()); Web.redirect(req, resp, "/PendingPaymentHandler"); return; }
                    if (ok) Web.flash(req, "success", verify ? "Payment verified. Booking marked as Approved." : "Payment proof rejected. The customer can upload a new receipt.");
                    else Web.flash(req, "error", "Invalid action.");
                }
            }
            Web.redirect(req, resp, "/PendingPaymentHandler");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
