package com.go4travel.handler;

import com.go4travel.da.BookingDA;
import com.go4travel.domain.Booking;
import com.go4travel.util.FileStore;
import com.go4travel.util.Web;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Serves uploaded receipts (proof_...), traveler documents (doc_...) and package photos (pkg_...) from the upload folder. /files/proof_<bookingID>_<time>.ext - staff: any; customer: own bookings only. */
@WebServlet(name = "FileHandler", urlPatterns = {"/files/*"})
public class FileHandler extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String info = req.getPathInfo();
        if (info == null || info.length() < 2) { resp.sendError(404); return; }
        String name = info.substring(1);
        boolean isDoc = name.startsWith("doc_");
        boolean isPkg = name.startsWith("pkg_");
        if (!name.equals(FileStore.safe(name)) || !(isDoc || isPkg || name.startsWith("proof_"))) { resp.sendError(404); return; }
        if (isPkg) {                                           // package photos are public (every customer sees them)
            File pf = new File(FileStore.packagesDir(), name);
            if (!pf.isFile()) { resp.sendError(404); return; }
            String pt = getServletContext().getMimeType(name);
            resp.setContentType(pt == null ? "application/octet-stream" : pt);
            resp.setHeader("Cache-Control", "public, max-age=86400");
            resp.setContentLength((int) pf.length());
            Files.copy(pf.toPath(), resp.getOutputStream());
            return;
        }
        if (Web.staffID(req) == 0) {
            int cid = Web.customerID(req);
            try {
                String[] seg = name.split("_");
                if (cid == 0 || seg.length < 3) { resp.sendError(403); return; }
                if (isDoc) {                                   // doc_<ic|pp|ph>_<customerID>_<time>.jpg : only the customer who uploaded it
                    if (Integer.parseInt(seg[2]) != cid) { resp.sendError(403); return; }
                } else {                                       // proof_<bookingID>_<time>.ext : only the owner of the booking
                    Booking b = BookingDA.readBooking(Integer.parseInt(seg[1]));
                    if (b == null || b.getCustomerID() != cid) { resp.sendError(403); return; }
                }
            } catch (Exception e) { resp.sendError(403); return; }
        }
        File f = new File(isDoc ? FileStore.docsDir() : FileStore.proofsDir(), name);
        if (!f.isFile()) { resp.sendError(404); return; }
        String type = getServletContext().getMimeType(name);
        resp.setContentType(type == null ? "application/octet-stream" : type);
        resp.setContentLength((int) f.length());
        Files.copy(f.toPath(), resp.getOutputStream());
    }
}
