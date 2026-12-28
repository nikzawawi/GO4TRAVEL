<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Calendar";
    String staffRole = "Trip calendar";
    String sidebarNote = "Track departures and returns of every trip and see who still has a balance to pay.";
    int year = (Integer) request.getAttribute("year");
    int month = (Integer) request.getAttribute("month");
    List<TripCalendar> trips = (List<TripCalendar>) request.getAttribute("trips");
    List<TravelPackage> packages = (List<TravelPackage>) request.getAttribute("packages");
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    String success = (String) request.getAttribute("success");
    List<String> errors = (List<String>) request.getAttribute("errors");

    Map<Integer, TravelPackage> pkgById = new HashMap<Integer, TravelPackage>();
    for (TravelPackage p : packages) pkgById.put(p.getPackageID(), p);

    Calendar first = new GregorianCalendar(year, month - 1, 1);
    int daysIn = first.getActualMaximum(Calendar.DAY_OF_MONTH);
    int startDow = first.get(Calendar.DAY_OF_WEEK) - 1;            // 0 = Sun
    String monthName = new SimpleDateFormat("MMMM yyyy").format(first.getTime());
    int prevM = month - 1, prevY = year; if (prevM < 1) { prevM = 12; prevY--; }
    int nextM = month + 1, nextY = year; if (nextM > 12) { nextM = 1; nextY++; }
    String mStart = String.format("%04d-%02d-01", year, month), mEnd = String.format("%04d-%02d-%02d", year, month, daysIn);

    // events: 'yyyy-MM-dd' -> list of {type, title, details, calendarID}
    Map<String, List<String[]>> events = new HashMap<String, List<String[]>>();
    for (TripCalendar t : trips) {
        TravelPackage p = pkgById.get(t.getPackageID());
        String info = p == null ? "" : "Package: " + p.getDestination() + " | Duration: " + Html.days(p.getDuration()) + " | Price: RM " + Html.rm(p.getPrice())
            + " | Deposit: RM " + Html.rm(p.getDepositAmount()) + " | Slots left: " + p.getAvailableSlots() + " | Stay: " + (p.getAccommodation() == null ? "-" : p.getAccommodation())
            + " | Transport: " + (p.getTransportation() == null ? "-" : p.getTransportation()) + " | Status: " + t.getTripStatus();
        String name = p == null ? t.getPackageName() : p.getDestination();
        String dep = Html.iso(t.getDepartureDate()), ret = Html.iso(t.getReturnDate());
        if (dep.compareTo(mStart) >= 0 && dep.compareTo(mEnd) <= 0) { if (!events.containsKey(dep)) events.put(dep, new ArrayList<String[]>()); events.get(dep).add(new String[]{"package", "Trip departs: " + name, info, String.valueOf(t.getCalendarID())}); }
        if (ret.compareTo(mStart) >= 0 && ret.compareTo(mEnd) <= 0) { if (!events.containsKey(ret)) events.put(ret, new ArrayList<String[]>()); events.get(ret).add(new String[]{"package", "Trip returns: " + name, info, "0"}); }
    }
    // packages that have a trip departing or returning on each date (the notes are saved on the package)
    Map<String, List<String[]>> tripPkgs = new HashMap<String, List<String[]>>();
    for (TripCalendar t : trips) {
        TravelPackage p = pkgById.get(t.getPackageID());
        String nm = p == null ? String.valueOf(t.getPackageName()) : p.getDestination();
        for (String dd : new String[]{Html.iso(t.getDepartureDate()), Html.iso(t.getReturnDate())}) {
            if (dd.compareTo(mStart) < 0 || dd.compareTo(mEnd) > 0) continue;
            if (!tripPkgs.containsKey(dd)) tripPkgs.put(dd, new ArrayList<String[]>());
            boolean dup = false; for (String[] x : tripPkgs.get(dd)) if (x[0].equals(String.valueOf(t.getPackageID()))) dup = true;
            if (!dup) tripPkgs.get(dd).add(new String[]{String.valueOf(t.getPackageID()), nm});
        }
    }
    Map<Integer, String> notesByPackage = (Map<Integer, String>) request.getAttribute("notesByPackage");
    StringBuilder tpJson = new StringBuilder("{");
    for (Map.Entry<String, List<String[]>> en : tripPkgs.entrySet()) {
        if (tpJson.length() > 1) tpJson.append(',');
        tpJson.append(Html.jsonString(en.getKey())).append(":[");
        for (int k = 0; k < en.getValue().size(); k++) { String[] x = en.getValue().get(k); if (k > 0) tpJson.append(','); tpJson.append("{\"id\":").append(x[0]).append(",\"name\":").append(Html.jsonString(x[1])).append(",\"notes\":").append(Html.jsonString(notesByPackage == null || notesByPackage.get(Integer.parseInt(x[0])) == null ? "" : notesByPackage.get(Integer.parseInt(x[0])))).append("}"); }
        tpJson.append("]");
    }
    tpJson.append("}");
    StringBuilder allJson = new StringBuilder("[");
    for (TravelPackage p : packages) {
        if (allJson.length() > 1) allJson.append(',');
        String nt = notesByPackage == null || notesByPackage.get(p.getPackageID()) == null ? "" : notesByPackage.get(p.getPackageID());
        allJson.append("{\"id\":").append(p.getPackageID()).append(",\"name\":").append(Html.jsonString(p.getPackageName() + " (" + p.getDestination() + ")")).append(",\"notes\":").append(Html.jsonString(nt)).append("}");
    }
    allJson.append("]");
    List<Booking> pendingPayments = new ArrayList<Booking>();
    double pendingTotal = 0;
    for (Booking b : bookings) {
        if (b.getBalanceDue() <= 0 || "Cancelled".equals(b.getStatus()) || "Rejected".equals(b.getStatus())) continue;
        pendingPayments.add(b); pendingTotal += b.getBalanceDue();
        String due = b.getDueDate() == null ? "" : Html.iso(b.getDueDate());
        if (!due.isEmpty() && due.compareTo(mStart) >= 0 && due.compareTo(mEnd) <= 0) {
            if (!events.containsKey(due)) events.put(due, new ArrayList<String[]>());
            events.get(due).add(new String[]{"payment", "Balance: RM " + String.format("%,.0f", b.getBalanceDue()),
                b.getCustomerName() + " — RM " + Html.rm(b.getBalanceDue()) + " unpaid (Booking #" + b.getBookingID() + ", pkg: " + b.getDestination() + ")", "0"});
        }
    }
    Collections.sort(pendingPayments, new Comparator<Booking>() { public int compare(Booking a, Booking b) {
        if (a.getDueDate() == null) return b.getDueDate() == null ? 0 : 1; if (b.getDueDate() == null) return -1; return a.getDueDate().compareTo(b.getDueDate()); } });
    String todayStr = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
    Map<String, String> typeColors = new HashMap<String, String>();
    typeColors.put("flight", "#2563eb"); typeColors.put("event", "#C9962C"); typeColors.put("payment", "#16a34a"); typeColors.put("reminder", "#dc2626"); typeColors.put("package", "#7c3aed");
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Calendar | Go4Travel Staff</title>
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
  main{flex:1;padding:32px;max-width:1100px;}
  h1{color:var(--primary);font-size:24px;margin-bottom:4px;}
  .sub{color:#64748b;font-size:14px;margin-bottom:20px;}
  .alert{background:#dcfce7;color:#166534;padding:10px 14px;border-radius:9px;font-size:14px;margin-bottom:16px;}
  .cal-head{display:flex;align-items:center;justify-content:space-between;margin-bottom:14px;}
  .cal-head h2{color:var(--primary);font-size:18px;}
  .nav-btn{background:#fff;border:1px solid #cbd5e1;border-radius:8px;padding:7px 14px;text-decoration:none;color:#334155;font-size:14px;font-weight:600;}
  .grid{display:grid;grid-template-columns:repeat(7,1fr);gap:6px;}
  .dow{text-align:center;font-size:11px;font-weight:700;color:#64748b;text-transform:uppercase;padding:6px 0;}
  .cell{background:#fff;border:1px solid #e8edf3;border-radius:10px;min-height:104px;padding:7px;display:flex;flex-direction:column;gap:4px;}
  .cell.empty{background:transparent;border:none;}
  .daynum{font-size:12px;font-weight:700;color:#334155;display:flex;justify-content:space-between;align-items:center;}
  .today{background:var(--primary);color:#fff;border-radius:50%;width:22px;height:22px;display:flex;align-items:center;justify-content:center;font-size:11px;}
  .ev{font-size:10px;padding:3px 6px;border-radius:5px;color:#fff;line-height:1.25;position:relative;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:100%;}
  .cell{max-height:150px;}
  .cell .ev-wrap{max-height:96px;overflow-y:auto;display:flex;flex-direction:column;gap:3px;}
  .add-link{font-size:10px;color:#94a3b8;cursor:pointer;text-decoration:none;margin-top:auto;}
  .add-link:hover{color:var(--primary);}
  .ev form{display:inline;}
  .ev button{background:none;border:none;color:rgba(255,255,255,.8);cursor:pointer;font-size:10px;padding:0 0 0 4px;}
  /* modal */
  .modal{position:fixed;inset:0;background:rgba(2,8,23,.5);display:none;align-items:center;justify-content:center;z-index:50;}
  .modal.open{display:flex;}
  .modal .box{background:#fff;border-radius:14px;padding:24px;width:380px;max-width:92vw;}
  .modal h3{color:var(--primary);font-size:16px;margin-bottom:14px;}
  label{display:block;font-size:13px;font-weight:600;color:var(--primary);margin:10px 0 4px;}
  input,select,textarea{width:100%;padding:9px 11px;border:1px solid #e2e8f0;border-radius:8px;font-size:14px;}
  .modal .row{display:flex;gap:10px;margin-top:16px;}
  .btn{flex:1;padding:10px;border-radius:8px;border:none;font-weight:600;font-size:14px;cursor:pointer;}
  .btn-primary{background:var(--primary);color:#fff;}
  .btn-ghost{background:#f1f5f9;color:#475569;}
  .legend{display:flex;gap:14px;margin:14px 0;font-size:12px;color:#475569;flex-wrap:wrap;}
  .legend span{display:flex;align-items:center;gap:5px;}
  .dot{width:10px;height:10px;border-radius:3px;display:inline-block;}
  .pending-panel{background:#fff;border:1px solid #e2e8f0;border-radius:12px;margin-bottom:16px;box-shadow:0 1px 3px rgba(15,23,42,.06);overflow:hidden;}
  .pending-summary{list-style:none;cursor:pointer;display:flex;justify-content:space-between;align-items:center;gap:12px;padding:12px 16px;font-size:14px;color:#0f172a;}
  .pending-summary::-webkit-details-marker{display:none;}
  .ps-left{display:flex;align-items:center;gap:8px;}
  .ps-dot{width:8px;height:8px;border-radius:50%;background:#f59e0b;display:inline-block;}
  .ps-right{color:#b45309;font-weight:700;font-size:13px;display:flex;align-items:center;gap:6px;}
  .ps-caret{transition:transform .15s ease;}
  details[open] .ps-caret{transform:rotate(180deg);}
  .pending-list{display:flex;flex-direction:column;gap:4px;max-height:200px;overflow-y:auto;padding:0 12px 12px;}
  .pending-row{display:flex;justify-content:space-between;align-items:center;gap:12px;padding:7px 10px;border-radius:8px;background:#f8fafc;font-size:13px;}
  .pending-row.overdue{background:#fef2f2;}
  .pr-info strong{font-size:13px;color:#0f172a;}
  .pmuted{display:block;color:#94a3b8;font-size:11px;margin-top:1px;}
  .pending-right{text-align:right;white-space:nowrap;}
  .pamt{font-weight:700;color:#0f172a;font-size:13px;}
  .pdue{display:block;font-size:11px;color:#94a3b8;margin-top:1px;}
  .pending-row.overdue .pdue{color:#dc2626;font-weight:600;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <h1>Trip Calendar</h1>
  <p class="sub">Departures, returns and balance due dates. Click a day to add a trip that departs on that day.</p>
  <% if (success != null) { %><div class="alert"><%= Html.esc(success) %></div><% } %>
  <% if (errors != null) { for (String er : errors) { %><div class="alert" style="background:#fee2e2;color:#991b1b"><%= Html.esc(er) %></div><% } } %>

  <div class="cal-head">
    <a class="nav-btn" href="?y=<%= prevY %>&m=<%= prevM %>">&larr; Prev</a>
    <h2><%= Html.esc(monthName) %></h2>
    <a class="nav-btn" href="?y=<%= nextY %>&m=<%= nextM %>">Next &rarr;</a>
  </div>

  <% if (!pendingPayments.isEmpty()) { %>
  <details class="pending-panel">
    <summary class="pending-summary">
      <span class="ps-left"><span class="ps-dot"></span> <strong><%= pendingPayments.size() %></strong> customer<%= pendingPayments.size() == 1 ? "" : "s" %> not paid yet</span>
      <span class="ps-right">RM <%= Html.rm(pendingTotal) %> to collect <span class="ps-caret">&#9662;</span></span>
    </summary>
    <div class="pending-list">
      <% for (Booking pp2 : pendingPayments) { boolean overdue = pp2.getDueDate() != null && Html.iso(pp2.getDueDate()).compareTo(todayStr) < 0; %>
        <div class="pending-row <%= overdue ? "overdue" : "" %>">
          <div class="pr-info">
            <strong><%= Html.esc(pp2.getCustomerName()) %></strong>
            <span class="pmuted"><%= Html.esc(pp2.getDestination()) %> &middot; #<%= pp2.getBookingID() %></span>
          </div>
          <div class="pending-right">
            <span class="pamt">RM <%= Html.rm(pp2.getBalanceDue()) %></span>
            <span class="pdue"><%= pp2.getDueDate() == null ? "no date" : new SimpleDateFormat("dd MMM").format(pp2.getDueDate()) %><%= overdue ? " &middot; late" : "" %></span>
          </div>
        </div>
      <% } %>
    </div>
  </details>
  <% } %>

  <div class="legend">
    <span><i class="dot" style="background:#7c3aed"></i> Trip departs / returns</span>
    <span><i class="dot" style="background:#16a34a"></i> Balance due</span>
  </div>

  <div class="grid">
    <% for (String d : new String[]{"Sun","Mon","Tue","Wed","Thu","Fri","Sat"}) { %>
      <div class="dow"><%= d %></div>
    <% } %>

    <% for (int i = 0; i < startDow; i++) { %><div class="cell empty"></div><% } %>

    <% for (int day = 1; day <= daysIn; day++) {
         String dateStr = String.format("%04d-%02d-%02d", year, month, day);
         boolean isToday = dateStr.equals(todayStr); %>
      <div class="cell">
        <div class="daynum">
          <% if (isToday) { %><span class="today"><%= day %></span><% } else { %><span><%= day %></span><% } %>
          <a class="add-link" onclick="openModal('<%= dateStr %>')">+ notes</a>
        </div>
        <% if (events.containsKey(dateStr)) { for (String[] ev : events.get(dateStr)) {
             String col = typeColors.containsKey(ev[0]) ? typeColors.get(ev[0]) : "#64748b"; %>
          <div class="ev" style="background:<%= col %>;cursor:pointer" title="<%= Html.esc(ev[2]) %>" onclick="showEvent(<%= Html.esc("{\"title\":" + Html.jsonString(ev[1]) + ",\"details\":" + Html.jsonString(ev[2]) + "}") %>)">
            <%= Html.esc(ev[1]) %>
            <% if (!ev[3].equals("0")) { %>
              <form method="post" action="<%= ctx %>/TripCalendarHandler" onsubmit="return confirm('Remove this trip from the calendar?')">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="calendarID" value="<%= ev[3] %>">
                <input type="hidden" name="backDate" value="<%= dateStr %>">
                <button type="submit">&times;</button>
              </form>
            <% } %>
          </div>
        <% } } %>
      </div>
    <% } %>
  </div>
</main>

<!-- Add notes modal -->
<div class="modal" id="noteModal">
  <div class="box">
    <h3>Add notes on <span id="modalDate"></span></h3>
    <form method="post" action="<%= ctx %>/TripCalendarHandler">
      <input type="hidden" name="action" value="notes">
      <input type="hidden" name="backDate" id="modalNoteDate">
      <input type="hidden" name="packageID" id="modalPkg">
      <div id="pkgPick" style="display:none">
        <label>Notes for which package?</label>
        <select id="pkgSelect"></select>
      </div>
      <p id="pkgName" style="font-size:13px;color:#64748b;margin-bottom:6px"></p>
      <textarea name="notes" id="modalNotes" rows="5" placeholder="Type your notes here..." required></textarea>
      <div class="row">
        <button type="button" class="btn btn-ghost" onclick="closeModal()">Cancel</button>
        <button type="submit" class="btn btn-primary">Save Notes</button>
      </div>
    </form>
  </div>
</div>

<!-- Event detail modal -->
<div class="modal" id="eventModal">
  <div class="box">
    <h3 id="evTitle">Details</h3>
    <div id="evDetails" style="margin:10px 0"></div>
    <div style="text-align:right">
      <button type="button" class="btn btn-ghost" onclick="closeEvent()">Close</button>
    </div>
  </div>
</div>

<script>
  var TRIPS = <%= tpJson %>;
  var ALLPKGS = <%= allJson %>;
  function openModal(date){
    var list = TRIPS[date] || [];
    if (!list.length) list = ALLPKGS;   // no trip on this date: choose which package the notes are for
    if (!list.length) return;
    document.getElementById('modalDate').textContent = date;
    document.getElementById('modalNoteDate').value = date;
    var sel = document.getElementById('pkgSelect');
    sel.innerHTML = '';
    list.forEach(function(p, i){ var o = document.createElement('option'); o.value = i; o.textContent = p.name; sel.appendChild(o); });
    document.getElementById('pkgPick').style.display = list.length > 1 ? 'block' : 'none';
    sel.onchange = function(){ pickPkg(list[sel.value]); };
    pickPkg(list[0]);
    document.getElementById('noteModal').classList.add('open');
  }
  function pickPkg(p){
    document.getElementById('modalPkg').value = p.id;
    document.getElementById('modalNotes').value = p.notes || '';
    document.getElementById('pkgName').textContent = 'Trip: ' + p.name;
  }
  function closeModal(){ document.getElementById('noteModal').classList.remove('open'); }
  document.getElementById('noteModal').addEventListener('click', function(ev){
    if (ev.target === this) closeModal();
  });

  // Show event details (e.g. package info) when an event chip is clicked.
  function showEvent(data){
    document.getElementById('evTitle').textContent = data.title || 'Details';
    var box = document.getElementById('evDetails');
    box.innerHTML = '';
    var parts = (data.details || '').split('|');
    parts.forEach(function(p){
      p = p.trim();
      if (!p) return;
      var row = document.createElement('div');
      row.style.cssText = 'padding:6px 0;border-bottom:1px solid #f1f5f9;font-size:14px;color:#334155';
      row.textContent = p;
      box.appendChild(row);
    });
    document.getElementById('eventModal').classList.add('open');
  }
  function closeEvent(){ document.getElementById('eventModal').classList.remove('open'); }
  document.getElementById('eventModal').addEventListener('click', function(ev){
    if (ev.target === this) closeEvent();
  });
</script>
</body>
</html>
