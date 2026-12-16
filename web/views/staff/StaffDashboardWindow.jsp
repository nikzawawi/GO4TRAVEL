<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.net.URLEncoder, java.text.SimpleDateFormat, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Dashboard";
    String staffRole = "Overview";
    String sidebarNote = "Your daily snapshot: bookings, revenue and feedback.";
    List<Booking> recent = (List<Booking>) request.getAttribute("recent");
    List<Booking> upcoming = (List<Booking>) request.getAttribute("upcoming");
    List<Notification> notiList = (List<Notification>) request.getAttribute("notiList");
    int unreadNoti = (Integer) request.getAttribute("unreadStaff");
    int fbTotal = (Integer) request.getAttribute("fbTotal");
    double fbAvg = (Double) request.getAttribute("fbAvg");
    SimpleDateFormat notiFmt = new SimpleDateFormat("dd MMM yyyy, h:mm a");
    String success = (String) request.getAttribute("success");
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Dashboard | Go4Travel Staff</title>
<style>

  *{box-sizing:border-box;margin:0;padding:0;}
  body{font-family:'Segoe UI',system-ui,sans-serif;background:#f1f5f9;color:#0f172a;}
  .app-shell{display:flex;min-height:100vh;}
  /* sidebar styles (shared look) */
  .sidebar{width:250px;background:#0f172a;color:#e2e8f0;padding:24px 18px;display:flex;flex-direction:column;gap:18px;flex-shrink:0;position:sticky;top:0;height:100vh;align-self:flex-start;overflow-y:auto;}
  .brand{display:flex;align-items:center;gap:10px;font-weight:700;font-size:18px;color:#fff;}
  .brand-box{width:34px;height:34px;background:#1d4ed8;border-radius:9px;display:flex;align-items:center;justify-content:center;}
  .staff-panel strong{color:#fff;}
  .staff-panel .role{color:#94a3b8;font-size:13px;margin-top:2px;}
  .nav-list{display:flex;flex-direction:column;gap:4px;margin-top:8px;}
  .nav-item{color:#cbd5e1;text-decoration:none;padding:10px 12px;border-radius:9px;font-size:14px;}
  .nav-item:hover,.nav-item.active{background:#1e293b;color:#fff;}
  .sidebar-note{color:#64748b;font-size:12px;margin-top:auto;}
  main{flex:1;padding:32px 36px;}
  h1{font-size:24px;margin-bottom:4px;}
  .sub{color:#64748b;margin-bottom:22px;}
  .grid{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:14px;}
  .kpi{background:#fff;border-radius:16px;padding:18px 20px;box-shadow:0 1px 3px rgba(15,23,42,.06);}
  .kpi .n{font-size:28px;font-weight:800;}
  .kpi .l{color:#64748b;font-size:13px;margin-top:2px;}
  .kpi.accent{background:linear-gradient(135deg,#1d4ed8,#2563eb);color:#fff;}
  .kpi.accent .l{color:#dbeafe;}
  .kpi.warn{background:linear-gradient(135deg,#b45309,#d97706);color:#fff;}
  .kpi.warn .l{color:#fef3c7;}
  .cols{display:grid;grid-template-columns:1.4fr 1fr;gap:16px;margin-top:8px;}
  .card{background:#fff;border-radius:16px;padding:20px;box-shadow:0 1px 3px rgba(15,23,42,.06);}
  .card h2{font-size:16px;margin-bottom:12px;}
  table{width:100%;border-collapse:collapse;font-size:14px;}
  th,td{text-align:left;padding:9px 8px;border-bottom:1px solid #f1f5f9;}
  th{color:#94a3b8;font-weight:600;font-size:12px;text-transform:uppercase;letter-spacing:.03em;}
  .muted{color:#94a3b8;}
  .rev-row{display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;}
  .rev-row:last-child{border-bottom:none;}
  .rev-row .v{font-weight:700;}
  .star{color:#f59e0b;font-size:20px;font-weight:800;}
  .empty{color:#94a3b8;padding:14px 0;}
  @media(max-width:1000px){.grid{grid-template-columns:repeat(2,1fr);}.cols{grid-template-columns:1fr;}}
  .bell-wrap{position:relative;}
  .bell-btn{position:relative;width:44px;height:44px;border-radius:50%;background:#fff;border:1px solid #e2e8f0;font-size:20px;cursor:pointer;box-shadow:0 1px 3px rgba(15,23,42,.06);transition:box-shadow .12s ease;}
  .bell-btn:hover{box-shadow:0 6px 16px rgba(15,23,42,.12);}
  .bell-badge{position:absolute;top:-4px;right:-4px;background:#dc2626;color:#fff;font-size:11px;font-weight:700;min-width:18px;height:18px;border-radius:9px;display:flex;align-items:center;justify-content:center;padding:0 4px;}
  .bell-dropdown{position:absolute;right:0;top:52px;width:340px;max-width:88vw;background:#fff;border:1px solid #e2e8f0;border-radius:14px;box-shadow:0 20px 45px rgba(15,23,42,.18);display:none;z-index:100;overflow:hidden;}
  .bell-dropdown.open{display:block;}
  .bell-head{display:flex;justify-content:space-between;align-items:center;padding:14px 16px;border-bottom:1px solid #f1f5f9;}
  .bell-head strong{font-size:15px;}
  .bell-count{background:#dbeafe;color:#1e40af;font-size:12px;font-weight:700;padding:2px 8px;border-radius:999px;}
  .bell-markall{font-size:12px;color:#2563eb;text-decoration:none;font-weight:600;}
  .bell-markall:hover{text-decoration:underline;}
  .bell-list{max-height:360px;overflow-y:auto;}
  .bell-item{display:flex;gap:10px;align-items:flex-start;padding:12px 16px;border-bottom:1px solid #f6f8fb;color:#334155;transition:background .1s ease;}
  .bell-item:hover{background:#f8fafc;}
  .bell-item.unread{background:#eff6ff;}
  .bell-item.unread:hover{background:#e0edff;}
  .bell-item-link{flex:1;text-decoration:none;color:inherit;min-width:0;}
  .bell-del{color:#cbd5e1;font-size:18px;line-height:1;text-decoration:none;padding:0 2px;flex-shrink:0;}
  .bell-del:hover{color:#dc2626;}
  .bell-dot{width:8px;height:8px;border-radius:50%;background:#2563eb;margin-top:5px;flex-shrink:0;}
  .bell-msg{font-size:13px;line-height:1.4;}
  .bell-time{font-size:11px;color:#94a3b8;margin-top:3px;}
  .bell-empty{padding:24px 16px;text-align:center;color:#94a3b8;font-size:13px;}

</style>
</head>
<body>
<div class="app-shell">
  <%@ include file="_sidebar.jsp" %>
  <main>
    <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:16px;flex-wrap:wrap;">
      <div>
        <h1>Dashboard</h1>
        <p class="sub">A quick snapshot of bookings, revenue and customer feedback.</p>
      </div>
      <div class="bell-wrap">
        <button type="button" id="bellBtn" class="bell-btn" aria-label="Notifications">
          &#128276;
          <% if (unreadNoti > 0) { %><span class="bell-badge"><%= unreadNoti > 9 ? "9+" : String.valueOf(unreadNoti) %></span><% } %>
        </button>
        <div class="bell-dropdown" id="bellDropdown">
          <div class="bell-head">
            <strong>Notifications</strong>
            <span style="display:flex;gap:10px;">
              <% if (unreadNoti > 0) { %><a href="<%= ctx %>/NotificationHandler?action=readall&back=home" class="bell-markall">Mark all read</a><% } %>
              <% if (!notiList.isEmpty()) { %><a href="<%= ctx %>/NotificationHandler?action=clearread&back=home" class="bell-markall" style="color:#dc2626" onclick="return confirm('Delete all read notifications?')">Clear read</a><% } %>
            </span>
          </div>
          <div class="bell-list">
            <% if (notiList.isEmpty()) { %>
              <div class="bell-empty">No notifications yet.</div>
            <% } else { for (Notification n : notiList) {
                 boolean un = "Unread".equalsIgnoreCase(n.getStatus());
                 String t = n.getType() == null ? "" : n.getType();
                 boolean refund = t.equals("booking_cancelled_by_customer") || t.equals("booking_cancelled") || t.equals("refund_pending") || t.equals("refund");
                 String to = refund ? "/BookingHandler?action=refunds" : "/PendingPaymentHandler"; %>
              <div class="bell-item <%= un ? "unread" : "" %>">
                <% if (un) { %><span class="bell-dot"></span><% } %>
                <a class="bell-item-link" href="<%= ctx %>/NotificationHandler?action=open&id=<%= n.getNotificationID() %>&to=<%= URLEncoder.encode(to, "UTF-8") %>">
                  <div class="bell-msg"><%= Html.esc(n.getMessage()) %></div>
                  <div class="bell-time"><%= n.getSentDate() == null ? "" : notiFmt.format(n.getSentDate()) %></div>
                </a>
                <a class="bell-del" href="<%= ctx %>/NotificationHandler?action=del&id=<%= n.getNotificationID() %>&back=home" title="Delete" onclick="return confirm('Delete this notification?')">&times;</a>
              </div>
            <% } } %>
          </div>
        </div>
      </div>
    </div>

    <% if (success != null) { %><div class="card" style="margin-bottom:14px;background:#dcfce7;color:#166534"><%= Html.esc(success) %></div><% } %>

    <div class="grid">
      <div class="kpi accent"><div class="n"><%= request.getAttribute("total") %></div><div class="l">Total bookings</div></div>
      <div class="kpi warn"><div class="n"><%= request.getAttribute("pending") %></div><div class="l">Need action (review proof)</div></div>
      <div class="kpi"><div class="n"><%= request.getAttribute("settled") %></div><div class="l">Settled bookings</div></div>
      <div class="kpi"><div class="n"><%= request.getAttribute("cancelled") %></div><div class="l">Cancelled</div></div>
    </div>
    <div class="grid">
      <div class="kpi"><div class="n"><%= request.getAttribute("awaiting") %></div><div class="l">Awaiting payment</div></div>
      <div class="kpi"><div class="n"><%= request.getAttribute("pending") %></div><div class="l">Pending approval</div></div>
      <div class="kpi"><div class="n">RM <%= String.format("%,.0f", (Double) request.getAttribute("collected")) %></div><div class="l">Revenue collected</div></div>
      <div class="kpi"><div class="n">RM <%= String.format("%,.0f", (Double) request.getAttribute("outstanding")) %></div><div class="l">Outstanding balance</div></div>
    </div>

    <div class="cols">
      <div class="card">
        <h2>Recent bookings</h2>
        <% if (recent.isEmpty()) { %>
          <div class="empty">No bookings yet.</div>
        <% } else { %>
        <table>
          <thead><tr><th>#</th><th>Customer</th><th>Package</th><th>Amount</th><th>Status</th></tr></thead>
          <tbody>
          <% for (Booking b : recent) { %>
            <tr>
              <td class="muted">#<%= b.getBookingID() %></td>
              <td><%= Html.dash(b.getCustomerName()) %></td>
              <td><%= Html.dash(b.getDestination()) %></td>
              <td>RM <%= Html.rm(b.getTotalAmount()) %></td>
              <td><%= Html.pill(b.getStatus()) %></td>
            </tr>
          <% } %>
          </tbody>
        </table>
        <% } %>
      </div>

      <div>
        <div class="card" style="margin-bottom:16px;">
          <h2>Revenue</h2>
          <div class="rev-row"><span class="muted">Collected</span><span class="v">RM <%= Html.rm((Double) request.getAttribute("collected")) %></span></div>
          <div class="rev-row"><span class="muted">Outstanding</span><span class="v">RM <%= Html.rm((Double) request.getAttribute("outstanding")) %></span></div>
        </div>
        <div class="card" style="margin-bottom:16px;">
          <h2>Customer feedback</h2>
          <% if (fbTotal > 0) { %>
            <div style="display:flex;align-items:baseline;gap:8px;">
              <span class="star"><%= String.format("%.2f", fbAvg) %></span>
              <span class="muted">avg rating out of 5</span>
            </div>
            <div class="muted" style="margin-top:6px;"><%= fbTotal %> review<%= fbTotal == 1 ? "" : "s" %> received</div>
          <% } else { %>
            <div class="empty">No feedback yet.</div>
          <% } %>
        </div>
        <div class="card">
          <h2>Upcoming departures</h2>
          <% if (upcoming.isEmpty()) { %>
            <div class="empty">No upcoming trips.</div>
          <% } else { for (Booking u : upcoming) { %>
            <div class="rev-row">
              <span><%= Html.dash(u.getDestination()) %><br><span class="muted" style="font-size:12px"><%= Html.dash(u.getCustomerName()) %></span></span>
              <span class="v" style="font-size:13px"><%= Html.iso(u.getDepartDate()) %></span>
            </div>
          <% } } %>
        </div>
      </div>
    </div>
  </main>
</div>
<script>
(function(){
  const btn=document.getElementById('bellBtn');
  const dd=document.getElementById('bellDropdown');
  if(!btn||!dd) return;
  btn.addEventListener('click',function(e){ e.stopPropagation(); dd.classList.toggle('open'); });
  document.addEventListener('click',function(e){ if(!dd.contains(e.target) && e.target!==btn) dd.classList.remove('open'); });
  document.addEventListener('keydown',function(e){ if(e.key==='Escape') dd.classList.remove('open'); });
})();
</script>
</body>
</html>
