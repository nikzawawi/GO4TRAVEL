<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.net.URLEncoder, com.go4travel.util.Html, com.go4travel.domain.*, com.go4travel.handler.CustomerHandler.CustomerRow" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Customers";
    String staffRole = "Customer management";
    String sidebarNote = "View customers, booking history, passport alerts and refunds.";
    List<CustomerRow> rows = (List<CustomerRow>) request.getAttribute("rows");
    String search = (String) request.getAttribute("q");
    String sortKey = (String) request.getAttribute("sortKey");
    String dir = (String) request.getAttribute("dir");
    int withActive = 0, withUpcoming = 0, withUnpaid = 0;
    double totalRevenue = 0;
    for (CustomerRow r : rows) {
        if (r.activeBookings > 0) withActive++;
        if (r.upcomingTrips > 0) withUpcoming++;
        if (r.unpaidBalances > 0) withUnpaid++;
        totalRevenue += r.totalPaid;
    }
    String[][] sorts = {{"id","Newest"},{"name","Name"},{"bookings","Bookings"},{"paid","Total paid"},{"active","Active bookings"},{"upcoming","Upcoming trips"},{"unpaid","Unpaid balances"},{"last","Last booking"}};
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
  <h1>Customer Management</h1>
  <p class="sub">View customer profiles, booking history, and activity at a glance.</p>
  <div style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:10px 14px;margin-bottom:16px;font-size:13px;color:#475569;display:flex;gap:20px;flex-wrap:wrap;">
    <span>&#128203; <strong>Ongoing</strong> = trip booked, not finished yet</span>
    <span>&#9992; <strong>Upcoming</strong> = trip departs soon</span>
    <span>&#128176; <strong>Not paid</strong> = still has a balance to pay</span>
  </div>

  <div class="stat-cards">
    <div class="stat"><div class="n"><%= rows.size() %></div><div class="l">Total customers</div></div>
    <div class="stat"><div class="n"><%= withActive %></div><div class="l">Have ongoing trips</div></div>
    <div class="stat"><div class="n"><%= withUpcoming %></div><div class="l">Have upcoming trips</div></div>
    <div class="stat"><div class="n"><%= withUnpaid %></div><div class="l">Have not paid fully</div></div>
    <div class="stat"><div class="n">RM <%= String.format("%,.0f", totalRevenue) %></div><div class="l">Total collected</div></div>
  </div>

  <div class="bar">
    <form class="search" method="get" action="<%= ctx %>/CustomerHandler">
      <input type="hidden" name="action" value="list">
      <input type="hidden" name="dir" value="<%= dir.toLowerCase() %>">
      <input type="text" name="q" value="<%= Html.esc(search) %>" placeholder="Search name, email, phone, passport...">
      <select name="sort" class="sort-select" onchange="this.form.submit()">
        <% for (String[] so : sorts) { %><option value="<%= so[0] %>" <%= sortKey.equals(so[0]) ? "selected" : "" %>><%= so[1] %></option><% } %>
      </select>
      <a class="btn btn-ghost dir-btn" href="<%= ctx %>/CustomerHandler?action=list&q=<%= URLEncoder.encode(search, "UTF-8") %>&sort=<%= sortKey %>&dir=<%= dir.equals("ASC") ? "desc" : "asc" %>" title="Toggle direction">
        <%= dir.equals("ASC") ? "&uarr; Asc" : "&darr; Desc" %>
      </a>
      <button class="btn btn-primary" type="submit">Search</button>
      <% if (!search.isEmpty()) { %><a class="btn btn-ghost" href="<%= ctx %>/CustomerHandler?action=list">Clear</a><% } %>
    </form>
  </div>

  <% if (rows.isEmpty()) { %>
    <div class="empty">No customers found.</div>
  <% } else { %>
    <table>
      <thead><tr><th>#</th><th>Name</th><th>Contact</th><th>Nationality</th><th>Bookings</th><th>Total Paid</th><th>Activity</th><th>Last booking</th><th></th></tr></thead>
      <tbody>
        <% for (CustomerRow r : rows) { Customer c = r.customer; %>
          <tr>
            <td><%= c.getCustomerID() %></td>
            <td><strong><%= Html.esc(c.getName()) %></strong></td>
            <td><%= Html.esc(c.getEmail()) %><br><span style="color:#94a3b8"><%= Html.esc(c.getPhoneNo()) %></span></td>
            <td><%= Html.dash(c.getNationality()) %></td>
            <td><%= r.bookingCount %></td>
            <td>RM <%= Html.rm(r.totalPaid) %></td>
            <td>
              <div class="activity-cell">
                <% if (r.activeBookings > 0) { %><span class="act act-blue" title="Trips booked but not finished yet">&#128203; <%= r.activeBookings %> ongoing</span><% } %>
                <% if (r.upcomingTrips > 0) { %><span class="act act-green" title="Trips that will depart soon">&#9992; <%= r.upcomingTrips %> upcoming</span><% } %>
                <% if (r.unpaidBalances > 0) { %><span class="act act-amber" title="Still has a balance to pay">&#128176; <%= r.unpaidBalances %> not paid</span><% } %>
                <% if (r.activeBookings == 0 && r.upcomingTrips == 0 && r.unpaidBalances == 0) { %><span class="act-none">&#8212;</span><% } %>
              </div>
            </td>
            <td><span style="color:#64748b"><%= r.lastBooking == null ? "-" : Html.date(r.lastBooking) %></span></td>
            <td><a class="link" href="<%= ctx %>/CustomerHandler?action=detail&id=<%= c.getCustomerID() %>">View</a></td>
          </tr>
        <% } %>
      </tbody>
    </table>
  <% } %>
</main>
</body>
</html>
