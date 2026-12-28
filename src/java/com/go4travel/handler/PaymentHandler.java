package com.go4travel.handler;

import com.go4travel.connection.DBConnection;
import com.go4travel.da.*;
import com.go4travel.domain.*;
import com.go4travel.util.FileStore;
import com.go4travel.util.PaymentDetails;
import com.go4travel.util.Html;
import com.go4travel.util.UploadedFile;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/**
 * SDD_PKG_206 PaymentHandler - controller of UC113 Upload Payment Proof (boundary: UploadPayment.jsp).
 *   GET  /PaymentHandler?booking=ID            displayUploadPage(paymentCategory, amount)
 *   POST /PaymentHandler?action=submit         uploadReceipt(bookingID, receiptFile)
 */
@WebServlet(name = "PaymentHandler", urlPatterns = {"/PaymentHandler"})
@MultipartConfig(maxFileSize = 6 * 1024 * 1024, maxRequestSize = 7 * 1024 * 1024)
public class PaymentHandler extends HttpServlet {

    /** G1: getPaymentDetails(bookingID) - only for the owner of the booking. */
    public PaymentDetails getPaymentDetails(int custID, int bookingID) throws SQLException {
        Booking b = BookingDA.readBooking(bookingID);
        return (b == null || b.getCustomerID() != custID) ? null : Booking.getPaymentDetails(bookingID);
    }

    /** Text explaining why no receipt can be uploaded now, or null when it is allowed. */
    public String uploadBlockedReason(Booking b) {
        if ("Cancelled".equals(b.getStatus())) return "This booking has been cancelled. No payment upload is possible.";
        if ("Paid".equals(b.getPaymentStatus())) return "Your payment is fully settled. No further upload needed.";
        if (b.isInReview()) return "You have already uploaded a payment proof. Our staff is reviewing it.";
        if (!b.checkUploadAllowed()) return "Your payment is fully settled. No further upload needed.";
        return null;
    }

    /** G1: submitReceipt(bookingID, receiptFile). Returns an error text or null when saved. */
    public String submitReceipt(int custID, int bookingID, UploadedFile receiptFile) throws SQLException {
        Booking b = BookingDA.readBooking(bookingID);
        if (b == null || b.getCustomerID() != custID) return "Booking not found.";
        String blocked = uploadBlockedReason(b);
        if (blocked != null) return blocked;
        PaymentDetails d = b.currentPaymentDetails();           // stage + amount are decided here, never by the form
        Payment p = Payment.createPayment(bookingID, d.getPaymentCategory(), d.getAmount(), receiptFile);
        if (!p.validateFile()) return p.getError();
        String stored = "proof_" + bookingID + "_" + System.currentTimeMillis() + "." + receiptFile.getExtension();
        try { FileStore.write("proofs", stored, receiptFile.getBytes()); } catch (IOException e) { return "Failed to save file. Please try again."; }
        p.setFileName(stored);
        DBConnection.begin();
        try {
            PaymentDA.savePayment(p);
            Booking.updateStatus(bookingID, "Balance".equals(d.getPaymentCategory()) ? "Balance Review" : "Pending Approval");
            DBConnection.commit();
        } catch (SQLException | RuntimeException e) { DBConnection.rollback(); throw e; }
        String stage = "Balance".equals(d.getPaymentCategory()) ? "balance" : ("Full".equals(d.getPaymentCategory()) ? "full" : "deposit");
        NotificationHandler.notifyStaff(bookingID, b.getPackageStaffID(), "proof_to_review",
            "Customer uploaded a " + stage + " payment proof for booking #" + bookingID + ". Please review and approve/reject it.");
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cid = Web.requireCustomer(req, resp);
        if (cid == 0) return;
        try { show(req, resp, cid, Web.intParam(req, "booking"), null); } catch (Exception e) { Web.error(req, resp, e); }
    }

    private void show(HttpServletRequest req, HttpServletResponse resp, int cid, int bookingID, String error) throws Exception {
        Booking b = BookingDA.readBooking(bookingID);
        if (b == null || b.getCustomerID() != cid) { Web.redirect(req, resp, "/BookingHandler?action=myBookings"); return; }
        String blocked = uploadBlockedReason(b);
        if (blocked != null) { Web.flash(req, "success", blocked); Web.redirect(req, resp, "/BookingHandler?action=invoice&booking=" + bookingID); return; }
        PaymentDetails d = b.currentPaymentDetails();
        List<String[]> proofs = new ArrayList<String[]>();
        Payment last = PaymentDA.readByBooking(bookingID);
        if (last != null) proofs.add(new String[]{last.getPaymentCategory(), String.format("%.2f", last.getAmount()), Html.dateTime(last.getUploadDate()), last.getVerifyStatus()});
        List<String> errors = new ArrayList<String>();
        if (error != null) errors.add(error);
        req.setAttribute("booking", b);
        req.setAttribute("uploadStage", d.getPaymentCategory());
        req.setAttribute("stageAmount", d.getAmount());
        req.setAttribute("proofs", proofs);
        req.setAttribute("errors", errors);
        req.setAttribute("rejected", "Rejected".equals(b.getStatus()));
        Web.forward(req, resp, "customer/UploadPayment");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cid = Web.requireCustomer(req, resp);
        if (cid == 0) return;
        try {
            int bookingID = Web.intParam(req, "bookingID");
            UploadedFile uf = null;
            try {
                Part part = req.getPart("proof");
                if (part != null && part.getSize() > 0 && part.getSubmittedFileName() != null && !part.getSubmittedFileName().isEmpty())
                    uf = new UploadedFile(part.getSubmittedFileName(), part.getContentType(), UploadedFile.readAll(part.getInputStream()));
            } catch (IllegalStateException tooBig) { show(req, resp, cid, bookingID, "File is too large. Maximum 5MB."); return; }
            String err = submitReceipt(cid, bookingID, uf);
            if (err != null) { show(req, resp, cid, bookingID, err); return; }
            Web.flash(req, "success", "Payment proof uploaded successfully. Our staff will review and verify it shortly.");
            Web.redirect(req, resp, "/BookingHandler?action=invoice&booking=" + bookingID);
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
