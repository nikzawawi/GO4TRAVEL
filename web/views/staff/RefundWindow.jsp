<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Refunds";
    String staffRole = "Refunds";
    String sidebarNote = "Pending refunds with bank details. Transfer then mark as done.";
    List<Booking> pending = (List<Booking>) request.getAttribute("pending");
    List<Booking> done = (List<Booking>) request.getAttribute("done");
    Map<Integer, Customer> customers = (Map<Integer, Customer>) request.getAttribute("customers");
    String success = (String) request.getAttribute("success");
    double totalPending = 0;
    for (Booking b : pending) totalPending += b.getRefundAmount();
%>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Refunds | Go4Travel Staff</title>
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
  .alert{background:#dcfce7;color:#166534;padding:10px 14px;border-radius:9px;font-size:14px;margin-bottom:16px;}
  .stat{background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 4px 14px rgba(15,23,42,.05);display:inline-block;margin-bottom:16px;}
  .stat .n{font-size:24px;font-weight:800;color:var(--primary);}
  .stat .l{font-size:12px;color:#64748b;}
  .rcard{background:#fff;border-radius:14px;padding:18px;box-shadow:0 4px 16px rgba(15,23,42,.05);margin-bottom:12px;}
  .rtop{display:flex;justify-content:space-between;flex-wrap:wrap;gap:10px}
  .amt{font-size:20px;font-weight:800;color:#b91c1c}
  .bankbox{background:#f8fafc;border:1px dashed #cbd5e1;border-radius:10px;padding:12px;margin-top:10px;font-size:13px;display:grid;grid-template-columns:1fr 1fr;gap:6px 20px}
  .bankbox .k{color:#94a3b8;font-size:11px;text-transform:uppercase}
  .btn{padding:9px 16px;border-radius:9px;border:none;font-weight:600;font-size:14px;cursor:pointer}
  .btn-primary{background:var(--primary);color:#fff}
  .btn-ghost{background:#fff;color:#475569;border:1px solid #cbd5e1;text-decoration:none;display:inline-block}
  .empty{padding:30px;text-align:center;color:#94a3b8;background:#fff;border-radius:14px}
  table{width:100%;border-collapse:collapse;background:#fff;border-radius:14px;overflow:hidden;box-shadow:0 4px 16px rgba(15,23,42,.05)}
  th,td{padding:10px 14px;text-align:left;font-size:13px;border-bottom:1px solid #eef2f7}
  th{background:#f8fafc;color:#475569;font-size:11px;text-transform:uppercase}
  .copy{font-size:11px;color:#2563eb;cursor:pointer;margin-left:6px}

</style>
</head>
<body>
<%@ include file="_sidebar.jsp" %>
<main>
  <h1>Refunds</h1>
  <p class="sub">Everything you need to process a refund is here: amount, customer contact and bank details. Transfer the money, then click "Mark as Refunded".</p>
  <% if (success != null) { %><div class="alert"><%= Html.esc(success) %></div><% } %>

  <div class="stat"><span class="n">RM <%= Html.rm(totalPending) %></span> <span class="l">&nbsp; in <%= pending.size() %> pending refund(s)</span></div>

  <h2>Pending Refunds (<%= pending.size() %>)</h2>
  <% if (pending.isEmpty()) { %>
    <div class="empty">No pending refunds. </div>
  <% } else { for (Booking r : pending) { Customer c = customers.get(r.getCustomerID());
       boolean noBank = c == null || c.getAccountNo() == null || c.getAccountNo().isEmpty(); %>
    <div class="rcard">
      <div class="rtop">
        <div>
          <strong style="font-size:15px;color:var(--primary)"><%= c == null ? "Customer" : Html.esc(c.getName()) %></strong>
          &nbsp;&middot;&nbsp; Booking #<%= r.getBookingID() %> &nbsp;&middot;&nbsp; <%= Html.dash(r.getDestination()) %>
          <div style="font-size:12px;color:#64748b;margin-top:2px"><%= c == null ? "" : Html.esc(c.getEmail()) %> &nbsp; <%= c == null ? "" : Html.esc(c.getPhoneNo()) %></div>
        </div>
        <div class="amt">RM <%= Html.rm(r.getRefundAmount()) %></div>
      </div>

      <% if (noBank) { %>
        <div class="bankbox" style="border-color:#fca5a5;background:#fef2f2">
          <div style="grid-column:1/-1;color:#b91c1c;font-weight:600">&#9888; No bank details in this customer's profile. Contact them to update before refunding.</div>
        </div>
      <% } else { %>
        <div class="bankbox">
          <div><div class="k">Bank</div><%= Html.dash(c.getBankName()) %></div>
          <div><div class="k">Account Name</div><%= Html.dash(c.getAccountName()) %></div>
          <div><div class="k">Account No.</div><span id="acc<%= r.getBookingID() %>"><%= Html.esc(c.getAccountNo()) %></span><span class="copy" onclick="copyAcc('acc<%= r.getBookingID() %>')">copy</span></div>
          <div><div class="k">Amount</div>RM <%= Html.rm(r.getRefundAmount()) %></div>
        </div>
      <% } %>

      <div style="margin-top:12px;display:flex;gap:10px;flex-wrap:wrap">
        <a class="btn btn-ghost" href="<%= ctx %>/CustomerHandler?action=detail&id=<%= r.getCustomerID() %>">View customer</a>
        <a class="btn btn-ghost" href="<%= ctx %>/BookingHandler?action=travelers&booking=<%= r.getBookingID() %>">View booking</a>
        <form method="post" action="<%= ctx %>/BookingHandler" onsubmit="return confirmRefund()" style="display:flex;flex-direction:column;gap:6px">
          <input type="hidden" name="action" value="refundDone">
          <input type="hidden" name="bookingID" value="<%= r.getBookingID() %>">
          <button class="btn btn-primary" type="submit">Mark as Refunded</button>
        </form>
      </div>
    </div>
  <% } } %>

  <h2>Recently Completed</h2>
  <% if (done.isEmpty()) { %><div class="empty">None yet.</div>
  <% } else { %>
  <table>
    <thead><tr><th>#</th><th>Customer</th><th>Package</th><th>Amount</th><th>Status</th></tr></thead>
    <tbody>
      <% for (Booking r : done) { %>
      <tr>
        <td><%= r.getBookingID() %></td>
        <td><%= Html.esc(r.getCustomerName()) %></td>
        <td><%= Html.dash(r.getDestination()) %></td>
        <td>RM <%= Html.rm(r.getRefundAmount()) %></td>
        <td><span style="background:#dcfce7;color:#166534;padding:3px 9px;border-radius:999px;font-size:11px;font-weight:600">Refunded</span></td>
      </tr>
      <% } %>
    </tbody>
  </table>
  <% } %>

  <script>
    function confirmRefund(){
      return confirm('Confirm you have transferred the refund to this customer?\n\nThe refund will be marked as completed and the customer will see it as done.');
    }
    function copyAcc(id){
      const t = document.getElementById(id).textContent;
      navigator.clipboard && navigator.clipboard.writeText(t);
    }
  </script>
</main>
</body>
</html>
