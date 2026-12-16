<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Dashboard";
    String staffRole = "Notifications";
    String sidebarNote = "Alerts when customers book or upload payment proof.";
    List<Notification> rows = (List<Notification>) request.getAttribute("items");
    Map<Integer, String> destinations = (Map<Integer, String>) request.getAttribute("destinations");
    int unread = rows.size();
    SimpleDateFormat notiFmt = new SimpleDateFormat("dd MMM yyyy, h:mm a");
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Notifications | Go4Travel Staff</title>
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
  main{flex:1;padding:32px;max-width:900px;}
  h1{color:var(--primary);font-size:24px;margin-bottom:4px;display:flex;align-items:center;gap:10px;}
  .badge{background:var(--accent);color:#002340;font-size:12px;font-weight:700;padding:2px 9px;border-radius:999px;}
  .sub{color:#64748b;font-size:14px;margin-bottom:20px;}
  .markread{float:right;font-size:13px;color:var(--primary);text-decoration:none;font-weight:600;}
  .card{background:#fff;border-radius:14px;padding:16px;box-shadow:0 4px 14px rgba(15,23,42,.05);margin-bottom:10px;display:flex;gap:12px;align-items:flex-start;}
  .card.unread{border:1px solid #F8B129;background:#fffdf6;}
  .icon{width:40px;height:40px;border-radius:50%;display:flex;align-items:center;justify-content:center;flex-shrink:0;font-weight:700;}
  .msg{font-size:14px;color:#334155;}
  .pkg{font-size:12px;font-weight:700;color:var(--primary);}
  .time{font-size:12px;color:#94a3b8;margin-top:3px;}
  .empty{padding:40px;text-align:center;color:#94a3b8;background:#fff;border-radius:14px;}
  .view{margin-left:auto;font-size:12px;color:var(--primary);font-weight:600;text-decoration:none;white-space:nowrap;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <h1>Notifications <% if (unread > 0) { %><span class="badge"><%= unread %> new</span><% } %>
    <% if (unread > 0) { %><a class="markread" href="<%= ctx %>/NotificationHandler?action=readall">Mark all as read</a><% } %>
  </h1>
  <p class="sub">Click a notification to see the details and jump to the right page.</p>

  <% if (rows.isEmpty()) { %>
    <div class="empty">No notifications yet.</div>
  <% } else { for (Notification r : rows) {
        String t = r.getType() == null ? "" : r.getType();
        String dest = destinations.get(r.getBookingID());
        String c = "#0B2D4D", b = "#dbeafe";
        if (t.equals("proof_to_review")) { c = "#C9962C"; b = "#fef3c7"; }
        else if (t.equals("booking_cancelled_by_customer") || t.equals("booking_cancelled")) { c = "#9D174D"; b = "#fde8ef"; }
        String href, label;
        if (t.equals("booking_cancelled_by_customer") || t.equals("booking_cancelled") || t.equals("refund_pending") || t.equals("refund")) { href = ctx + "/BookingHandler?action=refunds"; label = "Go to refunds"; }
        else if (t.equals("proof_to_review") || t.equals("new_booking")) { href = ctx + "/PendingPaymentHandler"; label = "Go to bookings"; }
        else { href = ctx + "/PendingPaymentHandler"; label = "View booking"; }
        String when = r.getSentDate() == null ? "" : notiFmt.format(r.getSentDate()); %>
    <div class="card unread is-clickable"
         tabindex="0" role="button"
         data-id="<%= r.getNotificationID() %>"
         data-title="<%= Html.esc(dest == null || dest.isEmpty() ? "Notification" : dest) %>"
         data-msg="<%= Html.esc(r.getMessage()) %>"
         data-time="<%= Html.esc(when) %>"
         data-href="<%= Html.esc(href) %>"
         data-label="<%= Html.esc(label) %>"
         data-icon="&#9679;" data-bg="<%= b %>" data-fg="<%= c %>">
      <div class="icon" style="background:<%= b %>;color:<%= c %>">&#9679;</div>
      <div>
        <% if (dest != null && !dest.isEmpty()) { %><div class="pkg"><%= Html.esc(dest) %></div><% } %>
        <div class="msg"><%= Html.esc(r.getMessage()) %></div>
        <div class="time"><%= when %></div>
      </div>
      <span class="view">Open &rarr;</span>
    </div>
  <% } } %>
</main>

<!-- ===== Notification popup ===== -->
<div class="noti-overlay" id="notiModal" aria-hidden="true">
  <div class="noti-box" role="dialog" aria-modal="true">
    <button type="button" class="noti-close" id="notiClose" aria-label="Close">&times;</button>
    <div class="noti-head">
      <div class="noti-icon" id="notiIcon">&#9679;</div>
      <h2 id="notiTitle">Notification</h2>
    </div>
    <p class="noti-msg" id="notiMsg"></p>
    <div class="noti-time" id="notiTime"></div>
    <a class="noti-action" id="notiAction" href="#">Open &rarr;</a>
  </div>
</div>

<style>

  .card.is-clickable{cursor:pointer;transition:transform .12s ease,box-shadow .12s ease;}
  .card.is-clickable:hover{transform:translateY(-2px);box-shadow:0 10px 22px rgba(15,23,42,.10);}
  .noti-overlay{position:fixed;inset:0;background:rgba(15,23,42,.55);display:none;align-items:center;justify-content:center;padding:24px;z-index:1000;}
  .noti-overlay.open{display:flex;}
  .noti-box{background:#fff;border-radius:18px;width:min(460px,100%);padding:26px;position:relative;box-shadow:0 30px 60px rgba(15,23,42,.3);}
  .noti-close{position:absolute;top:12px;right:14px;border:none;background:#f1f5f9;width:32px;height:32px;border-radius:50%;font-size:19px;cursor:pointer;color:#475569;}
  .noti-head{display:flex;align-items:center;gap:12px;margin-bottom:12px;}
  .noti-icon{width:40px;height:40px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:18px;background:#dbeafe;color:#1e40af;}
  .noti-head h2{margin:0;font-size:18px;}
  .noti-msg{color:#334155;line-height:1.55;margin:4px 0 8px;}
  .noti-time{color:#94a3b8;font-size:12px;margin-bottom:18px;}
  .noti-action{display:inline-block;background:#1e293b;color:#fff;padding:11px 20px;border-radius:10px;text-decoration:none;font-weight:600;}
  .noti-action:hover{background:#0f172a;}

</style>

<script>
(function(){
  const modal=document.getElementById('notiModal');
  const t=document.getElementById('notiTitle');
  const m=document.getElementById('notiMsg');
  const tm=document.getElementById('notiTime');
  const a=document.getElementById('notiAction');
  const ic=document.getElementById('notiIcon');
  function open(card){
    t.textContent=card.dataset.title||'Notification';
    m.textContent=card.dataset.msg||'';
    tm.textContent=card.dataset.time||'';
    a.setAttribute('href',card.dataset.href||'#');
    a.textContent=(card.dataset.label||'Open')+' →';
    ic.style.background=card.dataset.bg||'#dbeafe';
    ic.style.color=card.dataset.fg||'#1e40af';
    card.classList.remove('unread');
    // Mark this notification read in the background so it disappears next time.
    const id=card.dataset.id;
    if(id && id!=='0'){
      try{ fetch('<%= ctx %>/NotificationHandler?action=readone&id='+encodeURIComponent(id),{keepalive:true}); }catch(e){}
      card.style.opacity='0.5';
    }
    modal.classList.add('open');modal.setAttribute('aria-hidden','false');
    document.body.style.overflow='hidden';
  }
  function close(){modal.classList.remove('open');modal.setAttribute('aria-hidden','true');document.body.style.overflow='';}
  document.querySelectorAll('.card.is-clickable').forEach(c=>{
    c.addEventListener('click',()=>open(c));
    c.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();open(c);}});
  });
  document.getElementById('notiClose').addEventListener('click',close);
  modal.addEventListener('click',e=>{if(e.target===modal)close();});
  document.addEventListener('keydown',e=>{if(e.key==='Escape')close();});
})();
</script>
</body>
</html>
