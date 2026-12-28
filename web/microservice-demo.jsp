<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Address of the separate Package Service (set as an environment variable on Render:
    // PACKAGE_SERVICE_URL = https://go4travel-packages.onrender.com). Locally you can use http://localhost:10000
    String svc = System.getenv("PACKAGE_SERVICE_URL");
    if (svc == null) svc = "";
    svc = svc.trim().replaceAll("/+$", "");
    String svcJs = svc.replace("\\", "\\\\").replace("\"", "\\\"").replace("<", "\\u003c");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ms">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>GO4TRAVEL - Microservice Demo</title>
<style>
  body { font-family: Arial, Helvetica, sans-serif; margin: 0; background: #f4f6f8; color: #222; }
  header { background: #0b5ed7; color: #fff; padding: 18px 28px; }
  header h1 { margin: 0; font-size: 22px; }
  header p { margin: 4px 0 0; font-size: 14px; opacity: .9; }
  main { max-width: 1000px; margin: 22px auto; padding: 0 16px; }
  .box { background: #fff; border-radius: 8px; padding: 16px 20px; margin-bottom: 18px; box-shadow: 0 1px 3px rgba(0,0,0,.12); }
  .flow { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 14px; }
  .node { border: 2px solid #0b5ed7; border-radius: 8px; padding: 8px 12px; background: #eef4ff; text-align: center; }
  .node.svc { border-color: #198754; background: #eaf7f0; }
  .node.db { border-color: #6c757d; background: #f1f3f5; }
  .arrow { font-size: 20px; color: #555; }
  #state { font-weight: bold; }
  .ok { color: #198754; } .bad { color: #dc3545; } .wait { color: #b8860b; }
  table { width: 100%; border-collapse: collapse; font-size: 14px; }
  th, td { text-align: left; padding: 8px 10px; border-bottom: 1px solid #e3e6e9; vertical-align: middle; }
  th { background: #f8f9fa; }
  img.cover { width: 90px; height: 60px; object-fit: cover; border-radius: 4px; background: #dee2e6; display: block; }
  button { background: #0b5ed7; color: #fff; border: 0; border-radius: 6px; padding: 8px 14px; cursor: pointer; font-size: 14px; }
  a { color: #0b5ed7; }
  code { background: #eef1f4; padding: 1px 5px; border-radius: 4px; }
</style>
</head>
<body>
<header>
  <h1>GO4TRAVEL - Microservice Demo (trial version)</h1>
  <p>Halaman ini (aplikasi utama) bertanya kepada <b>Package Service</b>, satu program Java berasingan yang hidup di alamat sendiri.</p>
</header>
<main>
  <div class="box">
    <div class="flow">
      <div class="node">Pelayar (browser)<br><small>halaman ini</small></div>
      <span class="arrow">&rarr;</span>
      <div class="node svc">Package Service<br><small>servis berasingan, JSON</small></div>
      <span class="arrow">&rarr;</span>
      <div class="node db">TiDB Cloud<br><small>jadual TravelPackage</small></div>
    </div>
    <p style="margin-bottom:0">
      Aplikasi utama: <code><%= request.getServerName() %></code> &nbsp;|&nbsp;
      Package Service: <code id="svcUrl"><%= svc.isEmpty() ? "(belum ditetapkan)" : svc.replace("<", "&lt;") %></code>
    </p>
  </div>

  <div class="box">
    <p>Status servis: <span id="state" class="wait">belum disemak</span>
       &nbsp; <button id="reload" type="button">Muat semula</button></p>
    <p id="links" style="font-size:13px"></p>
    <table id="tbl" style="display:none">
      <thead><tr><th>Gambar</th><th>ID</th><th>Pakej</th><th>Destinasi</th><th>Tempoh</th><th>Harga (RM)</th><th>Slot</th><th>Status</th></tr></thead>
      <tbody></tbody>
    </table>
    <p id="msg"></p>
  </div>

  <p style="font-size:13px"><a href="<%= ctx %>/login">&larr; Kembali ke GO4TRAVEL</a></p>
</main>

<script>
(function () {
  var SVC = "<%= svcJs %>";
  var CTX = "<%= ctx.replace("\"", "") %>";
  var stateEl = document.getElementById("state");
  var msgEl = document.getElementById("msg");
  var tbl = document.getElementById("tbl");
  var tbody = tbl.querySelector("tbody");
  var linksEl = document.getElementById("links");

  function setState(text, cls) { stateEl.textContent = text; stateEl.className = cls; }
  function cell(tr, text) { var td = document.createElement("td"); td.textContent = text == null ? "" : text; tr.appendChild(td); return td; }

  function load() {
    tbody.innerHTML = ""; tbl.style.display = "none"; msgEl.textContent = ""; linksEl.textContent = "";
    if (!SVC) {
      setState("belum ditetapkan", "bad");
      msgEl.textContent = "Tetapkan environment variable PACKAGE_SERVICE_URL pada aplikasi utama (contoh: https://go4travel-packages.onrender.com).";
      return;
    }
    setState("menghubungi servis... (jika servis sedang tidur, ia boleh ambil sehingga 1 minit)", "wait");
    var ctl = new AbortController();
    var timer = setTimeout(function () { ctl.abort(); }, 90000);
    fetch(SVC + "/packages", { signal: ctl.signal })
      .then(function (r) { if (!r.ok) throw new Error("HTTP " + r.status); return r.json(); })
      .then(function (data) {
        clearTimeout(timer);
        setState("HIDUP - " + data.count + " pakej diterima daripada Package Service", "ok");
        data.packages.forEach(function (p) {
          var tr = document.createElement("tr");
          var td = document.createElement("td");
          var img = document.createElement("img");
          img.className = "cover"; img.alt = "";
          if (p.images && p.images.length) img.src = CTX + "/files/" + p.images[0];
          td.appendChild(img); tr.appendChild(td);
          cell(tr, p.packageId); cell(tr, p.name); cell(tr, p.destination); cell(tr, p.duration);
          cell(tr, Number(p.price).toFixed(2)); cell(tr, p.availableSlots); cell(tr, p.status);
          tbody.appendChild(tr);
        });
        tbl.style.display = data.count ? "" : "none";
        var a = document.createElement("a"); a.href = SVC + "/packages"; a.target = "_blank"; a.textContent = SVC + "/packages";
        var b = document.createElement("a"); b.href = SVC + "/health"; b.target = "_blank"; b.textContent = SVC + "/health";
        linksEl.appendChild(document.createTextNode("JSON mentah: ")); linksEl.appendChild(a);
        linksEl.appendChild(document.createTextNode("  |  ")); linksEl.appendChild(b);
      })
      .catch(function (e) {
        clearTimeout(timer);
        setState("TIDAK DAPAT DIHUBUNGI", "bad");
        msgEl.textContent = "Ralat: " + e.message + ". Semak PACKAGE_SERVICE_URL dan pastikan Package Service sedang hidup di Render.";
      });
  }
  document.getElementById("reload").addEventListener("click", load);
  load();
})();
</script>
</body>
</html>
