<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String svc = System.getenv("PACKAGE_SERVICE_URL");
    if (svc == null) svc = "";
    svc = svc.trim().replaceAll("/+$", "");
    String svcJs = svc.replace("\\", "\\\\").replace("\"", "\\\"").replace("<", "\\u003c");
    String ctx = request.getContextPath().replace("\"", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Package List - GO4TRAVEL</title>
<style>
  body { font-family: Arial, Helvetica, sans-serif; margin: 0; background: #f5f6f8; color: #222; }
  .wrap { max-width: 960px; margin: 30px auto; padding: 0 16px; }
  h1 { font-size: 24px; margin: 0 0 4px; }
  .sub { color: #666; font-size: 14px; margin-bottom: 16px; }
  table { width: 100%; border-collapse: collapse; background: #fff; font-size: 14px; }
  th, td { text-align: left; padding: 10px; border-bottom: 1px solid #e5e7eb; }
  th { background: #f0f2f5; }
  img { width: 80px; height: 54px; object-fit: cover; background: #e5e7eb; display: block; }
  #msg { margin: 12px 0; font-size: 14px; }
</style>
</head>
<body>
<div class="wrap">
  <h1>Package List</h1>
  <div class="sub">Loaded from the Package Service</div>
  <div id="msg">Loading...</div>
  <table id="tbl" style="display:none">
    <thead><tr><th>Image</th><th>ID</th><th>Package</th><th>Destination</th><th>Duration</th><th>Price (RM)</th><th>Slots</th><th>Status</th></tr></thead>
    <tbody></tbody>
  </table>
</div>
<script>
(function () {
  var SVC = "<%= svcJs %>";
  var CTX = "<%= ctx %>";
  var msg = document.getElementById("msg");
  var tbl = document.getElementById("tbl");
  var tbody = tbl.querySelector("tbody");
  function cell(tr, t) { var td = document.createElement("td"); td.textContent = (t == null ? "" : t); tr.appendChild(td); }
  if (!SVC) { msg.textContent = "Package Service address is not set (PACKAGE_SERVICE_URL)."; return; }
  var ctl = new AbortController();
  var timer = setTimeout(function () { ctl.abort(); }, 90000);
  fetch(SVC + "/packages", { signal: ctl.signal })
    .then(function (r) { if (!r.ok) throw new Error("HTTP " + r.status); return r.json(); })
    .then(function (d) {
      clearTimeout(timer);
      msg.textContent = d.count + " packages";
      d.packages.forEach(function (p) {
        var tr = document.createElement("tr");
        var td = document.createElement("td");
        var img = document.createElement("img"); img.alt = "";
        if (p.images && p.images.length) img.src = CTX + "/files/" + p.images[0];
        td.appendChild(img); tr.appendChild(td);
        cell(tr, p.packageId); cell(tr, p.name); cell(tr, p.destination); cell(tr, p.duration);
        cell(tr, Number(p.price).toFixed(2)); cell(tr, p.availableSlots); cell(tr, p.status);
        tbody.appendChild(tr);
      });
      tbl.style.display = d.count ? "" : "none";
    })
    .catch(function (e) { clearTimeout(timer); msg.textContent = "Could not load packages: " + e.message; });
})();
</script>
</body>
</html>
