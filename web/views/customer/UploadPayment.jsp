<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,java.text.*" %>
<%!
  // Ganti fungsi e() dalam PHP (htmlspecialchars)
  String e(Object o) {
    if (o == null) return "";
    return o.toString().replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
  }

  String money(double d) {
    return new DecimalFormat("#,##0.00").format(d);
  }

  String pBadge(String s) {
    if ("Pending".equals(s))  return "bg-amber-50 text-amber-700 border-amber-200";
    if ("Verified".equals(s)) return "bg-emerald-50 text-emerald-700 border-emerald-200";
    if ("Rejected".equals(s)) return "bg-red-50 text-red-700 border-red-200";
    return "bg-slate-100 text-slate-600 border-slate-200";
  }
%>
<%
  com.go4travel.domain.Booking bk = (com.go4travel.domain.Booking) request.getAttribute("booking");
  int bookingID = bk.getBookingID();
  String destination = bk.getDestination() == null ? "" : bk.getDestination();
  String uploadStage = (String) request.getAttribute("uploadStage");
  double stageAmount = (Double) request.getAttribute("stageAmount");
  List<String[]> proofs = (List<String[]>) request.getAttribute("proofs");
  List<String> errors = (List<String>) request.getAttribute("errors");
  boolean rejected = (Boolean) request.getAttribute("rejected");
  String rejectNote = "";
  String success = "";
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Upload Receipt | Go4Travel</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://unpkg.com/lucide@latest"></script>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <style>body{font-family:'Inter',sans-serif}</style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">
  <header class="bg-white border-b border-slate-200 sticky top-0 z-40">
    <div class="max-w-[1200px] mx-auto px-6 h-16 flex items-center justify-between">
      <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="flex items-center gap-2.5">
        <div class="w-9 h-9 bg-[#0B2D4D] rounded-lg flex items-center justify-center"><i data-lucide="plane" class="w-4 h-4 text-[#C9962C]"></i></div>
        <div><p class="font-bold text-[#0B2D4D] text-lg leading-none tracking-tight">Go4Travel</p><p class="text-[10px] text-slate-400">by Al-Alamiyyah</p></div>
      </a>
      <a href="${pageContext.request.contextPath}/BookingHandler?action=invoice&booking=<%= bookingID %>" class="text-sm text-slate-600 hover:text-[#0B2D4D] flex items-center gap-1.5"><i data-lucide="arrow-left" class="w-4 h-4"></i> Back to invoice</a>
    </div>
  </header>

  <main class="max-w-[800px] mx-auto px-6 py-8">
    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-6 mb-6">
      <h1 class="text-xl font-bold text-[#0B2D4D] mb-1">Upload Payment Receipt</h1>
      <p class="text-sm text-slate-500 mb-4">For booking: <span class="font-medium text-[#0B2D4D]"><%= e(destination) %></span></p>

      <div class="mb-5 rounded-lg bg-[#0B2D4D]/[0.04] border border-[#0B2D4D]/10 px-4 py-3 text-sm">
        <% if ("Balance".equals(uploadStage)) { %>
          <p class="font-semibold text-[#0B2D4D]">Stage: Balance Payment</p>
          <p class="text-slate-600 mt-0.5">Your deposit was approved. Please pay the remaining balance of <strong>MYR <%= money(stageAmount) %></strong> and upload the receipt.</p>
        <% } else if ("Full".equals(uploadStage)) { %>
          <p class="font-semibold text-[#0B2D4D]">Stage: Full Payment</p>
          <p class="text-slate-600 mt-0.5">Amount to pay: <strong>MYR <%= money(stageAmount) %></strong>.</p>
        <% } else { %>
          <p class="font-semibold text-[#0B2D4D]">Stage: Deposit Payment</p>
          <p class="text-slate-600 mt-0.5">Deposit amount: <strong>MYR <%= money(stageAmount) %></strong>. You'll pay the balance after the deposit is approved.</p>
        <% } %>
      </div>

      <% if (rejected) { %>
        <div class="mb-5 rounded-lg bg-red-50 border border-red-200 px-4 py-3 text-sm text-red-700">
          <p class="font-semibold">Your previous payment proof was rejected.</p>
          <% if (rejectNote.trim().length() > 0) { %>
            <p class="mt-1"><span class="font-medium">Reason:</span> <%= e(rejectNote) %></p>
          <% } %>
          <p class="mt-1">Please upload a clearer or correct receipt below.</p>
        </div>
      <% } %>

      <% if (success.length() > 0) { %>
        <div class="mb-5 rounded-lg bg-emerald-50 border border-emerald-200 px-4 py-3 text-sm text-emerald-700"><%= e(success) %></div>
      <% } %>
      <% if (!errors.isEmpty()) { %>
        <div class="mb-5 rounded-lg bg-red-50 border border-red-200 px-4 py-3 text-sm text-red-700">
          <ul class="list-disc list-inside space-y-1">
            <% for (String er : errors) { %><li><%= e(er) %></li><% } %>
          </ul>
        </div>
      <% } %>

      <form method="post" action="${pageContext.request.contextPath}/PaymentHandler" enctype="multipart/form-data" class="space-y-4">
        <input type="hidden" name="bookingID" value="<%= bookingID %>">
        <input type="hidden" name="action" value="submit">
        <div class="grid sm:grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Payment type</label>
            <input type="text" value="<%= e(uploadStage) %> Payment" readonly class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm bg-slate-50 text-slate-500">
          </div>
          <div>
            <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Amount (MYR)</label>
            <input type="number" step="0.01" name="amount" value="<%= String.format("%.2f", stageAmount) %>" readonly class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm bg-slate-50 text-slate-500">
            <p class="mt-1 text-xs text-slate-400">This amount is fixed for this stage and will be deducted after staff approves your payment.</p>
          </div>
        </div>
        <div>
          <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Receipt file (JPG, PNG, PDF — max 5MB)</label>
          <input type="file" name="proof" accept=".jpg,.jpeg,.png,.pdf" required class="w-full text-sm text-slate-600 file:mr-4 file:rounded-lg file:border-0 file:bg-[#0B2D4D] file:px-4 file:py-2 file:text-white file:text-sm">
        </div>
        <button type="submit" class="w-full py-3 bg-[#C9962C] text-white rounded-lg text-sm font-semibold hover:bg-[#b3851f] transition-colors shadow-sm">Upload Receipt</button>
      </form>
    </div>

    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm">
      <div class="px-6 py-4 border-b border-slate-100"><h2 class="font-semibold text-[#0B2D4D]">Uploaded Receipts</h2></div>
      <% if (proofs.isEmpty()) { %>
        <div class="p-8 text-center text-slate-400 text-sm">No receipts uploaded yet.</div>
      <% } else { %>
        <div class="divide-y divide-slate-100">
          <% for (String[] pr : proofs) { %>
            <div class="px-6 py-4 flex items-center gap-4">
              <div class="w-10 h-10 rounded-lg bg-slate-100 flex items-center justify-center"><i data-lucide="file-text" class="w-5 h-5 text-slate-500"></i></div>
              <div class="flex-1 min-w-0">
                <p class="text-sm font-medium text-[#0B2D4D]"><%= e(pr[0]) %> · MYR <%= money(Double.parseDouble(pr[1])) %></p>
                <p class="text-xs text-slate-400"><%= e(pr[2]) %></p>
              </div>
              <span class="text-xs px-2.5 py-1 rounded-full border <%= pBadge(pr[3]) %>"><%= e(pr[3]) %></span>
            </div>
          <% } %>
        </div>
      <% } %>
    </div>
  </main>
  <script>lucide.createIcons();</script>
</body>
</html>