package com.go4travel.handler;

import com.go4travel.da.TravelPackageDA;
import com.go4travel.da.TripCalendarDA;
import com.go4travel.da.TripDetailsDA;
import com.go4travel.domain.TravelPackage;
import com.go4travel.domain.TripCalendar;
import com.go4travel.domain.TripDetails;
import com.go4travel.util.Web;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** SDD_PKG_204 TravelPackageHandler. Customer: list / detail / itinerary. Staff: manage / form / save / status. */
@WebServlet(name = "TravelPackageHandler", urlPatterns = {"/TravelPackageHandler"})
@javax.servlet.annotation.MultipartConfig(maxFileSize = 6 * 1024 * 1024, maxRequestSize = 32 * 1024 * 1024)
public class TravelPackageHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = Web.param(req, "action");
        try {
            if (action.equals("manage") || action.equals("form")) {
                if (Web.requireStaff(req, resp) == 0) return;
                Web.pullFlash(req, "success", "errors");
                if (action.equals("manage")) {
                    req.setAttribute("packages", TravelPackageDA.readAll());
                    Web.forward(req, resp, "staff/TravelPackageWindow");
                } else {
                    Web.redirect(req, resp, "/TravelPackageHandler?action=manage");   // add / edit now happen in the pop-up on the manage page
                }
                return;
            }
            if (Web.requireCustomer(req, resp) == 0) return;
            Web.pullFlash(req, "error");
            if (action.equals("detail") || action.equals("itinerary")) {
                TravelPackage p = TravelPackageDA.readPackage(Web.intParam(req, "id"));
                if (p == null || !TravelPackage.isOpen(p.getStatus())) {
                    Web.flash(req, "error", "Package not found or unavailable.");
                    Web.redirect(req, resp, "/TravelPackageHandler?action=list");
                    return;
                }
                req.setAttribute("pkg", p);
                if (action.equals("itinerary")) {
                    req.setAttribute("details", TripDetailsDA.readByPackage(p.getPackageID()));
                    Web.forward(req, resp, "customer/ItineraryWindow");
                } else Web.forward(req, resp, "customer/PackageDetailWindow");
                return;
            }
            String q = Web.param(req, "q").toLowerCase();
            String cat = Web.param(req, "category");
            List<TravelPackage> out = new ArrayList<TravelPackage>();
            for (TravelPackage p : TravelPackageDA.readOpenPackages()) {
                if (!cat.isEmpty() && !cat.equals("All") && !cat.equals(p.getCategory())) continue;
                if (!q.isEmpty()) {
                    String d = (p.getDestination() + " " + p.getPackageName()).toLowerCase();
                    String it = p.getItinerary() == null ? "" : p.getItinerary().toLowerCase();
                    if (!d.contains(q) && !it.contains(q)) continue;
                }
                out.add(p);
            }
            req.setAttribute("packages", out);
            req.setAttribute("q", Web.param(req, "q"));
            req.setAttribute("category", cat.isEmpty() ? "All" : cat);
            Web.forward(req, resp, "customer/PackageList");
        } catch (Exception e) { Web.error(req, resp, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int staffID = Web.requireStaff(req, resp);
        if (staffID == 0) return;
        req.setCharacterEncoding("UTF-8");
        try {
            String action = Web.param(req, "action");
            if (action.equals("delete")) {
                int pid = Web.intParam(req, "packageID");
                try {
                    TravelPackageDA.deletePackage(pid);
                    Web.flash(req, "success", "Package deleted successfully.");
                } catch (java.sql.SQLException ex) {
                    Web.flash(req, "errors", java.util.Arrays.asList("This package already has bookings, so it cannot be deleted. Set its status to Inactive instead."));
                }
                Web.redirect(req, resp, "/TravelPackageHandler?action=manage");
                return;
            }
            if (action.equals("status")) {
                TravelPackageDA.setStatus(Web.intParam(req, "id"), Web.param(req, "status"));
                Web.flash(req, "success", "Package status updated.");
            } else if (action.equals("save")) {
                TravelPackage p = new TravelPackage();
                p.setPackageID(Web.intParam(req, "packageID"));
                p.setPackageName(Web.param(req, "packageName")); p.setDestination(Web.param(req, "destination"));
                p.setItinerary(Web.param(req, "itinerary")); p.setAccommodation(Web.param(req, "accommodation").equals("other") ? Web.param(req, "accommodation_custom") : Web.param(req, "accommodation"));
                p.setTransportation(Web.param(req, "transportation")); p.setDuration(Web.param(req, "duration"));
                p.setPrice(Web.doubleParam(req, "price")); p.setDepositAmount(Web.doubleParam(req, "depositAmount"));
                p.setAvailableSlots(Web.intParam(req, "availableSlots")); p.setStatus(Web.param(req, "status").isEmpty() ? "Available" : Web.param(req, "status"));
                p.setStaffID(staffID);
                List<String> errors = new ArrayList<String>();
                if (p.getPackageName().isEmpty()) errors.add("Package name is required.");
                if (p.getDestination().isEmpty()) errors.add("Destination is required.");
                if (p.getPrice() <= 0) errors.add("Price must be more than 0.");
                if (p.getDepositAmount() < 0 || p.getDepositAmount() > p.getPrice()) errors.add("Deposit must be between 0 and the price.");
                if (p.getAvailableSlots() < 0) errors.add("Slots cannot be negative.");
                // package photos (optional): up to 5 JPG/PNG pictures, each maximum 5 MB
                TravelPackage before = p.getPackageID() == 0 ? null : TravelPackageDA.readPackage(p.getPackageID());
                java.util.List<String> existing = before == null ? new java.util.ArrayList<String>() : before.getImageFiles();
                java.util.List<String> keep = new java.util.ArrayList<String>();
                String[] keepParam = req.getParameterValues("keepImage");
                if (keepParam != null) for (String k : keepParam) if (existing.contains(k) && !keep.contains(k)) keep.add(k);
                java.util.List<byte[]> newData = new java.util.ArrayList<byte[]>();
                java.util.List<String> newExt = new java.util.ArrayList<String>();
                try {
                    for (Part photo : req.getParts()) {
                        if (!"packageImage".equals(photo.getName()) || photo.getSize() <= 0 || photo.getSubmittedFileName() == null || photo.getSubmittedFileName().isEmpty()) continue;
                        byte[] data = com.go4travel.util.UploadedFile.readAll(photo.getInputStream());
                        if (data.length > 5 * 1024 * 1024) errors.add("Each package photo must be 5 MB or smaller.");
                        else if (data.length > 3 && (data[0] & 0xFF) == 0xFF && (data[1] & 0xFF) == 0xD8 && (data[2] & 0xFF) == 0xFF) { newData.add(data); newExt.add(".jpg"); }
                        else if (data.length > 4 && (data[0] & 0xFF) == 0x89 && data[1] == 'P' && data[2] == 'N' && data[3] == 'G') { newData.add(data); newExt.add(".png"); }
                        else errors.add("Package photos must be JPG or PNG pictures.");
                    }
                } catch (IllegalStateException tooBig) { errors.add("Package photos are too large. Each photo must be 5 MB or smaller."); }
                if (keep.size() + newData.size() > TravelPackage.MAX_IMAGES) errors.add("A package can have at most " + TravelPackage.MAX_IMAGES + " photos.");
                java.sql.Date depChk = Web.dateParam(req, "departureDate");
                if (depChk != null && depChk.toLocalDate().isBefore(java.time.LocalDate.now())) {
                    // a past date is only accepted when it is the date already saved for this package
                    TripCalendar old = p.getPackageID() == 0 ? null : TripCalendarDA.readNextForPackage(p.getPackageID());
                    if (old == null || old.getDepartureDate() == null || !old.getDepartureDate().toLocalDate().equals(depChk.toLocalDate()))
                        errors.add("Departure date cannot be in the past.");
                }
                if (!errors.isEmpty()) {
                    Web.flash(req, "errors", errors);
                    Web.redirect(req, resp, "/TravelPackageHandler?action=manage");
                    return;
                }
                boolean isNew = p.getPackageID() == 0;
                int savedID = TravelPackageDA.savePackage(p);
                boolean removedSome = keep.size() < existing.size();
                if (!newData.isEmpty() || removedSome) {
                    try {
                        java.io.File dir = new java.io.File(com.go4travel.util.FileStore.packagesDir());
                        dir.mkdirs();
                        java.util.List<String> all = new java.util.ArrayList<String>(keep);
                        long stamp = System.currentTimeMillis();
                        for (int i = 0; i < newData.size(); i++) {
                            String fname = "pkg_" + savedID + "_" + stamp + "_" + (i + 1) + newExt.get(i);
                            java.nio.file.Files.write(new java.io.File(dir, fname).toPath(), newData.get(i));
                            all.add(fname);
                        }
                        StringBuilder csv = new StringBuilder();
                        for (String f : all) { if (csv.length() > 0) csv.append(','); csv.append(f); }
                        TravelPackageDA.setImage(savedID, csv.length() == 0 ? null : csv.toString());
                        for (String old : existing) if (!keep.contains(old)) new java.io.File(dir, com.go4travel.util.FileStore.safe(old)).delete();
                    } catch (java.sql.SQLException noColumn) {
                        Web.flash(req, "errors", java.util.Arrays.asList("The package was saved but the photos were not. Run sql/ALTER_TravelPackage_image.sql in the database first."));
                        Web.redirect(req, resp, "/TravelPackageHandler?action=manage");
                        return;
                    }
                }
                // Departure / return date -> trip calendar (like the PHP version: setting a date adds the package to the calendar)
                java.sql.Date dep = Web.dateParam(req, "departureDate"), ret = Web.dateParam(req, "returnDate");
                if (dep != null && ret != null && !ret.before(dep)) {
                    TripCalendar cur = isNew ? null : TripCalendarDA.readNextForPackage(savedID);
                    if (cur != null) TripCalendarDA.updateDates(cur.getCalendarID(), dep, ret);
                    else {
                        TripCalendar t = new TripCalendar();
                        t.setPackageID(savedID); t.setDepartureDate(dep); t.setReturnDate(ret); t.setTripStatus("Upcoming"); t.setStaffID(staffID);
                        t.setReminderDate(new java.sql.Timestamp(dep.getTime() - 7L * 86400000L));
                        TripCalendarDA.save(t);
                    }
                }
                Web.flash(req, "success", isNew ? "Package added successfully." : "Package updated successfully.");
            }
            Web.redirect(req, resp, "/TravelPackageHandler?action=manage");
        } catch (Exception e) { Web.error(req, resp, e); }
    }
}
