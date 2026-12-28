package com.go4travel.handler;

import com.go4travel.connection.DBConnection;
import com.go4travel.da.*;
import com.go4travel.domain.*;
import com.go4travel.util.Html;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.SQLException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/**
 * SDD_PKG_205 BookingHandler - controller of UC112 Book Travel Package (+ My Bookings, invoice, cancel, and the staff booking records).
 * G1 method names: bookPackage -> addTraveler -> reviewBooking -> confirmBooking.
 */
@WebServlet(name = "BookingHandler", urlPatterns = {"/BookingHandler"})
public class BookingHandler extends HttpServlet {
    static final String[] FORM_FIELDS = {"fullName","fatherName","motherName","grandfatherName","familyName","nationality","icNo","passportNo",
        "passportIssueDate","passportExpiryDate","dateOfBirth","gender","religion","maritalStatus","placeOfBirth","occupation","phoneNo","email","address",
        "kinName","kinRelationship","kinIcNo","kinPhoneNo","kinAddress"};

    /** Text fields stored in capital letters (email, drop-downs, dates and digits are kept as they are). */
    static final java.util.List<String> UPPER_FIELDS = java.util.Arrays.asList("fullName","fatherName","motherName","grandfatherName","familyName","placeOfBirth","occupation","address","kinName","kinAddress");

    // ------------------------------------------------------------------ G1 methods
    /** G1: bookPackage(custID, packageID) - returns an error text, or null and fills 'data'. */
    public String bookPackage(int custID, int packageID, Map<String, Object> data) throws SQLException {
        Customer profile = Customer.getProfile(custID);
        if (profile == null) return "Customer not found.";
        if (!profile.checkProfileComplete()) return "PROFILE:Please complete your profile before booking: " + String.join(", ", profile.getMissingProfileFields()) + ".";
        TravelPackage pkg = TravelPackageDA.readPackage(packageID);
        if (pkg == null || !TravelPackage.isOpen(pkg.getStatus())) return "Package not found or unavailable.";
        if (!TravelPackage.checkAvailability(packageID)) return "This package is fully booked.";
        if (pkg.isBookingClosed())
            return "Booking for this trip is closed (less than " + TravelPackage.BOOKING_CLOSE_DAYS + " days before departure).";
        data.put("customer", profile);
        data.put("pkg", pkg);
        data.put("saved", TravelerDA.readSaved(custID));
        return null;
    }

    /** G1: addTraveler(travelerInfo, documents) */
    public Traveler addTraveler(Map<String, String> travelerInfo, Map<String, String> documents) { return Traveler.createTraveler(travelerInfo, documents); }

    /** G1: reviewBooking(paymentCategory) - validates the travelers and slots. */
    public PendingBooking reviewBooking(int packageID, String paymentCategory, boolean self, List<Traveler> travelers, List<String> errors) throws SQLException {
        PendingBooking pb = new PendingBooking();
        pb.setPackageID(packageID);
        TravelPackage early = TravelPackageDA.readPackage(packageID);
        boolean fullOnly = early != null && early.isFullPaymentOnly();
        pb.setPaymentCategory("Full".equals(paymentCategory) || fullOnly ? "Full" : "Deposit");
        pb.setAccountHolderTravelling(self);
        pb.setTravelers(travelers);
        if (travelers.isEmpty()) errors.add("At least one traveler is required.");
        TravelPackage p = TravelPackageDA.readPackage(packageID);
        if (p == null || !TravelPackage.isOpen(p.getStatus())) errors.add("Invalid package.");
        else if (p.isBookingClosed()) errors.add("Booking for this trip is closed (less than " + TravelPackage.BOOKING_CLOSE_DAYS + " days before departure).");
        else if (!TravelPackage.validateSlots(packageID, travelers.size())) errors.add("Not enough slots. Only " + p.getAvailableSlots() + " left.");
        for (int i = 0; i < travelers.size(); i++)
            if (!travelers.get(i).validateTraveler()) for (String e : travelers.get(i).getErrors()) errors.add("Traveler " + (i + 1) + ": " + e);
        return pb;
    }

    /** G1: confirmBooking(packageID, paymentCategory) - booking + travelers + invoice + slots in ONE transaction. Returns bookingID. */
    public int confirmBooking(int custID, PendingBooking pb) throws SQLException {
        int bookingID;
        Booking b;
        DBConnection.begin();
        try {
            if (!TravelPackage.validateSlots(pb.getPackageID(), pb.getTotalPax())) throw new SQLException("Not enough slots available.");
            b = Booking.createBooking(custID, pb.getPackageID(), pb.getPaymentCategory(), pb.getTotalPax());
            bookingID = BookingDA.saveBooking(b);
            for (Traveler t : pb.getTravelers()) t.saveTraveler(bookingID, custID);
            InvoiceDA.saveInvoice(Invoice.createInvoice(b));
            // Slots are NOT taken here: they are deducted when staff verify the payment (PendingPaymentHandler.decide).
            DBConnection.commit();
        } catch (SQLException | RuntimeException e) {
            DBConnection.rollback();
            throw e;
        }
        NotificationHandler.notifyStaff(bookingID, b.getPackageStaffID(), "new_booking",
            "New booking #" + bookingID + " for " + b.getDestination() + " (" + b.getTotalPax() + " pax) by " + b.getCustomerName() + " is awaiting payment.");
        return bookingID;
    }

    /** Customer cancels (until 30 days before departure): refund per policy (75% / 50%), slots go back if they were taken, staff are told. */
    public String cancelBooking(int custID, int bookingID) throws SQLException {
        Booking b = BookingDA.readBooking(bookingID);
        if (b == null || b.getCustomerID() != custID || !b.canCancel()) return null;
        double refund = b.refundAmountByPolicy();
        BookingDA.cancelBooking(bookingID, refund, refund > 0 ? "Refund Pending" : "No Refund");
        if (b.holdsSlots()) TravelPackageDA.restoreSlots(b.getPackageID(), b.getTotalPax());
        NotificationHandler.notifyStaff(bookingID, b.getPackageStaffID(), "booking_cancelled",
            "Customer cancelled booking #" + bookingID + ". Refund due (policy " + b.refundPercent() + "%): RM " + Html.rm(refund) + ".");
        return "Your booking has been cancelled. Refund (per policy): RM " + Html.rm(refund) + ".";
    }

    // ------------------------------------------------------------------ servlet
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = Web.param(req, "action");
        try {
            if (action.equals("records") || action.equals("detail") || action.equals("refunds") || action.equals("travelers") || action.equals("trip")) { staffGet(req, resp, action); return; }
            int cid = Web.requireCustomer(req, resp);
            if (cid == 0) return;
            switch (action) {
                case "form": showForm(req, resp, cid, Web.intParam(req, "id"), null, null); return;
                case "invoice": showInvoice(req, resp, cid); return;
                case "details": showDetails(req, resp, cid); return;
                default: showMyBookings(req, resp, cid);
            }
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    private void showForm(HttpServletRequest req, HttpServletResponse resp, int cid, int packageID, List<Traveler> prefill, List<String> errors) throws Exception {
        Map<String, Object> data = new HashMap<String, Object>();
        String err = bookPackage(cid, packageID, data);
        if (err != null) {
            if (err.startsWith("PROFILE:")) { Web.flash(req, "errors", Arrays.asList(err.substring(8))); Web.redirect(req, resp, "/ManageProfileHandler"); }
            else { Web.flash(req, "error", err); Web.redirect(req, resp, "/TravelPackageHandler?action=list"); }
            return;
        }
        req.setAttribute("pkg", data.get("pkg"));
        req.setAttribute("customer", data.get("customer"));
        req.setAttribute("fullOnly", ((TravelPackage) data.get("pkg")).isFullPaymentOnly());
        req.setAttribute("savedTravelers", data.get("saved"));
        req.setAttribute("savedJson", travelersJson((List<Traveler>) data.get("saved")));
        req.setAttribute("prefillJson", prefill == null ? "[]" : travelersJson(prefill, true));
        req.setAttribute("errors", errors == null ? new ArrayList<String>() : errors);
        Web.forward(req, resp, "customer/BookingWindow");
    }

    static String travelersJson(List<Traveler> list) { return travelersJson(list, false); }

    /** withDocs = also put the uploaded picture data (kept in the session) back, so "Edit details" does not lose the images. */
    static String travelersJson(List<Traveler> list, boolean withDocs) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(',');
            sb.append('{');
            for (int k = 0; k < FORM_FIELDS.length; k++) {
                if (k > 0) sb.append(',');
                sb.append(Html.jsonString(FORM_FIELDS[k])).append(':').append(Html.jsonString(list.get(i).getFieldValue(FORM_FIELDS[k])));
            }
            if (withDocs) {
                for (String k : new String[]{"icImage", "passportImage", "photoImage"}) {
                    String v = list.get(i).getDocuments().get(k);
                    if (v != null && !v.isEmpty()) sb.append(',').append(Html.jsonString(k)).append(':').append(Html.jsonString(v));
                }
            }
            sb.append('}');
        }
        return sb.append(']').toString();
    }

    private void showInvoice(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        Booking b = BookingDA.readBooking(Web.intParam(req, "booking"));
        if (b == null || b.getCustomerID() != cid) { Web.redirect(req, resp, "/BookingHandler?action=myBookings"); return; }
        Web.pullFlash(req, "success");
        req.setAttribute("booking", b);
        req.setAttribute("invoice", InvoiceDA.readByBooking(b.getBookingID()));
        req.setAttribute("travelers", TravelerDA.readByBooking(b.getBookingID()));
        req.setAttribute("payment", PaymentDA.readByBooking(b.getBookingID()));
        Web.forward(req, resp, "customer/InvoiceWindow");
    }

    /** "View / Print Details": everything about one booking (travelers, documents, trip details, itinerary). */
    private void showDetails(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        Booking b = BookingDA.readBooking(Web.intParam(req, "booking"));
        if (b == null || b.getCustomerID() != cid) { Web.redirect(req, resp, "/BookingHandler?action=myBookings"); return; }
        TravelPackage pkg = TravelPackageDA.readPackage(b.getPackageID());
        TripDetails td = TripDetailsDA.readByPackage(b.getPackageID());
        req.setAttribute("booking", b);
        req.setAttribute("pkg", pkg);
        req.setAttribute("customer", CustomerDA.readCustomer(cid));
        req.setAttribute("travelers", TravelerDA.readByBooking(b.getBookingID()));
        req.setAttribute("tripNotes", td == null ? "" : td.getNotes());
        Web.forward(req, resp, "customer/BookingDetailsWindow");
    }

    private void showMyBookings(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        List<Booking> bks = BookingDA.readByCustomer(cid);
        Map<Integer, List<Traveler>> trav = new HashMap<Integer, List<Traveler>>();
        Map<Integer, String> notes = new HashMap<Integer, String>();
        Set<Integer> rated = new HashSet<Integer>();
        for (Booking b : bks) {
            trav.put(b.getBookingID(), TravelerDA.readByBooking(b.getBookingID()));
            if (FeedbackDA.exists(b.getBookingID())) rated.add(b.getBookingID());
            if (!notes.containsKey(b.getPackageID())) { TripDetails d = TripDetailsDA.readByPackage(b.getPackageID()); notes.put(b.getPackageID(), d == null ? null : d.getNotes()); }
        }
        Web.pullFlash(req, "success");
        req.setAttribute("bookings", bks);
        req.setAttribute("travelersByBooking", trav);
        req.setAttribute("notesByPackage", notes);
        req.setAttribute("ratedIds", rated);
        Web.forward(req, resp, "customer/MyBookingWindow");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = Web.param(req, "action");
        try {
            if (action.equals("saveTrip") || action.equals("refundDone")) { staffPost(req, resp, action); return; }
            int cid = Web.requireCustomer(req, resp);
            if (cid == 0) return;
            switch (action) {
                case "review": review(req, resp, cid); return;
                case "edit": {
                    PendingBooking back = (PendingBooking) req.getSession().getAttribute("pendingBooking");
                    if (back == null) { Web.redirect(req, resp, "/TravelPackageHandler?action=list"); return; }
                    showForm(req, resp, cid, back.getPackageID(), back.getTravelers(), null);
                    return;
                }
                case "confirm": confirm(req, resp, cid); return;
                case "cancel": {
                    String msg = cancelBooking(cid, Web.intParam(req, "bookingID"));
                    Web.flash(req, "success", msg == null ? "Could not cancel the booking." : msg);
                    Web.redirect(req, resp, "/BookingHandler?action=myBookings");
                    return;
                }
                default: Web.redirect(req, resp, "/BookingHandler?action=myBookings");
            }
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    private void review(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        int packageID = Web.intParam(req, "packageID");
        boolean self = "1".equals(req.getParameter("accountHolderTravelling"));
        String[] names = req.getParameterValues("t_fullName[]");
        int n = names == null ? 0 : names.length;
        List<Traveler> travelers = new ArrayList<Traveler>();
        for (int i = 0; i < n; i++) {
            Map<String, String> info = new HashMap<String, String>();
            for (String f : FORM_FIELDS) {
                String[] a = req.getParameterValues("t_" + f + "[]");
                String fv = a != null && i < a.length ? a[i] : "";
                if (f.equals("passportNo")) fv = com.go4travel.util.Formats.normPassport(fv);
                else if (UPPER_FIELDS.contains(f)) fv = fv.trim().toUpperCase();
                info.put(f, fv);
            }
            info.put("kinICNo", info.get("kinIcNo"));
            Map<String, String> docs = new HashMap<String, String>();
            for (String d : new String[]{"icImage", "passportImage", "photoImage"}) {
                String[] a = req.getParameterValues("t_" + d + "[]");
                if (a != null && i < a.length && a[i] != null && !a[i].isEmpty()) docs.put(d, a[i]);
            }
            travelers.add(addTraveler(info, docs));
        }
        List<String> errors = new ArrayList<String>();
        PendingBooking pb = reviewBooking(packageID, req.getParameter("paymentCategory"), self, travelers, errors);
        if (!errors.isEmpty()) { showForm(req, resp, cid, packageID, travelers, errors); return; }
        req.getSession().setAttribute("pendingBooking", pb);
        req.setAttribute("pkg", TravelPackageDA.readPackage(packageID));
        req.setAttribute("preview", Booking.createBooking(cid, packageID, pb.getPaymentCategory(), pb.getTotalPax()));
        req.setAttribute("pending", pb);
        Web.forward(req, resp, "customer/ConfirmBookingWindow");
    }

    private void confirm(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        PendingBooking pb = (PendingBooking) req.getSession().getAttribute("pendingBooking");
        if (pb == null) { Web.redirect(req, resp, "/TravelPackageHandler?action=list"); return; }
        try {
            int bookingID = confirmBooking(cid, pb);
            req.getSession().removeAttribute("pendingBooking");
            Web.flash(req, "success", "Booking created! Please make payment and upload your receipt.");
            Web.redirect(req, resp, "/BookingHandler?action=invoice&booking=" + bookingID);
        } catch (SQLException e) {
            showForm(req, resp, cid, pb.getPackageID(), pb.getTravelers(), new ArrayList<String>(Arrays.asList("Failed to create booking: " + e.getMessage())));
        }
    }

    // ------------------------------------------------------------------ staff side
    private void staffGet(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        if (Web.requireStaff(req, resp) == 0) return;
        Web.pullFlash(req, "success", "error");
        if (action.equals("records")) {
            req.setAttribute("bookings", BookingDA.readAll());
            Web.forward(req, resp, "staff/BookingRecordsWindow");
        } else if (action.equals("refunds")) {
            List<Booking> pending = new ArrayList<Booking>(), done = new ArrayList<Booking>();
            Map<Integer, Customer> customers = new HashMap<Integer, Customer>();
            for (Booking b : BookingDA.readRefundDue()) {
                if ("Refund Pending".equals(b.getRefundStatus())) pending.add(b);
                else if ("Refunded".equals(b.getRefundStatus())) done.add(b);
                else continue;
                if (!customers.containsKey(b.getCustomerID())) customers.put(b.getCustomerID(), CustomerDA.readCustomer(b.getCustomerID()));
            }
            req.setAttribute("pending", pending);
            req.setAttribute("done", done.size() > 20 ? done.subList(0, 20) : done);
            req.setAttribute("customers", customers);
            Web.forward(req, resp, "staff/RefundWindow");
        } else {
            // travelers (printable traveler form) | trip (flight / room / itinerary)  | detail (old link) -> trip
            Booking b = BookingDA.readBooking(Web.intParam(req, "booking") > 0 ? Web.intParam(req, "booking") : Web.intParam(req, "id"));
            req.setAttribute("booking", b);
            if (b != null) {
                req.setAttribute("customer", CustomerDA.readCustomer(b.getCustomerID()));
                req.setAttribute("travelers", TravelerDA.readByBooking(b.getBookingID()));
                TripDetails td = TripDetailsDA.readByPackage(b.getPackageID());
                req.setAttribute("notes", td == null ? "" : td.getNotes());
            }
            Web.forward(req, resp, action.equals("travelers") ? "staff/TravelerFormWindow" : "staff/TripDetailsWindow");
        }
    }

    private static boolean blank(String v) { return v == null || v.trim().isEmpty(); }

    private void staffPost(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        if (Web.requireStaff(req, resp) == 0) return;
        int id = Web.intParam(req, "bookingID");
        if (action.equals("saveTrip")) {
            Booking b = BookingDA.readBooking(id);
            if (b == null) { Web.redirect(req, resp, "/BookingHandler?action=records"); return; }
            String pnr = Web.param(req, "flightPNR"), room = Web.param(req, "hotelRoomNo"), bus = Web.param(req, "busNo"), notes = Web.param(req, "notes");
            boolean send = "send".equals(Web.param(req, "mode"));
            List<String> missing = new ArrayList<String>();
            if (pnr.isEmpty()) missing.add("flight PNR");
            if (room.isEmpty()) missing.add("hotel room number");
            if (notes.isEmpty()) missing.add("itinerary / notes");
            if (!missing.isEmpty()) {
                Web.flash(req, "error", "INVALID INFORMATION - please fill in: " + missing.toString().replace("[", "").replace("]", "") + ".");
            } else {
                BookingDA.updateTripInfo(id, pnr, room, bus);
                TripDetailsDA.saveNotes(b.getPackageID(), b.getPackageName(), b.getDestination(), notes);
                if (send && b.isPaidInFull()) {
                    BookingDA.markTripSent(id);
                    Web.flash(req, "success", "Trip details sent to the customer. This booking is now marked as settled.");
                } else if (send) {
                    Web.flash(req, "success", "You can only send trip details after the customer has paid IN FULL (no outstanding balance). The details have been saved as a draft.");
                } else {
                    Web.flash(req, "success", "Draft saved. The customer has NOT been notified yet - click \"Send to Customer\" when ready.");
                }
            }
            Web.redirect(req, resp, "/BookingHandler?action=trip&booking=" + id);
        } else {
            BookingDA.setRefundDone(id);
            Web.flash(req, "success", "Refund for booking #" + id + " marked as completed.");
            String back = Web.param(req, "back");
            Web.redirect(req, resp, back.equals("customer") ? "/CustomerHandler?action=detail&id=" + Web.intParam(req, "customerID") : "/BookingHandler?action=refunds");
        }
    }
}
