<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Booking Records";
    String staffRole = "Booking records";
    String sidebarNote = "Completed and cancelled bookings, grouped by package.";
    List<Booking> all = (List<Booking>) request.getAttribute("bookings");
    String success = (String) request.getAttribute("success");

    // "Booking Records" = archive: fully settled, paid-but-trip-pending, and cancelled (same rule as settled.php)
    Map<String, List<Booking>> byPackage = new LinkedHashMap<String, List<Booking>>();
    Map<String, int[]> counts = new HashMap<String, int[]>();      // settled, pending, cancelled
    Map<String, java.util.Date> depart = new HashMap<String, java.util.Date>();
    int totFully = 0, totPartial = 0, totCancel = 0;
    for (Booking b : all) {
        boolean paid = "Paid".equals(b.getPaymentStatus()) || "Verified".equals(b.getPaymentStatus()) || b.getBalanceDue() <= 0;
        if (!("Cancelled".equals(b.getStatus()) || paid)) continue;
        String key = (b.getDestination() == null || b.getDestination().isEmpty()) ? "Other / Unknown package" : b.getDestination();
        if (!byPackage.containsKey(key)) { byPackage.put(key, new ArrayList<Booking>()); counts.put(key, new int[3]); depart.put(key, b.getDepartDate()); }
        byPackage.get(key).add(b);
        if ("Cancelled".equals(b.getStatus())) { counts.get(key)[2]++; totCancel++; }
        else if (b.isTripSent()) { counts.get(key)[0]++; totFully++; }
        else { counts.get(key)[1]++; totPartial++; }
    }
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Booking Records | Go4Travel Staff</title>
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
  h2{color:var(--primary);font-size:16px;margin:24px 0 10px;}
  .stat-cards{display:flex;gap:14px;margin-bottom:8px;flex-wrap:wrap;}
  .stat{background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 4px 14px rgba(15,23,42,.05);min-width:160px;transition:transform .12s ease,box-shadow .12s ease;}
  .stat:hover{transform:translateY(-2px);box-shadow:0 10px 24px rgba(15,23,42,.10);}
  table tbody tr{transition:background .12s ease;}
  table tbody tr:hover{background:#f8fafc;}
  .stat .n{font-size:24px;font-weight:800;color:var(--primary);}
  .stat .l{font-size:12px;color:#64748b;}
  table{width:100%;border-collapse:collapse;background:#fff;border-radius:14px;overflow:hidden;box-shadow:0 4px 16px rgba(15,23,42,.05);margin-bottom:10px;}
  th,td{padding:11px 14px;text-align:left;font-size:13px;border-bottom:1px solid #eef2f7;}
  th{background:#f8fafc;color:#475569;font-size:11px;text-transform:uppercase;letter-spacing:.04em;}
  .pill{font-size:11px;padding:3px 9px;border-radius:999px;font-weight:600;}
  .ok{background:#dcfce7;color:#166534;}
  .warn{background:#fef3c7;color:#92400e;}
  .empty{padding:30px;text-align:center;color:#94a3b8;background:#fff;border-radius:14px;}
  a.link{color:#2563eb;text-decoration:none;font-weight:600;}
  .rec-bar{display:flex;justify-content:space-between;align-items:center;gap:14px;flex-wrap:wrap;margin-bottom:16px;}
  #recSearch{flex:1;min-width:240px;max-width:420px;padding:11px 14px;border:1px solid #cbd5e1;border-radius:10px;font-size:14px;}
  .rec-legend{display:flex;gap:16px;font-size:13px;color:#64748b;}
  .rec-legend .dot{width:9px;height:9px;border-radius:50%;display:inline-block;margin-right:5px;}
  .dot-ok{background:#16a34a;} .dot-warn{background:#d97706;} .dot-cancel{background:#dc2626;}
  .pkg-group{background:#fff;border:1px solid #e2e8f0;border-radius:14px;margin-bottom:14px;overflow:hidden;box-shadow:0 1px 3px rgba(15,23,42,.05);}
  .pkg-summary{list-style:none;cursor:pointer;display:flex;justify-content:space-between;align-items:center;gap:12px;padding:16px 18px;flex-wrap:wrap;}
  .pkg-summary::-webkit-details-marker{display:none;}
  .pkg-name{font-size:16px;font-weight:800;color:var(--primary);display:flex;align-items:center;gap:8px;flex-wrap:wrap;}
  .pkg-date{font-size:12px;font-weight:600;color:#94a3b8;background:#f1f5f9;padding:2px 9px;border-radius:999px;}
  .pkg-counts{display:flex;gap:6px;flex-wrap:wrap;}
  .chip{font-size:12px;font-weight:700;padding:3px 10px;border-radius:999px;}
  .chip-ok{background:#dcfce7;color:#166534;} .chip-warn{background:#fef3c7;color:#92400e;} .chip-cancel{background:#fee2e2;color:#b91c1c;}
  .rec-table{margin:0;border-radius:0;box-shadow:none;}
  .rec-table thead th{background:#f8fafc;}
  .pkg-group[open] .pkg-summary{border-bottom:1px solid #f1f5f9;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <h1>Booking Records</h1>
  <p class="sub">Completed and cancelled bookings, grouped by package. Active bookings stay in the Bookings page.</p>
  <% if (success != null) { %><div class="empty" style="background:#dcfce7;color:#166534;margin-bottom:12px"><%= Html.esc(success) %></div><% } %>

  <div class="stat-cards">
    <div class="stat"><div class="n"><%= byPackage.size() %></div><div class="l">Packages with records</div></div>
    <div class="stat"><div class="n"><%= totFully %></div><div class="l">Fully settled</div></div>
    <div class="stat"><div class="n"><%= totPartial %></div><div class="l">Paid, trip pending</div></div>
    <div class="stat"><div class="n"><%= totCancel %></div><div class="l">Cancelled</div></div>
  </div>

  <div class="rec-bar">
    <input type="search" id="recSearch" placeholder="Search customer or package...">
    <div class="rec-legend">
      <span><i class="dot dot-ok"></i> Settled</span>
      <span><i class="dot dot-warn"></i> Trip pending</span>
      <span><i class="dot dot-cancel"></i> Cancelled</span>
    </div>
  </div>

  <% if (byPackage.isEmpty()) { %>
    <div class="empty">No booking records yet.</div>
  <% } else { for (Map.Entry<String, List<Booking>> g : byPackage.entrySet()) { int[] c = counts.get(g.getKey()); %>
    <details class="pkg-group" open>
      <summary class="pkg-summary" data-pkg="<%= Html.esc(g.getKey().toLowerCase()) %>">
        <div class="pkg-name">
          &#9992; <%= Html.esc(g.getKey()) %>
          <% if (depart.get(g.getKey()) != null) { %><span class="pkg-date"><%= Html.date(depart.get(g.getKey())) %></span><% } %>
        </div>
        <div class="pkg-counts">
          <% if (c[0] > 0) { %><span class="chip chip-ok"><%= c[0] %> settled</span><% } %>
          <% if (c[1] > 0) { %><span class="chip chip-warn"><%= c[1] %> pending</span><% } %>
          <% if (c[2] > 0) { %><span class="chip chip-cancel"><%= c[2] %> cancelled</span><% } %>
        </div>
      </summary>
      <table class="rec-table">
        <thead><tr><th>#</th><th>Customer</th><th>Pax</th><th>Total</th><th>Status</th><th>Details</th></tr></thead>
        <tbody>
          <% for (Booking r : g.getValue()) {
               boolean cancelled = "Cancelled".equals(r.getStatus());
               String badge = cancelled ? "<span class=\"pill\" style=\"background:#fee2e2;color:#b91c1c\">Cancelled</span>"
                            : (r.isTripSent() ? "<span class=\"pill ok\">Settled</span>" : "<span class=\"pill warn\">Trip pending</span>"); %>
          <tr class="rec-row" data-name="<%= Html.esc((r.getCustomerName() + " " + g.getKey()).toLowerCase()) %>">
            <td><%= r.getBookingID() %></td>
            <td><strong><%= Html.esc(r.getCustomerName()) %></strong></td>
            <td><%= r.getTotalPax() %></td>
            <td>RM <%= Html.rm(r.getTotalAmount()) %></td>
            <td>
              <%= badge %>
              <% if (cancelled) { String rs = r.getRefundStatus() == null ? "" : r.getRefundStatus(); %>
                <div style="font-size:11px;margin-top:3px;color:#64748b"><%= rs.isEmpty() ? "No refund" : Html.esc(rs) %><%= (r.getRefundAmount() > 0 && !rs.isEmpty()) ? " RM " + Html.rm(r.getRefundAmount()) : "" %></div>
              <% } %>
            </td>
            <td>
              <a class="link" href="<%= ctx %>/BookingHandler?action=travelers&booking=<%= r.getBookingID() %>" target="_blank">View / Print Travelers</a>
              <% if (!cancelled) { %><br><a class="link" href="<%= ctx %>/BookingHandler?action=trip&booking=<%= r.getBookingID() %>">Edit trip details</a><% } %>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </details>
  <% } } %>

  <script>
    (function(){
      const box=document.getElementById('recSearch');
      if(!box) return;
      box.addEventListener('input',function(){
        const q=this.value.trim().toLowerCase();
        document.querySelectorAll('.pkg-group').forEach(function(group){
          let anyVisible=false;
          group.querySelectorAll('.rec-row').forEach(function(row){
            const match=row.dataset.name.includes(q);
            row.style.display=match?'':'none';
            if(match) anyVisible=true;
          });
          const pkgMatch=group.querySelector('.pkg-summary').dataset.pkg.includes(q);
          group.style.display=(anyVisible||pkgMatch||q==='')?'':'none';
          if(q!=='') group.open=true;
        });
      });
    })();
  </script>
</main>
</body>
</html>
