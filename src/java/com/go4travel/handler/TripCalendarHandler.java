package com.go4travel.handler;

import com.go4travel.da.TravelPackageDA;
import com.go4travel.da.TripCalendarDA;
import com.go4travel.da.TripDetailsDA;
import com.go4travel.domain.TravelPackage;
import com.go4travel.domain.TripCalendar;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_208 TripCalendarHandler - staff trip calendar and package itinerary notes (TripCalendarWindow.jsp, AddNotesWindow). */
@WebServlet(name = "TripCalendarHandler", urlPatterns = {"/TripCalendarHandler"})
public class TripCalendarHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (Web.requireStaff(req, resp) == 0) return;
        try {
            Web.pullFlash(req, "success", "errors");
            java.util.Calendar now = java.util.Calendar.getInstance();
            int year = Web.intParam(req, "y") > 0 ? Web.intParam(req, "y") : now.get(java.util.Calendar.YEAR);
            int month = Web.intParam(req, "m") > 0 ? Web.intParam(req, "m") : now.get(java.util.Calendar.MONTH) + 1;
            if (month < 1) { month = 12; year--; }
            if (month > 12) { month = 1; year++; }
            req.setAttribute("year", year); req.setAttribute("month", month);
            req.setAttribute("trips", TripCalendarDA.readAll());
            List<TravelPackage> pkgs = TravelPackageDA.readAll();
            req.setAttribute("packages", pkgs);
            java.util.Map<Integer, String> notes = new java.util.HashMap<Integer, String>();
            for (TravelPackage p : pkgs) { com.go4travel.domain.TripDetails d = TripDetailsDA.readByPackage(p.getPackageID()); notes.put(p.getPackageID(), d == null || d.getNotes() == null ? "" : d.getNotes()); }
            req.setAttribute("notesByPackage", notes);
            req.setAttribute("bookings", com.go4travel.da.BookingDA.readAll());
            Web.forward(req, resp, "staff/TripCalendarWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int staffID = Web.requireStaff(req, resp);
        if (staffID == 0) return;
        req.setCharacterEncoding("UTF-8");
        try {
            String action = Web.param(req, "action");
            if (action.equals("add")) {
                TripCalendar t = new TripCalendar();
                t.setPackageID(Web.intParam(req, "packageID")); t.setDepartureDate(Web.dateParam(req, "departureDate")); t.setReturnDate(Web.dateParam(req, "returnDate"));
                t.setTripStatus(Web.param(req, "tripStatus").isEmpty() ? "Upcoming" : Web.param(req, "tripStatus")); t.setStaffID(staffID);
                List<String> errors = new ArrayList<String>();
                if (t.getPackageID() == 0) errors.add("Choose a package.");
                if (t.getDepartureDate() == null || t.getReturnDate() == null) errors.add("Departure and return dates are required.");
                else if (t.getReturnDate().before(t.getDepartureDate())) errors.add("Return date cannot be before the departure date.");
                else if (t.getDepartureDate().toLocalDate().isBefore(java.time.LocalDate.now())) errors.add("Departure date cannot be in the past.");
                if (errors.isEmpty()) {
                    t.setReminderDate(new Timestamp(t.getDepartureDate().getTime() - 7L * 86400000L));
                    TripCalendarDA.save(t);
                    Web.flash(req, "success", "Trip added to the calendar for " + t.getDepartureDate() + ".");
                } else Web.flash(req, "errors", errors);
            } else if (action.equals("status")) {
                TripCalendarDA.updateStatus(Web.intParam(req, "calendarID"), Web.param(req, "tripStatus"));
                Web.flash(req, "success", "Trip status updated.");
            } else if (action.equals("delete")) {
                TripCalendarDA.delete(Web.intParam(req, "calendarID"));
                Web.flash(req, "success", "Trip removed.");
            } else if (action.equals("notes")) {
                TravelPackage p = TravelPackageDA.readPackage(Web.intParam(req, "packageID"));
                if (p != null) { TripDetailsDA.saveNotes(p.getPackageID(), p.getPackageName(), p.getDestination(), Web.param(req, "notes").trim()); Web.flash(req, "success", "Notes saved for " + p.getDestination() + "."); }
                else Web.flash(req, "errors", java.util.Arrays.asList("No package found for these notes."));
            }
            java.sql.Date back = Web.dateParam(req, "departureDate");
            if (back == null) back = Web.dateParam(req, "backDate");
            String q = "";
            if (back != null) { java.util.Calendar c = java.util.Calendar.getInstance(); c.setTime(back); q = "?y=" + c.get(java.util.Calendar.YEAR) + "&m=" + (c.get(java.util.Calendar.MONTH) + 1); }
            Web.redirect(req, resp, "/TripCalendarHandler" + q);
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
