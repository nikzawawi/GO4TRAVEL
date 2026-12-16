package com.go4travel.handler;

import com.go4travel.da.StaffDA;
import com.go4travel.domain.Staff;
import com.go4travel.util.PasswordUtil;
import com.go4travel.util.Web;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Manage Staff (ManageStaffWindow.jsp): add a staff login, reset a password, remove an account. */
@WebServlet(name = "ManageStaffHandler", urlPatterns = {"/ManageStaffHandler"})
public class ManageStaffHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (Web.requireStaff(req, resp) == 0) return;
        try {
            Web.pullFlash(req, "success", "error");
            req.setAttribute("staffList", StaffDA.readAll());
            Web.forward(req, resp, "staff/ManageStaffWindow");
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int me = Web.requireStaff(req, resp);
        if (me == 0) return;
        req.setCharacterEncoding("UTF-8");
        try {
            String action = Web.param(req, "action");
            String login = Web.param(req, "login");
            String password = req.getParameter("password") == null ? "" : req.getParameter("password").trim();
            int id = Web.intParam(req, "staffID");
            if (action.equals("add")) {
                if (login.isEmpty() || login.matches("\\d+")) Web.flash(req, "error", "Staff ID must be a name such as nik or ST004 (numbers alone are reserved for the automatic ID).");
                else if (!login.matches("[A-Za-z0-9._@-]{2,100}")) Web.flash(req, "error", "Staff ID may only use letters, numbers and . _ - @");
                else if (password.length() < 6) Web.flash(req, "error", "Password must be at least 6 characters.");
                else if (StaffDA.loginExists(login)) Web.flash(req, "error", "That Staff ID already exists.");
                else { StaffDA.add(login, PasswordUtil.hash(password)); Web.flash(req, "success", "Staff account added successfully."); }
            } else if (action.equals("reset")) {
                if (password.length() < 6) Web.flash(req, "error", "Password must be at least 6 characters.");
                else { StaffDA.resetPassword(id, PasswordUtil.hash(password)); Web.flash(req, "success", "Password updated."); }
            } else if (action.equals("delete")) {
                if (id == me) Web.flash(req, "error", "You cannot delete the account you are logged in with.");
                else {
                    try { StaffDA.delete(id); Web.flash(req, "success", "Staff account removed."); }
                    catch (SQLException ex) { Web.flash(req, "error", "This staff account is linked to packages / trips, so it cannot be deleted."); }
                }
            }
            Web.redirect(req, resp, "/ManageStaffHandler");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
