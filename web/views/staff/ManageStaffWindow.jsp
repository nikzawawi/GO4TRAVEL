<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Manage Staff";
    String staffRole = "Staff accounts";
    String sidebarNote = "Add, reset, or remove staff logins.";
    List<Staff> staff = (List<Staff>) request.getAttribute("staffList");
    String success = (String) request.getAttribute("success");
    String error = (String) request.getAttribute("error");
    int me = (Integer) request.getAttribute("staffID");
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Manage Staff | Go4Travel</title>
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
  h1{color:var(--primary);font-size:24px;margin-bottom:6px;}
  .sub{color:#64748b;font-size:14px;margin-bottom:24px;}
  .card{background:#fff;border-radius:14px;padding:22px;box-shadow:0 4px 16px rgba(15,23,42,.05);margin-bottom:24px;}
  .card h2{font-size:16px;color:var(--primary);margin-bottom:16px;}
  label{display:block;font-size:13px;font-weight:600;color:var(--primary);margin-bottom:6px;}
  input{width:100%;padding:10px 12px;border:1px solid #e2e8f0;border-radius:9px;font-size:14px;}
  .row{display:flex;gap:16px;flex-wrap:wrap;}
  .row > div{flex:1;min-width:200px;}
  .btn{margin-top:14px;background:var(--primary);color:#fff;border:none;padding:11px 18px;border-radius:9px;font-size:14px;font-weight:600;cursor:pointer;}
  .btn:hover{background:#0B3558;}
  .btn-accent{background:var(--accent);color:#1A202C;}
  .btn-sm{padding:6px 12px;font-size:13px;margin:0;}
  .btn-danger{background:#fee2e2;color:#b91c1c;}
  table{width:100%;border-collapse:collapse;}
  th,td{padding:12px 14px;text-align:left;font-size:14px;border-bottom:1px solid #eef2f7;}
  th{background:#f8fafc;color:#475569;font-size:12px;text-transform:uppercase;letter-spacing:.04em;}
  .alert{padding:12px 16px;border-radius:10px;font-size:14px;margin-bottom:18px;}
  .alert-ok{background:#dcfce7;color:#166534;}
  .alert-err{background:#fee2e2;color:#b91c1c;}
  .inline-form{display:flex;gap:8px;align-items:center;}
  .inline-form input{width:150px;padding:7px 10px;}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <h1>Manage Staff</h1>
  <p class="sub">Add new staff logins, reset passwords, or remove accounts.</p>

  <% if (success != null) { %><div class="alert alert-ok"><%= Html.esc(success) %></div><% } %>
  <% if (error != null) { %><div class="alert alert-err"><%= Html.esc(error) %></div><% } %>

  <div class="card">
    <h2>Add New Staff</h2>
    <form method="post" action="<%= ctx %>/ManageStaffHandler">
      <input type="hidden" name="action" value="add">
      <div class="row">
        <div>
          <label>Staff ID</label>
          <input type="text" name="login" placeholder="e.g. ST004" required>
        </div>
        <div>
          <label>Password (min 6 chars)</label>
          <input type="text" name="password" placeholder="set a password" required minlength="6">
        </div>
      </div>
      <button class="btn" type="submit">Add Staff</button>
    </form>
  </div>

  <div class="card">
    <h2>Existing Staff (<%= staff.size() %>)</h2>
    <table>
      <thead><tr><th>Staff ID</th><th>No.</th><th>Reset Password</th><th></th></tr></thead>
      <tbody>
        <% for (Staff s : staff) { %>
          <tr>
            <td><strong><%= Html.esc(s.getEmail()) %></strong><%= s.getStaffID() == me ? " <span style=\"color:#16a34a;font-size:12px\">(you)</span>" : "" %></td>
            <td><%= s.getStaffID() %></td>
            <td>
              <form method="post" action="<%= ctx %>/ManageStaffHandler" class="inline-form">
                <input type="hidden" name="action" value="reset">
                <input type="hidden" name="staffID" value="<%= s.getStaffID() %>">
                <input type="text" name="password" placeholder="new password" minlength="6" required>
                <button class="btn btn-sm btn-accent" type="submit">Reset</button>
              </form>
            </td>
            <td>
              <% if (s.getStaffID() != me) { %>
                <form method="post" action="<%= ctx %>/ManageStaffHandler" onsubmit="return confirm('Delete <%= Html.js(s.getEmail()) %>?')">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="staffID" value="<%= s.getStaffID() %>">
                  <button class="btn btn-sm btn-danger" type="submit">Delete</button>
                </form>
              <% } %>
            </td>
          </tr>
        <% } %>
      </tbody>
    </table>
  </div>
</main>
</body>
</html>
