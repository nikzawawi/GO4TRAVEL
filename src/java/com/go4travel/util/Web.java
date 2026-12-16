package com.go4travel.util;

import com.go4travel.handler.NotificationHandler;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/** Helpers shared by the Handler servlets. */
public final class Web {
    private Web() { }

    public static int customerID(HttpServletRequest r) {
        HttpSession s = r.getSession(false);
        Object o = s == null ? null : s.getAttribute("customerID");
        return o instanceof Integer ? (Integer) o : 0;
    }
    public static int staffID(HttpServletRequest r) {
        HttpSession s = r.getSession(false);
        Object o = s == null ? null : s.getAttribute("staffID");
        return o instanceof Integer ? (Integer) o : 0;
    }
    /** Returns the customer id, or redirects to the login page and returns 0. */
    public static int requireCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = customerID(req);
        if (id == 0) resp.sendRedirect(req.getContextPath() + "/login");
        return id;
    }
    public static int requireStaff(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = staffID(req);
        if (id == 0) resp.sendRedirect(req.getContextPath() + "/login?role=staff");
        return id;
    }
    public static void forward(HttpServletRequest req, HttpServletResponse resp, String jsp) throws ServletException, IOException {
        if (customerID(req) > 0 && jsp.startsWith("customer/")) {
            req.setAttribute("custName", String.valueOf(req.getSession().getAttribute("customerName")));
            java.util.List<String[]> alerts = NotificationHandler.customerAlerts(customerID(req), req.getSession());
            req.setAttribute("alerts", alerts);
        }
        if (staffID(req) > 0 && jsp.startsWith("staff/")) {
            req.setAttribute("staffEmail", String.valueOf(req.getSession().getAttribute("staffEmail")));
            req.setAttribute("staffID", staffID(req));
            req.setAttribute("unreadStaff", NotificationHandler.unreadForStaff(staffID(req)));
        }
        req.getRequestDispatcher("/views/" + jsp + ".jsp").forward(req, resp);
    }
    public static void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }
    public static void flash(HttpServletRequest req, String key, Object v) { req.getSession().setAttribute("flash_" + key, v); }
    public static void pullFlash(HttpServletRequest req, String... keys) {
        HttpSession s = req.getSession(false);
        if (s == null) return;
        for (String k : keys) {
            Object v = s.getAttribute("flash_" + k);
            if (v != null) { req.setAttribute(k, v); s.removeAttribute("flash_" + k); }
        }
    }
    public static int intParam(HttpServletRequest r, String n) { try { return Integer.parseInt(r.getParameter(n).trim()); } catch (Exception e) { return 0; } }
    public static double doubleParam(HttpServletRequest r, String n) { try { return Double.parseDouble(r.getParameter(n).trim()); } catch (Exception e) { return 0; } }
    public static String param(HttpServletRequest r, String n) { String v = r.getParameter(n); return v == null ? "" : v.trim(); }
    public static java.sql.Date dateParam(HttpServletRequest r, String n) {
        try { return java.sql.Date.valueOf(param(r, n)); } catch (Exception e) { return null; }
    }
    public static void error(HttpServletRequest req, HttpServletResponse resp, Exception e) throws ServletException, IOException {
        e.printStackTrace();
        req.setAttribute("errorMessage", e.getClass().getSimpleName() + ": " + e.getMessage());
        resp.setStatus(500);
        req.getRequestDispatcher("/views/Error.jsp").forward(req, resp);
    }
}
