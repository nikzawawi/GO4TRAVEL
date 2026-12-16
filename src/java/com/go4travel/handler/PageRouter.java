package com.go4travel.handler;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Pages in /views are only meant to be shown by a Handler (which loads the data and forwards).
 * If someone opens a JSP directly (or an old link), this filter sends them to the right Handler.
 * (A forward() from a Handler does not pass through this filter.)
 */
@WebFilter(urlPatterns = {"/views/*"})
public class PageRouter implements Filter {
    private static final Map<String, String> ROUTES = new HashMap<String, String>();
    static {
        ROUTES.put("LoginWindow.jsp", "/login");
        ROUTES.put("RegisterWindow.jsp", "/register");
        ROUTES.put("CustomerDashboardWindow.jsp", "/CustomerHandler?action=dashboard");
        ROUTES.put("ManageProfileWindow.jsp", "/ManageProfileHandler");
        ROUTES.put("PackageList.jsp", "/TravelPackageHandler?action=list");
        ROUTES.put("PackageDetailWindow.jsp", "/TravelPackageHandler?action=list");
        ROUTES.put("ItineraryWindow.jsp", "/TravelPackageHandler?action=list");
        ROUTES.put("BookingWindow.jsp", "/TravelPackageHandler?action=list");
        ROUTES.put("ConfirmBookingWindow.jsp", "/TravelPackageHandler?action=list");
        ROUTES.put("BookingDetailsWindow.jsp", "/BookingHandler?action=myBookings");
        ROUTES.put("InvoiceWindow.jsp", "/BookingHandler?action=myBookings");
        ROUTES.put("MyBookingWindow.jsp", "/BookingHandler?action=myBookings");
        ROUTES.put("UploadPayment.jsp", "/BookingHandler?action=myBookings");
        ROUTES.put("StaffDashboardWindow.jsp", "/StaffDashboardHandler");
        ROUTES.put("PendingPaymentListWindow.jsp", "/PendingPaymentHandler");
        ROUTES.put("BookingRecordsWindow.jsp", "/BookingHandler?action=records");
        ROUTES.put("RefundWindow.jsp", "/BookingHandler?action=refunds");
        ROUTES.put("CustomerListWindow.jsp", "/CustomerHandler?action=list");
        ROUTES.put("TravelPackageWindow.jsp", "/TravelPackageHandler?action=manage");
        ROUTES.put("TripCalendarWindow.jsp", "/TripCalendarHandler");
        ROUTES.put("FeedbackDashboardWindow.jsp", "/FeedbackHandler");
        ROUTES.put("NotificationWindow.jsp", "/NotificationHandler");
        ROUTES.put("CustomerDetailWindow.jsp", "/CustomerHandler?action=list");
        ROUTES.put("ManageStaffWindow.jsp", "/ManageStaffHandler");
        ROUTES.put("TravelerFormWindow.jsp", "/BookingHandler?action=records");
        ROUTES.put("TripDetailsWindow.jsp", "/BookingHandler?action=records");
    }
    @Override public void init(FilterConfig c) { }
    @Override public void destroy() { }
    @Override
    public void doFilter(ServletRequest rq, ServletResponse rs, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) rq;
        String uri = req.getRequestURI();
        if (!uri.endsWith(".jsp")) { chain.doFilter(rq, rs); return; }      // css, images
        String name = uri.substring(uri.lastIndexOf('/') + 1);
        String target = ROUTES.get(name);
        ((HttpServletResponse) rs).sendRedirect(req.getContextPath() + (target == null ? "/login" : target));
    }
}
