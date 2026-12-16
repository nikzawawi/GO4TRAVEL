<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%!
    static String stars(int n) { StringBuilder sb = new StringBuilder(); for (int i = 0; i < n; i++) sb.append("&#9733;"); return sb.toString(); }
%>
<%
    String ctx = request.getContextPath();
    String navActive = "Analyze Feedback";
    String staffRole = "Analyze feedback";
    String sidebarNote = "Customer ratings, statistics and comments.";
    List<Feedback> feedbacks = (List<Feedback>) request.getAttribute("feedbacks");
    int[] distArr = (int[]) request.getAttribute("dist");                 // index 1..5
    int total = 0, sum = 0;
    for (int k = 1; k <= 5; k++) { total += distArr[k]; sum += k * distArr[k]; }
    double avg = total > 0 ? Math.round(sum * 100.0 / total) / 100.0 : 0;
    int positive = distArr[4] + distArr[5], negative = distArr[1] + distArr[2], neutral = distArr[3];

    // average rating per package
    Map<String, double[]> byPkg = new LinkedHashMap<String, double[]>();   // destination -> {count, sum}
    for (Feedback f : feedbacks) {
        String key = f.getDestination() == null ? "-" : f.getDestination();
        if (!byPkg.containsKey(key)) byPkg.put(key, new double[2]);
        byPkg.get(key)[0]++; byPkg.get(key)[1] += f.getRating();
    }
    List<Map.Entry<String, double[]>> pkgRows = new ArrayList<Map.Entry<String, double[]>>(byPkg.entrySet());
    Collections.sort(pkgRows, new Comparator<Map.Entry<String, double[]>>() { public int compare(Map.Entry<String, double[]> a, Map.Entry<String, double[]> b) {
        return Double.compare(b.getValue()[1] / b.getValue()[0], a.getValue()[1] / a.getValue()[0]); } });
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Analyze Feedback | Go4Travel Staff</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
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
  .stat-cards{display:flex;gap:14px;margin-bottom:18px;flex-wrap:wrap;}
  .stat{background:#fff;border-radius:12px;padding:18px 22px;box-shadow:0 4px 14px rgba(15,23,42,.05);min-width:150px;}
  .stat .n{font-size:28px;font-weight:800;color:var(--primary);}
  .stat .l{font-size:12px;color:#64748b;margin-top:2px;}
  .star{color:#F8B129;}
  .grid2{display:grid;grid-template-columns:1fr 1fr;gap:18px;}
  .card{background:#fff;border-radius:14px;padding:20px;box-shadow:0 4px 16px rgba(15,23,42,.05);}
  table{width:100%;border-collapse:collapse;}
  th,td{padding:10px 12px;text-align:left;font-size:13px;border-bottom:1px solid #eef2f7;}
  th{background:#f8fafc;color:#475569;font-size:11px;text-transform:uppercase;letter-spacing:.04em;}
  .pill{font-size:11px;padding:3px 9px;border-radius:999px;font-weight:600;}
  .empty{padding:30px;text-align:center;color:#94a3b8;}
  .cmt{border-bottom:1px solid #f1f5f9;padding:12px 0;}
  .cmt:last-child{border-bottom:none;}
  .cmt .top{display:flex;justify-content:space-between;font-size:13px;}
  @media print {
    .sidebar, .no-print { display:none !important; }
    body { background:#fff !important; display:block !important; }
    main { max-width:100% !important; padding:0 !important; }
    .print-only { display:block !important; }
    .card, table { box-shadow:none !important; border:1px solid #e2e8f0 !important; break-inside:avoid; }
    canvas { max-height:240px !important; }
  }

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px">
    <div>
      <h1>Analyze Feedback</h1>
      <p class="sub">Customer ratings, statistics and comments to help improve services.</p>
    </div>
    <% if (total > 0) { %>
    <button onclick="window.print()" class="no-print" style="background:#002340;color:#fff;border:none;padding:10px 18px;border-radius:9px;font-weight:600;font-size:14px;cursor:pointer">&#128424; Generate / Print Report</button>
    <% } %>
  </div>
  <div class="print-only" style="display:none;margin-bottom:16px">
    <h2 style="margin:0;color:#002340">Al-Alamiyyah Travel &amp; Tours &mdash; Customer Feedback Report</h2>
    <p style="color:#64748b;font-size:13px">Generated on <%= new SimpleDateFormat("dd MMM yyyy, h:mm a").format(new Date()) %></p>
  </div>

  <% if (total == 0) { %>
    <div class="card empty">No feedback submitted yet.</div>
  <% } else { %>
  <div class="stat-cards">
    <div class="stat"><div class="n"><%= avg %> <span class="star">&#9733;</span></div><div class="l">Average rating</div></div>
    <div class="stat"><div class="n"><%= total %></div><div class="l">Total feedback</div></div>
    <div class="stat"><div class="n"><%= Math.round(positive * 100.0 / total) %>%</div><div class="l">Positive (4-5&#9733;)</div></div>
    <div class="stat"><div class="n"><%= Math.round(negative * 100.0 / total) %>%</div><div class="l">Negative (1-2&#9733;)</div></div>
  </div>

  <div class="grid2">
    <div class="card">
      <h2 style="margin-top:0">Rating Distribution</h2>
      <canvas id="distChart" height="200"></canvas>
    </div>
    <div class="card">
      <h2 style="margin-top:0">Sentiment Breakdown</h2>
      <canvas id="sentChart" height="200"></canvas>
    </div>
  </div>

  <div class="card" style="margin-top:18px">
    <h2 style="margin-top:0">Average Rating by Package</h2>
    <table>
      <thead><tr><th>Package</th><th>Feedback Count</th><th>Average Rating</th></tr></thead>
      <tbody>
        <% for (Map.Entry<String, double[]> r : pkgRows) { double a = r.getValue()[1] / r.getValue()[0]; %>
        <tr>
          <td><strong><%= Html.esc(r.getKey()) %></strong></td>
          <td><%= (int) r.getValue()[0] %></td>
          <td><span class="star"><%= stars((int) Math.round(a)) %></span> <%= Math.round(a * 100.0) / 100.0 %></td>
        </tr>
        <% } %>
      </tbody>
    </table>
  </div>

  <div class="card" style="margin-top:18px">
    <h2 style="margin-top:0">Recent Comments &amp; Suggestions</h2>
    <% int shown = 0; for (Feedback c : feedbacks) { if (shown++ >= 50) break;
         String text = c.getCommentText() == null ? "" : c.getCommentText(), comment = text, suggestion = "";
         int si = text.indexOf("Suggestion:");
         if (si >= 0) { comment = text.substring(0, si).trim(); suggestion = text.substring(si + 11).trim(); } %>
      <div class="cmt">
        <div class="top">
          <span><strong><%= c.getCustomerName() == null ? "Customer" : Html.esc(c.getCustomerName()) %></strong> &middot; <span style="color:#94a3b8"><%= Html.dash(c.getDestination()) %></span></span>
          <span class="star"><%= stars(c.getRating()) %><span style="color:#e2e8f0"><%= stars(5 - c.getRating()) %></span></span>
        </div>
        <% if (!comment.isEmpty()) { %><div style="font-size:14px;color:#334155;margin-top:4px"><%= Html.esc(comment) %></div><% } %>
        <% if (!suggestion.isEmpty()) { %><div style="font-size:13px;color:#64748b;margin-top:4px"><em>Suggestion:</em> <%= Html.esc(suggestion) %></div><% } %>
        <div style="font-size:11px;color:#94a3b8;margin-top:4px"><%= Html.date(c.getSubmitDate()) %></div>
      </div>
    <% } %>
  </div>

  <script>
    const dist = [<%= distArr[1] %>,<%= distArr[2] %>,<%= distArr[3] %>,<%= distArr[4] %>,<%= distArr[5] %>];
    new Chart(document.getElementById('distChart'), {
      type:'bar',
      data:{ labels:['1★','2★','3★','4★','5★'],
        datasets:[{ label:'Number of ratings', data:dist,
          backgroundColor:['#dc2626','#f97316','#eab308','#84cc16','#16a34a'] }] },
      options:{ plugins:{legend:{display:false}}, scales:{y:{beginAtZero:true,ticks:{precision:0}}} }
    });
    new Chart(document.getElementById('sentChart'), {
      type:'doughnut',
      data:{ labels:['Positive (4-5★)','Neutral (3★)','Negative (1-2★)'],
        datasets:[{ data:[<%= positive %>,<%= neutral %>,<%= negative %>],
          backgroundColor:['#16a34a','#eab308','#dc2626'] }] },
      options:{ plugins:{legend:{position:'bottom'}} }
    });
  </script>
  <% } %>
</main>
</body>
</html>
