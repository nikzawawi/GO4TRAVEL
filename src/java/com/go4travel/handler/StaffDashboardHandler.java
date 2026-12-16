package com.go4travel.handler;

import com.go4travel.da.*;
import com.go4travel.domain.*;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Staff dashboard (StaffDashboardWindow.jsp): booking figures, revenue, feedback, recent bookings, upcoming departures, notification bell. */
@WebServlet(name = "StaffDashboardHandler", urlPatterns = {"/StaffDashboardHandler"})
public class StaffDashboardHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int staffID = Web.requireStaff(req, resp);
        if (staffID == 0) return;
        try {
            List<Booking> all = BookingDA.readAll();
            int awaiting = 0, pending = 0, settled = 0, cancelled = 0;
            double collected = 0, outstanding = 0;
            List<Booking> upcoming = new ArrayList<Booking>();
            long today = System.currentTimeMillis() - 86400000L;
            for (Booking b : all) {
                String st = b.getStatus();
                if ("Awaiting Payment".equals(st)) awaiting++;
                else if (b.isInReview()) pending++;
                else if ("Cancelled".equals(st)) cancelled++;
                if (("Paid".equals(st) || "Approved".equals(st) || "Confirmed".equals(st)) && b.isTripSent()) settled++;
                boolean dead = "Cancelled".equals(st) || "Rejected".equals(st);
                if (!dead) {
                    collected += b.getAmountPaid(); outstanding += b.getBalanceDue();
                    if (b.getDepartDate() != null && b.getDepartDate().getTime() >= today) upcoming.add(b);
                }
            }
            Collections.sort(upcoming, new Comparator<Booking>() { public int compare(Booking a, Booking b) { return a.getDepartDate().compareTo(b.getDepartDate()); } });
            List<Feedback> fb = FeedbackDA.readAll();
            double sum = 0;
            for (Feedback f : fb) sum += f.getRating();
            req.setAttribute("total", all.size()); req.setAttribute("awaiting", awaiting); req.setAttribute("pending", pending);
            req.setAttribute("settled", settled); req.setAttribute("cancelled", cancelled);
            req.setAttribute("collected", collected); req.setAttribute("outstanding", outstanding);
            req.setAttribute("fbTotal", fb.size()); req.setAttribute("fbAvg", fb.isEmpty() ? 0.0 : sum / fb.size());
            req.setAttribute("recent", all.size() > 6 ? all.subList(0, 6) : all);
            req.setAttribute("upcoming", upcoming.size() > 5 ? upcoming.subList(0, 5) : upcoming);
            req.setAttribute("notiList", NotificationDA.readInbox(false, 8));
            Web.pullFlash(req, "success");
            Web.forward(req, resp, "staff/StaffDashboardWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
