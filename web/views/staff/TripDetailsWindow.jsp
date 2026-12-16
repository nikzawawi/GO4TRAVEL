<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Booking Records";
    String staffRole = "Trip details";
    String sidebarNote = "Add flight, room and itinerary info for a booking.";
    Booking bk = (Booking) request.getAttribute("booking");
    String notes = (String) request.getAttribute("notes");
    String success = (String) request.getAttribute("success");
    String error = (String) request.getAttribute("error");
    boolean canSend = bk != null && bk.isPaidInFull();
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Trip Details | Go4Travel Staff</title>
<style>

  :root{--primary:#002340;--accent:#F8B129;--bg:#F4F6F9;}
  *{box-sizing:border-box;margin:0;padding:0;font-family:system-ui,-apple-system,sans-serif;}
  body{background:var(--bg);color:#1A202C;display:flex;min-height:100vh;}
  .sidebar{width:240px;background:var(--primary);color:#fff;padding:24px 16px;position:sticky;top:0;height:100vh;align-self:flex-start;overflow-y:auto;flex-shrink:0;}
  .brand{display:flex;align-items:center;gap:10px;font-weight:700;font-size:18px;margin-bottom:24px;}
  .brand-box{width:34px;height:34px;background:rgba(255,255,255,.12);border-radius:9px;display:flex;align-items:center;justify-content:center;}
  .staff-panel{background:rgba(255,255,255,.06);border-radius:12px;padding:14px;margin-bottom:18px;}
  .staff-panel .role{font-size:12px;color:#cbd5e1;margin-top:4px;}
  .nav-list{display:flex;flex-direction:column;gap:4px;}
  .nav-item{color:#cbd5e1;text-decoration:none;padding:10px 12px;border-radius:9px;font-size:14px;}
  .nav-item:hover,.nav-item.active{background:rgba(255,255,255,.12);color:#fff;}
  .sidebar-note{font-size:11px;color:#94a3b8;margin-top:18px;line-height:1.5;}
  main{flex:1;padding:32px;max-width:760px;}
  h1{color:var(--primary);font-size:23px;margin-bottom:4px;}
  .sub{color:#64748b;font-size:14px;margin-bottom:20px;}
  .alert{background:#dcfce7;color:#166534;padding:11px 15px;border-radius:9px;font-size:14px;margin-bottom:16px;}
  .card{background:#fff;border-radius:14px;padding:22px;box-shadow:0 4px 16px rgba(15,23,42,.05);margin-bottom:18px;}
  .card h2{font-size:15px;color:var(--primary);margin-bottom:14px;}
  label{display:block;font-size:13px;font-weight:600;color:var(--primary);margin:12px 0 5px;}
  input,textarea{width:100%;padding:10px 12px;border:1px solid #e2e8f0;border-radius:9px;font-size:14px;}
  .row{display:flex;gap:16px;}
  .row>div{flex:1;}
  .btn{margin-top:16px;background:var(--primary);color:#fff;border:none;padding:12px 20px;border-radius:9px;font-size:14px;font-weight:600;cursor:pointer;}
  .btn-back{background:#fff;color:#475569;border:1px solid #cbd5e1;text-decoration:none;padding:9px 16px;border-radius:9px;font-size:14px;display:inline-block;margin-bottom:16px;}
  .empty{padding:36px;text-align:center;color:#94a3b8;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <a class="btn-back" href="<%= ctx %>/PendingPaymentHandler">&larr; Back to bookings</a>
  <% if (success != null) { %><div class="alert"><%= Html.esc(success) %></div><% } %>
  <% if (error != null) { %><div class="alert" style="background:#fee2e2;color:#991b1b"><%= Html.esc(error) %></div><% } %>

  <% if (bk == null) { %>
    <div class="empty">Booking not found.</div>
  <% } else { %>
    <h1>Trip Details &mdash; Booking #<%= bk.getBookingID() %></h1>
    <p class="sub"><%= Html.esc(bk.getDestination()) %> &middot; <%= Html.esc(bk.getCustomerName()) %> &middot; <%= bk.getTotalPax() %> pax</p>

    <form method="post" action="<%= ctx %>/BookingHandler">
      <input type="hidden" name="action" value="saveTrip">
      <input type="hidden" name="bookingID" value="<%= bk.getBookingID() %>">
      <div class="card">
        <h2>Flight</h2>
        <label>Flight PNR / Booking Reference <span style="color:#dc2626">*</span></label>
        <input type="text" id="f_flightPNR" name="flightPNR" value="<%= Html.esc(bk.getFlightPNR()) %>" placeholder="e.g. MH-ABC123">
      </div>

      <div class="card">
        <h2>Accommodation &amp; Transport</h2>
        <div class="row">
          <div>
            <label>Hotel Room No. <span style="color:#dc2626">*</span></label>
            <input type="text" id="f_hotelRoomNo" name="hotelRoomNo" value="<%= Html.esc(bk.getHotelRoomNo()) %>" placeholder="e.g. 1204">
          </div>
          <div>
            <label>Bus No.</label>
            <input type="text" id="f_busNo" name="busNo" value="<%= Html.esc(bk.getBusNo()) %>" placeholder="e.g. Bus 2">
          </div>
        </div>
      </div>

      <div class="card">
        <h2>Itinerary / Notes for Customer</h2>
        <label>Trip note / itinerary (visible to the customer) <span style="color:#dc2626">*</span></label>
        <textarea id="f_tripNote" name="notes" rows="5" placeholder="Day-by-day itinerary, meeting point, reminders, etc."><%= Html.esc(notes) %></textarea>
        <p style="font-size:12px;color:#94a3b8;margin-top:6px">These notes are kept per package, so every customer on <%= Html.esc(bk.getDestination()) %> sees the same notes.</p>
      </div>

      <div class="card" style="display:flex;align-items:center;justify-content:space-between;gap:10px">
        <div>
          <strong>Status:</strong>
          <% if (bk.isTripSent()) { %>
            <span style="background:#dcfce7;color:#166534;padding:3px 10px;border-radius:999px;font-size:12px;font-weight:700">Sent &amp; settled</span>
          <% } else { %>
            <span style="background:#fef3c7;color:#92400e;padding:3px 10px;border-radius:999px;font-size:12px;font-weight:700">Not sent yet</span>
          <% } %>
        </div>
        <span style="font-size:12px;color:#94a3b8">Save a draft anytime. "Send" notifies the customer &amp; settles this booking.</span>
      </div>

      <input type="hidden" name="mode" id="modeField" value="draft">
      <% if (!canSend) { %>
        <div style="background:#fef3c7;color:#92400e;border:1px solid #fde68a;border-radius:8px;padding:10px 12px;font-size:13px;margin-bottom:10px">
          &#9888; You can save a draft now, but trip details can only be <strong>sent</strong> after the customer has paid <strong>in full</strong> (no outstanding balance).
        </div>
      <% } %>
      <div style="display:flex;gap:12px;flex-wrap:wrap">
        <button class="btn" style="background:#fff;color:var(--primary);border:1px solid #cbd5e1" type="submit" onclick="document.getElementById('modeField').value='draft'">Save Draft (don't notify)</button>
        <% if (canSend) { %>
          <button class="btn" type="submit" onclick="return confirmSend()">Send to Customer &amp; Settle</button>
        <% } else { %>
          <button class="btn" type="button" style="opacity:.5;cursor:not-allowed" disabled title="Customer must settle payment first">Send to Customer &amp; Settle</button>
        <% } %>
      </div>
    </form>
    <script>
      function confirmSend(){
        var miss = [];
        var pnr = (document.getElementById('f_flightPNR').value || '').trim();
        var room = (document.getElementById('f_hotelRoomNo').value || '').trim();
        var note = (document.getElementById('f_tripNote').value || '').trim();
        if (!pnr) miss.push('Flight PNR');
        if (!room) miss.push('Hotel room number');
        if (!note) miss.push('Itinerary / notes');
        if (miss.length) {
          alert('Please complete the following before sending:\n\n• ' + miss.join('\n• '));
          return false;
        }
        document.getElementById('modeField').value = 'send';
        return confirm('Send these trip details to the customer?\n\nThe customer will be notified and this booking will be marked as settled. You can still edit and re-send later.');
      }
    </script>
  <% } %>
</main>
</body>
</html>
