<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Customers";
    String staffRole = "Customer management";
    String sidebarNote = "View customers, booking history, passport alerts and refunds.";
    Customer detail = (Customer) request.getAttribute("customer");
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    String success = (String) request.getAttribute("success");
    boolean soon = detail.getPassportExpiryDate() != null
        && detail.getPassportExpiryDate().getTime() < System.currentTimeMillis() + 183L * 86400000L
        && detail.getPassportExpiryDate().getTime() > System.currentTimeMillis() - 86400000L;
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Customers | Go4Travel Staff</title>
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
  main{flex:1;padding:32px;max-width:1150px;}
  h1{color:var(--primary);font-size:24px;margin-bottom:4px;}
  .sub{color:#64748b;font-size:14px;margin-bottom:20px;}
  .alert{background:#dcfce7;color:#166534;padding:10px 14px;border-radius:9px;font-size:14px;margin-bottom:16px;}
  .bar{display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-bottom:18px;}
  .search{display:flex;gap:8px;}
  .search input{padding:10px 14px;border:1px solid #cbd5e1;border-radius:9px;font-size:14px;width:280px;}
  .btn{padding:9px 16px;border-radius:9px;border:none;font-weight:600;font-size:14px;cursor:pointer;text-decoration:none;display:inline-flex;align-items:center;gap:6px;}
  .btn-primary{background:var(--primary);color:#fff;}
  .btn-ghost{background:#fff;color:#475569;border:1px solid #cbd5e1;}
  .stat-cards{display:flex;gap:14px;margin-bottom:18px;flex-wrap:wrap;}
  .stat{background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 4px 14px rgba(15,23,42,.05);min-width:150px;}
  .sort-select{padding:9px 12px;border:1px solid #cbd5e1;border-radius:9px;background:#fff;color:#334155;font-size:14px;cursor:pointer;}
  .dir-btn{display:inline-flex;align-items:center;white-space:nowrap;font-weight:600;}
  .stat .n{font-size:24px;font-weight:800;color:var(--primary);}
  .stat .l{color:#64748b;font-size:13px;margin-top:2px;}
  .stat{transition:transform .12s ease,box-shadow .12s ease;}
  .stat:hover{transform:translateY(-2px);box-shadow:0 10px 24px rgba(15,23,42,.10);}
  table tbody tr{transition:background .12s ease;}
  table tbody tr:hover{background:#f8fafc;}
  .stat .n{font-size:24px;font-weight:800;color:var(--primary);}
  .stat .l{font-size:12px;color:#64748b;}
  table{width:100%;border-collapse:collapse;background:#fff;border-radius:14px;overflow:hidden;box-shadow:0 4px 16px rgba(15,23,42,.05);}
  th,td{padding:12px 14px;text-align:left;font-size:13px;border-bottom:1px solid #eef2f7;}
  th{background:#f8fafc;color:#475569;font-size:11px;text-transform:uppercase;letter-spacing:.04em;}
  .pill{font-size:11px;padding:3px 9px;border-radius:999px;font-weight:600;}
  .pill-warn{background:#fef3c7;color:#92400e;}
  .activity-cell{display:flex;flex-direction:column;gap:4px;align-items:flex-start;}
  .act{display:inline-flex;align-items:center;gap:5px;font-size:12px;font-weight:600;padding:3px 9px;border-radius:7px;white-space:nowrap;line-height:1.3;}
  .act-blue{background:#eff6ff;color:#1d4ed8;}
  .act-green{background:#ecfdf5;color:#047857;}
  .act-amber{background:#fffbeb;color:#b45309;}
  .act-none{color:#cbd5e1;font-size:14px;}
  .pill-info{background:#dbeafe;color:#1e40af;}
  .pill-ok{background:#dcfce7;color:#166534;}
  .pill-ok{background:#dcfce7;color:#166534;}
  .pill-info{background:#dbeafe;color:#1e40af;}
  .pill-danger{background:#fee2e2;color:#b91c1c;}
  .card{background:#fff;border-radius:14px;padding:22px;box-shadow:0 4px 16px rgba(15,23,42,.05);margin-bottom:18px;}
  .card h2{font-size:15px;color:var(--primary);margin-bottom:14px;}
  .grid2{display:grid;grid-template-columns:1fr 1fr;gap:10px 24px;}
  .kv{display:flex;flex-direction:column;padding:6px 0;border-bottom:1px solid #f1f5f9;}
  .kv .k{font-size:11px;color:#94a3b8;text-transform:uppercase;}
  .kv .v{font-size:14px;color:#1a202c;font-weight:500;}
  .empty{padding:36px;text-align:center;color:#94a3b8;}
  a.link{color:#2563eb;text-decoration:none;font-weight:600;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
<% if (success != null) { %><div class="alert"><%= Html.esc(success) %></div><% } %>

  <div class="bar">
    <div>
      <h1><%= Html.esc(detail.getName()) %></h1>
      <p class="sub">Customer #<%= detail.getCustomerID() %></p>
    </div>
    <a class="btn btn-ghost" href="<%= ctx %>/CustomerHandler?action=list">&larr; Back to all customers</a>
  </div>

  <div class="card">
    <h2>Profile</h2>
    <div class="grid2">
      <div class="kv"><span class="k">Email</span><span class="v"><%= Html.esc(detail.getEmail()) %></span></div>
      <div class="kv"><span class="k">Phone</span><span class="v"><%= Html.dash(detail.getPhoneNo()) %></span></div>
      <div class="kv"><span class="k">Nationality</span><span class="v"><%= Html.dash(detail.getNationality()) %></span></div>
      <div class="kv"><span class="k">Date of Birth</span><span class="v"><%= Html.date(detail.getDateOfBirth()) %></span></div>
      <div class="kv"><span class="k">Passport No.</span><span class="v"><%= Html.dash(detail.getPassportNo()) %></span></div>
      <div class="kv"><span class="k">Passport Expiry</span><span class="v">
        <%= Html.date(detail.getPassportExpiryDate()) %>
        <% if (soon) { %><span class="pill pill-warn">Expiring soon</span><% } %>
      </span></div>
    </div>
  </div>

  <div class="card">
    <h2>Bank Details (for refunds)</h2>
    <div class="grid2">
      <div class="kv"><span class="k">Bank</span><span class="v"><%= Html.dash(detail.getBankName()) %></span></div>
      <div class="kv"><span class="k">Account Name</span><span class="v"><%= Html.dash(detail.getAccountName()) %></span></div>
      <div class="kv"><span class="k">Account No.</span><span class="v"><%= Html.dash(detail.getAccountNo()) %></span></div>
    </div>
  </div>

  <div class="card">
    <h2>Booking History (<%= bookings.size() %>)</h2>
    <% if (bookings.isEmpty()) { %>
      <div class="empty">No bookings.</div>
    <% } else { %>
      <table>
        <thead><tr><th>#</th><th>Package</th><th>Date</th><th>Pax</th><th>Total</th><th>Paid</th><th>Balance</th><th>Status</th><th>Refund</th><th>Travelers</th></tr></thead>
        <tbody>
          <% for (Booking b : bookings) { %>
            <tr>
              <td><a class="link" href="<%= ctx %>/BookingHandler?action=travelers&booking=<%= b.getBookingID() %>" target="_blank"><%= b.getBookingID() %></a></td>
              <td><%= Html.esc(b.getDestination()) %></td>
              <td><%= Html.date(b.getBookingDate()) %></td>
              <td><%= b.getTotalPax() %></td>
              <td>RM <%= Html.rm(b.getTotalAmount()) %></td>
              <td>RM <%= Html.rm(b.getAmountPaid()) %></td>
              <td>RM <%= Html.rm(b.getBalanceDue()) %></td>
              <td><span class="pill pill-info"><%= Html.esc(b.getStatus()) %></span></td>
              <td>
                <% if ("Refund Pending".equals(b.getRefundStatus())) { %>
                  <form method="post" action="<%= ctx %>/BookingHandler" onsubmit="return confirm('Mark this refund as completed?')">
                    <input type="hidden" name="action" value="refundDone">
                    <input type="hidden" name="bookingID" value="<%= b.getBookingID() %>">
                    <input type="hidden" name="back" value="customer">
                    <input type="hidden" name="customerID" value="<%= detail.getCustomerID() %>">
                    <span class="pill pill-danger">Refund Pending RM <%= Html.rm(b.getRefundAmount()) %></span>
                    <button class="btn btn-primary" style="font-size:11px;padding:4px 9px;margin-top:5px" type="submit">Mark Refunded</button>
                  </form>
                <% } else if ("Refunded".equals(b.getRefundStatus())) { %>
                  <span class="pill pill-ok">Refunded</span>
                <% } else { %>-<% } %>
              </td>
              <td><a class="link" href="<%= ctx %>/BookingHandler?action=travelers&booking=<%= b.getBookingID() %>" target="_blank">View / Print &rarr;</a></td>
            </tr>
          <% } %>
        </tbody>
      </table>
    <% } %>
  </div>
</main>
</body>
</html>
