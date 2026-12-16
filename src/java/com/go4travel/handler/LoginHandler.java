package com.go4travel.handler;

import com.go4travel.da.CustomerDA;
import com.go4travel.da.StaffDA;
import com.go4travel.domain.Customer;
import com.go4travel.domain.Staff;
import com.go4travel.util.PasswordUtil;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_201 LoginHandler - /login, /logout, /register (boundary: LoginWindow.jsp, RegisterWindow.jsp). */
@WebServlet(name = "LoginHandler", urlPatterns = {"/login", "/logout", "/register"})
public class LoginHandler extends HttpServlet {
    private static final String LOGIN_PAGE = "customer/LoginWindow";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String p = req.getServletPath();
        if (p.equals("/logout")) {
            HttpSession s = req.getSession(false);
            if (s != null) s.invalidate();
            Web.redirect(req, resp, "/login");
            return;
        }
        Web.pullFlash(req, "success");
        if (p.equals("/register")) { req.getRequestDispatcher("/views/customer/RegisterWindow.jsp").forward(req, resp); return; }
        req.setAttribute("role", "staff".equals(req.getParameter("role")) ? "staff" : "customer");
        req.getRequestDispatcher("/views/customer/LoginWindow.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            if (req.getServletPath().equals("/register")) { register(req, resp); return; }
            String role = req.getParameter("role");
            String identifier = Web.param(req, "identifier");
            String password = req.getParameter("password");
            req.setAttribute("role", "staff".equals(role) ? "staff" : "customer");
            req.setAttribute("identifier", identifier);
            if (identifier.isEmpty() || password == null || password.isEmpty()) { fail(req, resp, "Please enter your ID/username and password."); return; }

            if ("staff".equals(role)) {
                Staff s = loginStaff(identifier, password);
                if (s == null) { fail(req, resp, "Invalid Staff ID or password."); return; }
                HttpSession old = req.getSession(false);
                if (old != null) old.invalidate();
                HttpSession ses = req.getSession(true);
                ses.setAttribute("staffID", s.getStaffID());
                ses.setAttribute("staffEmail", s.getEmail());
                Web.redirect(req, resp, "/StaffDashboardHandler");
                return;
            }
            Customer c = loginCustomer(identifier, password);
            if (c == null) { fail(req, resp, "Invalid username/email or password."); return; }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession ses = req.getSession(true);
            ses.setAttribute("customerID", c.getCustomerID());
            ses.setAttribute("username", c.getUsername());
            ses.setAttribute("customerName", c.getName());
            ses.setAttribute("customerEmail", c.getEmail());
            Web.redirect(req, resp, "/CustomerHandler?action=dashboard");
        } catch (Exception e) {
            e.printStackTrace();
            fail(req, resp, "Unable to connect to the database. Please check db.properties and that the database is running. (" + e.getMessage() + ")");
        }
    }

    public Customer loginCustomer(String login, String password) throws java.sql.SQLException {
        Customer c = CustomerDA.readByLogin(login);
        return (c != null && PasswordUtil.verify(password, c.getPassword())) ? c : null;
    }
    public Staff loginStaff(String id, String password) throws java.sql.SQLException {
        Staff s = StaffDA.readByLogin(id);
        return (s != null && PasswordUtil.verify(password, s.getPassword())) ? s : null;
    }

    private void fail(HttpServletRequest req, HttpServletResponse resp, String msg) throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.getRequestDispatcher("/views/customer/LoginWindow.jsp").forward(req, resp);
    }

    private void register(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String username = Web.param(req, "username"), name = Web.param(req, "name"), email = Web.param(req, "email"), phone = Web.param(req, "phone");
        String pass = req.getParameter("password") == null ? "" : req.getParameter("password");
        String pass2 = req.getParameter("password2") == null ? "" : req.getParameter("password2");
        List<String> errors = new ArrayList<String>();
        if (username.isEmpty()) errors.add("Username is required.");
        if (name.isEmpty()) errors.add("Full name is required.");
        if (!email.matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) errors.add("Invalid email format.");
        if (pass.length() < 6) errors.add("Password must be at least 6 characters.");
        if (!pass.equals(pass2)) errors.add("Passwords do not match.");
        if (errors.isEmpty() && CustomerDA.exists(username, email, 0)) errors.add("Username or email is already in use.");
        if (!errors.isEmpty()) {
            req.setAttribute("errors", errors);
            req.getRequestDispatcher("/views/customer/RegisterWindow.jsp").forward(req, resp);
            return;
        }
        Customer c = new Customer();
        c.setUsername(username); c.setName(name); c.setEmail(email); c.setPhoneNo(phone); c.setPassword(PasswordUtil.hash(pass));
        CustomerDA.saveCustomer(c);
        Web.flash(req, "success", "Registration successful! Please sign in.");
        Web.redirect(req, resp, "/login");
    }
}