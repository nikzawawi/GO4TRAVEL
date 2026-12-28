package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.da.NotificationDA;
import com.go4travel.domain.Booking;
import com.go4travel.domain.Notification;
import com.go4travel.util.Html;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/**
 * SDD_PKG_210 NotificationHandler.
 * The Notification table is addressed to STAFF (staffID NOT NULL), so staff get a real inbox here (NotificationWindow).
 * Customers get "alerts" computed from the state of their own bookings (shown in the bell menu).
 */
@WebServlet(name = "NotificationHandler", urlPatterns = {"/NotificationHandler"})
public class NotificationHandler extends HttpServlet {

    /** Save a notification for a staff member; never throws (a failed notification must not break a booking). */
    public static void notifyStaff(int bookingID, int staffID, String type, String message) {
        try { NotificationDA.saveNotification(Notification.createNotification(bookingID, staffID, type, message)); } catch (SQLException ignore) { }
    }
    public static int unreadForStaff(int staffID) { try { return NotificationDA.countUnreadAll(); } catch (SQLException e) { return 0; } }

    /** Alerts for the customer's bell menu: {message, when}. */
    public static List<String[]> customerAlerts(int custID) { return customerAlerts(custID, null); }

    /** Same alerts, minus the ones the customer already marked as read in this session. */
    public static List<String[]> customerAlerts(int custID, HttpSession session) {
        List<String[]> all = buildAlerts(custID);
        if (session == null) return all;
        Object seen = session.getAttribute("readAlerts");
        if (!(seen instanceof java.util.Set)) return all;
        List<String[]> out = new ArrayList<String[]>();
        for (String[] a : all) if (!((java.util.Set<?>) seen).contains(a[0])) out.add(a);
        return out;
    }

    private static List<String[]> buildAlerts(int custID) {
        List<String[]> out = new ArrayList<String[]>();
        try {
            for (Booking b : BookingDA.readByCustomer(custID)) {
                String when = Html.date(b.getBookingDate());
                if ("Rejected".equals(b.getStatus())) out.add(new String[]{"Your payment proof for booking #" + b.getBookingID() + " was rejected" + (b.getStaffRejectReason() == null ? "" : " (" + b.getStaffRejectReason() + ")") + ". Please upload a new receipt.", when});
                else if (b.isCancelledByStaff()) out.add(new String[]{"Booking #" + b.getBookingID() + " was cancelled by Al-Alamiyyah staff" + (b.getStaffCancelReason() == null ? "" : " (" + b.getStaffCancelReason() + ")") + "." + (b.getRefundAmount() > 0 ? " Your refund of RM " + Html.rm(b.getRefundAmount()) + " is " + ("Refunded".equals(b.getRefundStatus()) ? "completed." : "being processed.") : ""), when});
                else if ("Approved".equals(b.getStatus()) && b.getBalanceDue() > 0) out.add(new String[]{"Deposit for booking #" + b.getBookingID() + " is verified. Balance of RM " + Html.rm(b.getBalanceDue()) + " is still due.", when});
                else if ("Awaiting Payment".equals(b.getStatus())) out.add(new String[]{"Booking #" + b.getBookingID() + " created. Please pay RM " + Html.rm(b.getPayNow()) + " and upload your receipt" + (b.getDueDate() == null ? "." : " by " + Html.date(b.getDueDate()) + "."), when});
                else if ("Pending Approval".equals(b.getStatus()) || "Balance Review".equals(b.getStatus())) out.add(new String[]{"Your payment receipt for booking #" + b.getBookingID() + " has been received. Staff will verify it soon.", when});
                else if (isRefund(b)) out.add(new String[]{"Your refund of RM " + Html.rm(b.getRefundAmount()) + " for booking #" + b.getBookingID() + " is " + ("Refunded".equals(b.getRefundStatus()) ? "completed." : "being processed."), when});
                else if (b.isTripFinished() && ("Approved".equals(b.getStatus()) || "Confirmed".equals(b.getStatus()))) out.add(new String[]{"How was your trip (booking #" + b.getBookingID() + ")? Please leave feedback in My Bookings.", when});
                else if (b.isTripSent()) out.add(new String[]{"Your trip details (flight, hotel, room) for booking #" + b.getBookingID() + " have been sent. Check View / Print Details.", when});
            }
        } catch (SQLException ignore) { }
        return out;
    }
    private static boolean isRefund(Booking b) { return "Cancelled".equals(b.getStatus()) && b.getRefundAmount() > 0; }

    /** Customer pressed "Mark all as read" in the bell menu: remember it for this session so the alerts do not come back on reload. */
    private static void customerReadAll(HttpServletRequest req) {
        int cid = Web.customerID(req);
        if (cid == 0) return;
        java.util.Set<String> seen = new java.util.HashSet<String>();
        for (String[] a : buildAlerts(cid)) seen.add(a[0]);
        req.getSession().setAttribute("readAlerts", seen);
    }

    /** Only allow redirects inside this web app. */
    private static boolean safeTarget(String to) { return to != null && to.matches("^/[A-Za-z0-9_./?=&%-]*$") && !to.startsWith("//"); }

    /** Staff notification centre: ?  = unread list (NotificationWindow);  action=open|readone|readall|del|clearread. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("customerReadAll".equals(Web.param(req, "action"))) { customerReadAll(req); resp.setStatus(204); return; }
        if (Web.requireStaff(req, resp) == 0) return;
        try {
            String action = Web.param(req, "action");
            int id = Web.intParam(req, "id");
            String back = "home".equals(Web.param(req, "back")) ? "/StaffDashboardHandler" : "/NotificationHandler";
            if (action.equals("open")) {
                if (id > 0) NotificationDA.markRead(id);
                String to = Web.param(req, "to");
                Web.redirect(req, resp, safeTarget(to) ? to : "/PendingPaymentHandler");
                return;
            }
            if (action.equals("readone")) { if (id > 0) NotificationDA.markRead(id); resp.setStatus(204); return; }
            if (action.equals("readall")) { NotificationDA.markEveryoneRead(); Web.redirect(req, resp, back); return; }
            if (action.equals("del")) { if (id > 0) NotificationDA.delete(id); Web.redirect(req, resp, back); return; }
            if (action.equals("clearread")) { NotificationDA.deleteRead(); Web.redirect(req, resp, back); return; }
            List<Notification> items = NotificationDA.readInbox(true, 0);
            java.util.Map<Integer, String> dest = new java.util.HashMap<Integer, String>();
            for (Notification n : items) {
                if (n.getBookingID() > 0 && !dest.containsKey(n.getBookingID())) { Booking b = BookingDA.readBooking(n.getBookingID()); dest.put(n.getBookingID(), b == null ? "" : b.getDestination()); }
            }
            req.setAttribute("items", items);
            req.setAttribute("destinations", dest);
            Web.forward(req, resp, "staff/NotificationWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
