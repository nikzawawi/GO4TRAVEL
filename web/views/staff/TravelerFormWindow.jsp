<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%!
    static String row2(String label, String val) {
        return "<div class=\"cell\"><span class=\"lbl\">" + com.go4travel.util.Html.esc(label) + "</span><span class=\"val\">"
             + (val != null && !val.isEmpty() ? com.go4travel.util.Html.esc(val) : "&mdash;") + "</span></div>";
    }
%>
<%
    String ctx = request.getContextPath();
    Booking booking = (Booking) request.getAttribute("booking");
    Customer cu = (Customer) request.getAttribute("customer");
    List<Traveler> travelers = (List<Traveler>) request.getAttribute("travelers");
    int bookingId = booking == null ? Web_id(request) : booking.getBookingID();
%>
<%!
    static int Web_id(javax.servlet.http.HttpServletRequest r) { try { return Integer.parseInt(r.getParameter("booking")); } catch (Exception e) { return 0; } }
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Traveler Form - Booking #<%= bookingId %></title>
<style>

  *{box-sizing:border-box;margin:0;padding:0;font-family:'Segoe UI',system-ui,sans-serif;}
  body{background:#eef1f5;color:#1a202c;padding:24px;}
  .toolbar{max-width:820px;margin:0 auto 16px;display:flex;gap:10px;justify-content:flex-end;}
  .btn{padding:9px 16px;border-radius:8px;font-size:14px;font-weight:600;cursor:pointer;border:none;text-decoration:none;display:inline-flex;align-items:center;gap:6px;}
  .btn-print{background:#002340;color:#fff;}
  .btn-back{background:#fff;color:#475569;border:1px solid #cbd5e1;}
  .sheet{max-width:820px;margin:0 auto;background:#fff;padding:40px 44px;box-shadow:0 6px 24px rgba(15,23,42,.08);}
  .head{text-align:center;border-bottom:3px double #002340;padding-bottom:14px;margin-bottom:8px;}
  .head .logo{font-size:26px;font-weight:800;color:#C9962C;letter-spacing:1px;}
  .head h1{font-size:18px;color:#002340;margin-top:4px;}
  .head p{font-size:11px;color:#475569;margin-top:3px;line-height:1.5;}
  .meta{display:flex;justify-content:space-between;font-size:12px;color:#475569;margin:14px 0 4px;}
  .trav{border:1px solid #cbd5e1;border-radius:8px;padding:0;margin:18px 0;overflow:hidden;page-break-inside:avoid;}
  .trav h3{background:#002340;color:#fff;font-size:14px;padding:9px 14px;}
  .grid{display:grid;grid-template-columns:1fr 1fr;}
  .cell{display:flex;flex-direction:column;padding:8px 14px;border-bottom:1px solid #eef2f7;border-right:1px solid #eef2f7;}
  .cell .lbl{font-size:10px;text-transform:uppercase;letter-spacing:.04em;color:#94a3b8;}
  .cell .val{font-size:13px;color:#1a202c;font-weight:500;margin-top:2px;min-height:18px;}
  .section-label{background:#f8fafc;font-size:11px;font-weight:700;color:#002340;padding:7px 14px;border-bottom:1px solid #eef2f7;text-transform:uppercase;letter-spacing:.05em;}
  .full{grid-column:1 / -1;}
  .empty{max-width:820px;margin:0 auto;background:#fff;padding:40px;text-align:center;color:#94a3b8;border-radius:8px;}
  @media print {
    body{background:#fff;padding:0;}
    .toolbar{display:none;}
    .sheet{box-shadow:none;max-width:none;padding:18px;}
  }

</style>
</head>
<body>
  <div class="toolbar">
    <a href="<%= ctx %>/BookingHandler?action=records" class="btn btn-back" onclick="return goBack(this)">&larr; Back</a>
    <button class="btn btn-print" onclick="window.print()">&#128424; Print Form</button>
  </div>

<% if (booking == null) { %>
  <div class="empty">Booking not found.</div>
<% } else { %>
  <div class="sheet">
    <div class="head">
      <div class="logo">al-alamiyyah</div>
      <h1>AL ALAMIYYAH TRAVEL &amp; TOURS SDN BHD</h1>
      <p>F-53, 1st Floor, Fiesta @ Axis Pandan, Jalan Cempaka, Taman Cempaka, 68000 Ampang, Selangor Darul Ehsan.<br>
         Tel: +6018-3813938 (Hj Ghani) / 014-7467437 (Pn Nadia) &nbsp;&middot;&nbsp; Email: alamiyyahtravel@gmail.com</p>
    </div>

    <div class="meta">
      <span><strong>Booking #:</strong> <%= booking.getBookingID() %> &nbsp;|&nbsp; <strong>Package:</strong> <%= Html.esc(booking.getDestination()) %></span>
      <span><strong>Date:</strong> <%= Html.date(booking.getBookingDate()) %></span>
    </div>
    <div class="meta">
      <span><strong>Booked by:</strong> <%= Html.esc(cu == null ? booking.getCustomerName() : cu.getName()) %></span>
      <span><strong>Total pax:</strong> <%= booking.getTotalPax() %></span>
    </div>

    <% for (int idx = 0; idx < travelers.size(); idx++) { Traveler t = travelers.get(idx);
         String[][] imgs = {{"Passport-size Photo", t.getPhotoImageFile()}, {"IC Document", t.getIcImageFile()}, {"Passport Document", t.getPassportImageFile()}};
         boolean hasImg = false; for (String[] im : imgs) if (im[1] != null && !im[1].isEmpty()) hasImg = true; %>
      <div class="trav">
        <h3>Traveler <%= idx + 1 %> &mdash; <%= Html.esc(t.getFullName()) %></h3>
        <div class="grid">
          <%= row2("Full Name", t.getFullName()) %>
          <%= row2("Nationality", t.getNationality()) %>
          <%= row2("Father Name", t.getFatherName()) %>
          <%= row2("Mother Name", t.getMotherName()) %>
          <%= row2("Grandfather Name", t.getGrandfatherName()) %>
          <%= row2("Family Name", t.getFamilyName()) %>
          <%= row2("IC No.", t.getIcNo()) %>
          <%= row2("Passport No.", t.getPassportNo()) %>
          <%= row2("Date of Birth", t.getDateOfBirth() == null ? "" : Html.iso(t.getDateOfBirth())) %>
          <%= row2("Gender", t.getGender()) %>
          <%= row2("Passport Issue Date", t.getPassportIssueDate() == null ? "" : Html.iso(t.getPassportIssueDate())) %>
          <%= row2("Passport Expiry Date", t.getPassportExpiryDate() == null ? "" : Html.iso(t.getPassportExpiryDate())) %>
          <%= row2("Religion", t.getReligion()) %>
          <%= row2("Marital Status", t.getMaritalStatus()) %>
          <%= row2("Place of Birth", t.getPlaceOfBirth()) %>
          <%= row2("Occupation", t.getOccupation()) %>
          <%= row2("Email", t.getEmail()) %>
          <%= row2("Phone", t.getPhoneNo()) %>
          <div class="cell full"><span class="lbl">Address</span><span class="val"><%= t.getAddress() != null && !t.getAddress().isEmpty() ? Html.esc(t.getAddress()) : "&mdash;" %></span></div>
        </div>
        <div class="section-label">Next of Kin</div>
        <div class="grid">
          <%= row2("Next-of-kin Name", t.getKinName()) %>
          <%= row2("Relationship", t.getKinRelationship()) %>
          <%= row2("Next-of-kin IC", t.getKinICNo()) %>
          <%= row2("Next-of-kin Phone", t.getKinPhoneNo()) %>
          <div class="cell full"><span class="lbl">Next-of-kin Address</span><span class="val"><%= t.getKinAddress() != null && !t.getKinAddress().isEmpty() ? Html.esc(t.getKinAddress()) : "&mdash;" %></span></div>
        </div>
        <% if (hasImg) { %>
        <div class="section-label">Documents</div>
        <div style="display:flex;gap:14px;flex-wrap:wrap;padding:12px 14px;">
          <% for (String[] im : imgs) { if (im[1] == null || im[1].isEmpty()) continue; %>
            <div style="text-align:center;">
              <p style="font-size:10px;color:#94a3b8;margin-bottom:4px;text-transform:uppercase;"><%= im[0] %></p>
              <a href="<%= ctx %>/files/<%= Html.esc(im[1]) %>" target="_blank"><img src="<%= ctx %>/files/<%= Html.esc(im[1]) %>" alt="<%= im[0] %>" style="width:120px;height:120px;object-fit:cover;border:1px solid #cbd5e1;border-radius:8px;"></a>
            </div>
          <% } %>
        </div>
        <% } %>
      </div>
    <% } %>

    <% if (travelers.isEmpty()) { %>
      <p style="text-align:center;color:#94a3b8;padding:20px">No traveler records for this booking.</p>
    <% } %>
  </div>
<% } %>
<script>
// This page opens in a new tab, so there is no history to go back to: close the tab (or go to the booking records page).
function goBack(link){
  if (history.length > 1) { history.back(); return false; }
  window.close();
  setTimeout(function(){ window.location.href = link.href; }, 300);
  return false;
}
</script>
</body>
</html>
