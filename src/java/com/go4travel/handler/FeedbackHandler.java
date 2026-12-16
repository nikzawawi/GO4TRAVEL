package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.da.FeedbackDA;
import com.go4travel.domain.Booking;
import com.go4travel.domain.Feedback;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_209 FeedbackHandler - customer submits feedback after the trip; staff read it (FeedbackDashboardWindow.jsp). */
@WebServlet(name = "FeedbackHandler", urlPatterns = {"/FeedbackHandler"})
public class FeedbackHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (Web.requireStaff(req, resp) == 0) return;
        try {
            List<Feedback> all = FeedbackDA.readAll();
            double sum = 0;
            int[] dist = new int[6];
            for (Feedback f : all) { sum += f.getRating(); if (f.getRating() >= 1 && f.getRating() <= 5) dist[f.getRating()]++; }
            req.setAttribute("feedbacks", all);
            req.setAttribute("average", all.isEmpty() ? 0.0 : sum / all.size());
            req.setAttribute("dist", dist);
            Web.forward(req, resp, "staff/FeedbackDashboardWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cid = Web.requireCustomer(req, resp);
        if (cid == 0) return;
        req.setCharacterEncoding("UTF-8");
        try {
            int bookingID = Web.intParam(req, "bookingID");
            Booking b = BookingDA.readBooking(bookingID);
            String msg;
            if (b == null || b.getCustomerID() != cid || !b.isTripFinished() || "Cancelled".equals(b.getStatus())) msg = "Feedback can only be given for your finished trips.";
            else if (FeedbackDA.exists(bookingID)) msg = "You have already submitted feedback for this booking.";
            else {
                int rating = Math.max(1, Math.min(5, Web.intParam(req, "rating")));
                String text = Web.param(req, "comment");
                if (!Web.param(req, "suggestion").isEmpty()) text += "\n\nSuggestion: " + Web.param(req, "suggestion");
                Feedback f = new Feedback();
                f.setBookingID(bookingID); f.setRating(rating); f.setCommentText(text);
                FeedbackDA.save(f);
                msg = "Thank you for your feedback!";
            }
            Web.flash(req, "success", msg);
            Web.redirect(req, resp, "/BookingHandler?action=myBookings");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
