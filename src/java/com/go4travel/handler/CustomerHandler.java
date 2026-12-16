package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.da.CustomerDA;
import com.go4travel.da.TravelPackageDA;
import com.go4travel.da.TravelerDA;
import com.go4travel.domain.*;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_203 CustomerHandler - customer dashboard (action=dashboard) and the staff customer list (action=list|detail). */
@WebServlet(name = "CustomerHandler", urlPatterns = {"/CustomerHandler"})
public class CustomerHandler extends HttpServlet {
    /** One row of the staff customer list (figures worked out from the customer's bookings). */
    public static class CustomerRow {
        public Customer customer;
        public int bookingCount, activeBookings, unpaidBalances, upcomingTrips;
        public double totalPaid;
        public java.sql.Timestamp lastBooking;
    }

    private void listCustomers(HttpServletRequest req) throws Exception {
        String q = Web.param(req, "q").toLowerCase();
        String sort = Web.param(req, "sort");
        final String key = java.util.Arrays.asList("id", "name", "bookings", "paid", "active", "upcoming", "unpaid", "last").contains(sort) ? sort : "id";
        final boolean asc = "asc".equalsIgnoreCase(Web.param(req, "dir"));
        Map<Integer, List<Booking>> byCustomer = new HashMap<Integer, List<Booking>>();
        for (Booking b : BookingDA.readAll()) {
            if (!byCustomer.containsKey(b.getCustomerID())) byCustomer.put(b.getCustomerID(), new ArrayList<Booking>());
            byCustomer.get(b.getCustomerID()).add(b);
        }
        long today = System.currentTimeMillis() - 86400000L;
        List<CustomerRow> rows = new ArrayList<CustomerRow>();
        for (Customer c : CustomerDA.readAll()) {
            if (!q.isEmpty()) {
                String hay = (c.getName() + " " + c.getEmail() + " " + c.getPhoneNo() + " " + c.getPassportNo()).toLowerCase();
                if (!hay.contains(q)) continue;
            }
            CustomerRow r = new CustomerRow();
            r.customer = c;
            List<Booking> l = byCustomer.get(c.getCustomerID());
            if (l != null) for (Booking b : l) {
                r.bookingCount++; r.totalPaid += b.getAmountPaid();
                if (r.lastBooking == null || (b.getBookingDate() != null && b.getBookingDate().after(r.lastBooking))) r.lastBooking = b.getBookingDate();
                boolean dead = "Cancelled".equals(b.getStatus()) || "Rejected".equals(b.getStatus());
                if (dead) continue;
                if (!b.isTripSent()) r.activeBookings++;
                if (b.getBalanceDue() > 0) r.unpaidBalances++;
                if (b.getDepartDate() != null && b.getDepartDate().getTime() >= today) r.upcomingTrips++;
            }
            rows.add(r);
        }
        Collections.sort(rows, new Comparator<CustomerRow>() {
            public int compare(CustomerRow a, CustomerRow b) {
                int c;
                if (key.equals("name")) c = a.customer.getName().compareToIgnoreCase(b.customer.getName());
                else if (key.equals("bookings")) c = a.bookingCount - b.bookingCount;
                else if (key.equals("paid")) c = Double.compare(a.totalPaid, b.totalPaid);
                else if (key.equals("active")) c = a.activeBookings - b.activeBookings;
                else if (key.equals("upcoming")) c = a.upcomingTrips - b.upcomingTrips;
                else if (key.equals("unpaid")) c = a.unpaidBalances - b.unpaidBalances;
                else if (key.equals("last")) c = a.lastBooking == null ? (b.lastBooking == null ? 0 : -1) : (b.lastBooking == null ? 1 : a.lastBooking.compareTo(b.lastBooking));
                else c = a.customer.getCustomerID() - b.customer.getCustomerID();
                return asc ? c : -c;
            }
        });
        req.setAttribute("rows", rows);
        req.setAttribute("q", Web.param(req, "q"));
        req.setAttribute("sortKey", key);
        req.setAttribute("dir", asc ? "ASC" : "DESC");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = Web.param(req, "action");
        try {
            if (action.equals("list") || action.equals("detail")) {
                if (Web.requireStaff(req, resp) == 0) return;
                Web.pullFlash(req, "success");
                if (action.equals("list")) {
                    listCustomers(req);
                    Web.forward(req, resp, "staff/CustomerListWindow");
                } else {
                    Customer c = CustomerDA.readCustomer(Web.intParam(req, "id"));
                    if (c == null) { Web.redirect(req, resp, "/CustomerHandler?action=list"); return; }
                    req.setAttribute("customer", c);
                    req.setAttribute("bookings", BookingDA.readByCustomer(c.getCustomerID()));
                    Web.forward(req, resp, "staff/CustomerDetailWindow");
                }
                return;
            }
            int cid = Web.requireCustomer(req, resp);
            if (cid == 0) return;
            Customer c = Customer.getProfile(cid);
            List<Booking> bks = BookingDA.readByCustomer(cid);
            double pending = 0;
            Booking upcoming = null;
            long now = System.currentTimeMillis();
            for (Booking b : bks) {
                if ("Cancelled".equals(b.getStatus())) continue;
                pending += b.getBalanceDue() - ("Awaiting Payment".equals(b.getStatus()) || "Rejected".equals(b.getStatus()) ? 0 : 0);
                if (b.getDepartDate() != null && b.getDepartDate().getTime() >= now - 86400000L
                        && (upcoming == null || b.getDepartDate().before(upcoming.getDepartDate()))) upcoming = b;
            }
            List<TravelPackage> pk = TravelPackageDA.readOpenPackages();
            req.setAttribute("customer", c);
            req.setAttribute("bookings", bks.size() > 5 ? bks.subList(0, 5) : bks);
            req.setAttribute("totalBookings", bks.size());
            req.setAttribute("pendingPayment", pending);
            req.setAttribute("upcoming", upcoming);
            req.setAttribute("profileComplete", c.checkProfileComplete());
            req.setAttribute("featured", pk.size() > 4 ? pk.subList(0, 4) : pk);
            Web.forward(req, resp, "customer/CustomerDashboardWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
