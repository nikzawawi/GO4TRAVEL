package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.da.CustomerDA;
import com.go4travel.domain.Booking;
import com.go4travel.domain.Customer;
import com.go4travel.util.Formats;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_202 ManageProfileHandler (boundary: ManageProfileWindow.jsp). */
@WebServlet(name = "ManageProfileHandler", urlPatterns = {"/ManageProfileHandler"})
public class ManageProfileHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cid = Web.requireCustomer(req, resp);
        if (cid == 0) return;
        try {
            Web.pullFlash(req, "errors", "success");
            show(req, resp, cid);
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    private void show(HttpServletRequest req, HttpServletResponse resp, int cid) throws Exception {
        Customer c = Customer.getProfile(cid);
        List<Booking> bks = BookingDA.readByCustomer(cid);
        double spent = 0;
        for (Booking b : bks) if (!"Cancelled".equals(b.getStatus())) spent += b.getAmountPaid();
        req.setAttribute("customer", c);
        req.setAttribute("totalBookings", bks.size());
        req.setAttribute("totalSpent", spent);
        Web.forward(req, resp, "customer/ManageProfileWindow");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int cid = Web.requireCustomer(req, resp);
        if (cid == 0) return;
        req.setCharacterEncoding("UTF-8");
        try {
            Customer c = CustomerDA.readCustomer(cid);
            c.setName(Web.param(req, "name").trim().toUpperCase()); c.setEmail(Web.param(req, "email")); c.setPhoneNo(Web.param(req, "phoneNo"));
            c.setNationality(Web.param(req, "nationality")); c.setPassportNo(Web.param(req, "passportNo"));
            c.setBankName(Web.param(req, "bankName")); c.setAccountName(Web.param(req, "accountName").trim().toUpperCase()); c.setAccountNo(Web.param(req, "accountNo"));
            c.setDateOfBirth(Web.dateParam(req, "dateOfBirth")); c.setPassportIssueDate(Web.dateParam(req, "passportIssueDate"));
            c.setPassportExpiryDate(Web.dateParam(req, "passportExpiryDate"));
            c.setPhoneNo(Formats.normPhone(c.getPhoneNo())); c.setPassportNo(Formats.normPassport(c.getPassportNo()));
            List<String> errors = new ArrayList<String>();
            for (String miss : c.getMissingProfileFields()) errors.add(miss + " is required.");
            if (!c.getPhoneNo().isEmpty() && !Formats.validPhone(c.getPhoneNo())) errors.add(Formats.PHONE_HINT);
            if (!c.getPassportNo().isEmpty() && !Formats.validPassport(c.getPassportNo())) errors.add(Formats.PASSPORT_HINT);
            if (!c.getAccountNo().isEmpty() && !Formats.validAccount(c.getAccountNo())) errors.add(Formats.ACCOUNT_HINT);
            if (c.getPassportIssueDate() != null && c.getPassportIssueDate().toLocalDate().isAfter(java.time.LocalDate.now())) errors.add("Passport issue date cannot be in the future.");
            if (c.getPassportExpiryDate() != null && !c.getPassportExpiryDate().toLocalDate().isAfter(java.time.LocalDate.now())) errors.add("Passport has expired. Expiry date must be in the future.");
            if (c.getDateOfBirth() != null && c.getDateOfBirth().after(new java.util.Date())) errors.add("Date of birth cannot be in the future.");
            if (!java.util.Arrays.asList(Formats.BANKS).contains(c.getBankName()) && !c.getBankName().isEmpty()) errors.add("Please choose a bank from the list.");
            if (!c.getEmail().matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) errors.add("Invalid email format.");
            if (c.getPassportIssueDate() != null && c.getPassportExpiryDate() != null && !c.getPassportExpiryDate().after(c.getPassportIssueDate()))
                errors.add("Passport expiry date must be after the issue date.");
            if (errors.isEmpty() && CustomerDA.exists(c.getUsername(), c.getEmail(), cid)) errors.add("That email is already used by another account.");
            if (!errors.isEmpty()) { Web.flash(req, "errors", errors); Web.redirect(req, resp, "/ManageProfileHandler"); return; }
            CustomerDA.updateProfile(c);
            req.getSession().setAttribute("customerName", c.getName());
            Web.flash(req, "success", "Profile updated successfully.");
            Web.redirect(req, resp, "/ManageProfileHandler");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
