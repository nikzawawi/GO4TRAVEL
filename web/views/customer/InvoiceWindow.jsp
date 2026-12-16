<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.*" %>
<%!
    // Format nombor kepada 1,234.00
    private String rm(double v) {
        return new DecimalFormat("#,##0.00").format(v);
    }
    // Escape HTML
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String dash(String s) {
        return (s == null || s.isEmpty()) ? "-" : esc(s);
    }
%>
<%
    com.go4travel.domain.Booking bk = (com.go4travel.domain.Booking) request.getAttribute("booking");
    com.go4travel.domain.Invoice inv = (com.go4travel.domain.Invoice) request.getAttribute("invoice");
    List<com.go4travel.domain.Traveler> tvList = (List<com.go4travel.domain.Traveler>) request.getAttribute("travelers");
    int bookingID = bk.getBookingID();
    String invoiceNo = inv.getInvoiceNo();
    String issuedDate = com.go4travel.util.Html.date(inv.getIssuedDate()).toUpperCase();
    String dueDate = com.go4travel.util.Html.date(bk.getDueDate()).toUpperCase();
    String customerName = bk.getCustomerName() == null ? "" : bk.getCustomerName();
    String destination = bk.getDestination() == null ? "" : bk.getDestination();
    String departDate = bk.getDepartDate() == null ? "" : com.go4travel.util.Html.date(bk.getDepartDate());
    String returnDate = bk.getReturnDate() == null ? "" : com.go4travel.util.Html.date(bk.getReturnDate());
    int totalPax = bk.getTotalPax();
    double pkgPrice = bk.getUnitPrice();
    double totalAmount = bk.getTotalAmount();
    String paymentCategory = bk.getPaymentCategory();
    double balanceDue = bk.getBalanceDue();
    String bankName = inv.getBankName();
    String bankAccName = inv.getBankAccName();
    String bankAccNo = inv.getBankAccNo();
    String paymentStatus = bk.getPaymentStatus();
    List<Object[]> discounts = new ArrayList<Object[]>();   // the schema has no discount table
    double discountTotal = 0;
    List<String[]> travelers = new ArrayList<String[]>();
    for (com.go4travel.domain.Traveler t : tvList)
        travelers.add(new String[]{t.getFullName(), t.getPassportNo(), t.getIcNo(), t.getNationality(), com.go4travel.util.Html.date(t.getDateOfBirth())});
    String success = (String) request.getAttribute("success");
    if (success == null) success = "";
    boolean cancelled = "Cancelled".equals(bk.getStatus());
    boolean inReview = bk.isInReview();
    double payNow = "Full".equals(paymentCategory) ? totalAmount : bk.getDepositTotal();
    boolean paymentVerified = "Paid".equals(paymentStatus) || cancelled || inReview;
    boolean depositApproved = bk.isDepositApproved() && balanceDue > 0;
    double grandTotal = totalAmount - discountTotal;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice <%= esc(invoiceNo) %> | Go4Travel</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- External project stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">

    <style>
        body { font-family: 'Inter', sans-serif; }
        @media print {
            .no-print { display: none !important; }
            body { background: #fff !important; }
            .sheet { box-shadow: none !important; border: none !important; }
        }
    </style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">

    <!-- ================= HEADER ================= -->
    <header class="no-print sticky top-0 z-40 border-b border-slate-200 bg-white/95 backdrop-blur">
        <div class="mx-auto flex h-16 max-w-[1440px] items-center justify-between px-4 sm:px-6 lg:px-8">
            <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="flex items-center gap-3">
                <div class="flex h-10 w-10 items-center justify-center rounded-xl bg-[#0B2D4D]">
                    <i data-lucide="plane" class="h-5 w-5 text-[#C9962C]"></i>
                </div>
                <div>
                    <p class="text-lg font-bold tracking-tight text-[#0B2D4D]">Go4Travel</p>
                    <p class="text-xs text-slate-400">by Al-Alamiyyah</p>
                </div>
            </a>

            <nav class="hidden items-center gap-1 md:flex">
                <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">Home</a>
                <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">Packages</a>
                <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="rounded-lg px-4 py-2 text-sm font-medium text-[#0B2D4D] bg-slate-100">My Bookings</a>
                <a href="${pageContext.request.contextPath}/ManageProfileHandler" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">Profile</a>
            </nav>

            <div class="flex items-center gap-2">
                <!-- Notifications -->
                <%
                    java.util.List<String[]> _alerts = (java.util.List<String[]>) request.getAttribute("alerts");
                    if (_alerts == null) _alerts = new java.util.ArrayList<String[]>();
                %>
                <div class="relative">
                    <button type="button" id="notif-toggle" class="relative flex h-9 w-9 items-center justify-center rounded-lg hover:bg-slate-100">
                        <i data-lucide="bell" class="h-5 w-5 text-slate-600"></i>
                        <% if (!_alerts.isEmpty()) { %><span id="notif-badge" class="absolute right-1 top-1 flex h-4 min-w-4 items-center justify-center rounded-full bg-[#C9962C] px-1 text-[10px] font-bold text-white"><%= _alerts.size() %></span><% } %>
                    </button>
                    <div id="notif-dropdown" class="hidden absolute right-0 top-full z-50 mt-3 w-[340px] overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl">
                        <div class="flex items-center justify-between border-b border-slate-100 px-4 py-3">
                            <p class="text-sm font-semibold text-[#0B2D4D]">Notifications</p>
                            <span id="notif-new" class="text-xs font-medium text-[#C9962C]"><%= _alerts.size() %> new</span>
                        </div>
                        <div class="max-h-72 space-y-3 overflow-y-auto px-4 py-4">
                            <% if (_alerts.isEmpty()) { %><p class="text-sm text-slate-400">No notifications.</p><% } %>
                            <% for (String[] _a : _alerts) { %>
                            <div class="rounded-xl border border-slate-100 px-3 py-3">
                                <p class="text-sm font-medium text-slate-700"><%= com.go4travel.util.Html.esc(_a[0]) %></p>
                                <p class="mt-1 text-xs text-slate-400"><%= com.go4travel.util.Html.esc(_a[1]) %></p>
                            </div>
                            <% } %>
                        </div>
                        <div class="border-t border-slate-100 p-3">
                            <button id="mark-all-read" class="w-full rounded-xl bg-slate-50 px-4 py-3 text-sm font-semibold text-[#0B2D4D] hover:bg-slate-100">Mark all as read</button>
                        </div>
                    </div>
                </div>

                <!-- Profile -->
                <div class="relative">
                    <button id="profile-toggle" class="flex items-center gap-2 rounded-lg px-3 py-1.5 hover:bg-slate-50">
                        <div class="flex h-9 w-9 items-center justify-center rounded-full bg-[#0B2D4D] text-xs font-bold text-white"><%= com.go4travel.util.Html.initials((String) request.getAttribute("custName")) %></div>
                        <div class="hidden sm:block text-left">
                            <p class="text-sm font-semibold text-[#0B2D4D]"><%= esc(customerName) %></p>
                            <p class="text-xs text-slate-400">Logged in as Customer</p>
                        </div>
                    </button>
                    <div id="profile-menu" class="hidden absolute right-0 mt-2 w-44 overflow-hidden rounded-lg border border-slate-200 bg-white shadow-lg">
                        <a href="${pageContext.request.contextPath}/ManageProfileHandler" class="block px-4 py-2 text-sm text-slate-700 hover:bg-slate-50">Profile</a>
                        <a href="${pageContext.request.contextPath}/logout" class="block border-t border-slate-100 px-4 py-2 text-sm text-red-600 hover:bg-red-50">Logout</a>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <!-- ================= MAIN ================= -->
    <main class="mx-auto max-w-[860px] px-4 py-6 sm:px-6 lg:py-8">

        <!-- Toolbar -->
        <div class="no-print mb-5 flex items-center justify-between gap-3">
            <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="inline-flex items-center gap-1.5 text-sm font-medium text-slate-600 hover:text-[#0B2D4D]">
                <i data-lucide="arrow-left" class="h-4 w-4"></i> Back to My Bookings
            </a>
            <div class="flex items-center gap-2">
                <button onclick="window.print()" class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50">
                    <i data-lucide="printer" class="h-4 w-4"></i> Print
                </button>
            </div>
        </div>

        <% if (success != null && !success.isEmpty()) { %>
        <div class="no-print mb-5 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700">
            <i data-lucide="check-circle" class="h-5 w-5"></i> <%= esc(success) %>
        </div>
        <% } %>

        <!-- Invoice sheet -->
        <div class="sheet overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
            <div class="h-2 bg-[#0B2D4D]"></div>
            <div class="p-6 sm:p-8">

                <!-- Title + logo -->
                <div class="mb-8 flex items-start justify-between">
                    <h1 class="text-4xl font-extrabold tracking-tight text-[#0B2D4D]">INVOICE</h1>
                    <div class="flex items-center gap-2.5">
                        <div class="flex h-10 w-10 items-center justify-center rounded-xl bg-[#0B2D4D]">
                            <i data-lucide="plane" class="h-5 w-5 text-[#C9962C]"></i>
                        </div>
                        <div class="text-left">
                            <p class="font-bold leading-none text-[#0B2D4D]">Al-Alamiyyah</p>
                            <p class="mt-1 text-[10px] text-slate-400">Travel &amp; Tours Sdn Bhd</p>
                        </div>
                    </div>
                </div>

                <!-- From / Invoice info -->
                <div class="mb-8 grid gap-6 sm:grid-cols-2">
                    <div>
                        <p class="mb-1 text-xs font-bold tracking-wide text-[#0B2D4D]">FROM</p>
                        <p class="text-sm font-semibold text-[#0B2D4D]">AL ALAMIYYAH TRAVEL &amp; TOURS SDN BHD</p>
                        <p class="text-xs leading-relaxed text-slate-500">
                            F-53, 1st Floor, Fiesta @ Axis Pandan,<br>
                            Jalan Cempaka, Taman Cempaka,<br>
                            68000 Ampang, Selangor
                        </p>
                        <p class="mt-1 text-xs text-slate-500">Email: alamiyyahtravel@gmail.com</p>
                        <p class="text-xs text-slate-500">Phone: +6018-3813938 / +6014-7467437</p>
                    </div>
                    <div class="sm:text-right">
                        <p class="text-sm"><span class="font-bold text-[#0B2D4D]">INVOICE NO :</span> <%= esc(invoiceNo) %></p>
                        <p class="mt-1 text-sm"><span class="font-bold text-[#0B2D4D]">INVOICE DATE :</span> <%= esc(issuedDate) %></p>
                        <p class="mt-1 text-sm text-red-600"><span class="font-bold">DUE DATE :</span> <%= esc(dueDate) %></p>
                        <div class="mt-4">
                            <p class="text-xs font-bold tracking-wide text-[#0B2D4D]">INVOICE TO</p>
                            <p class="text-sm font-semibold text-[#0B2D4D]"><%= esc(customerName.toUpperCase()) %></p>
                        </div>
                    </div>
                </div>

                <!-- Line items -->
                <div class="mb-6 overflow-x-auto">
                    <table class="w-full border border-slate-300 text-sm">
                        <thead>
                            <tr class="bg-slate-50 text-[#0B2D4D]">
                                <th class="w-20 border border-slate-300 px-3 py-2 text-left">QTY/PAX</th>
                                <th class="border border-slate-300 px-3 py-2 text-left">DETAILS</th>
                                <th class="w-28 border border-slate-300 px-3 py-2 text-right">UNIT (RM)</th>
                                <th class="w-28 border border-slate-300 px-3 py-2 text-right">AMOUNT (RM)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td class="border border-slate-300 px-3 py-3 align-top"><%= totalPax %> pax</td>
                                <td class="border border-slate-300 px-3 py-3 align-top">
                                    <p class="font-bold text-[#0B2D4D]"><%= paymentCategory.equals("Full") ? "FULL PAYMENT" : "DEPOSIT" %></p>
                                    <p class="font-bold text-[#0B2D4D]"><%= esc(destination.toUpperCase()) %></p>
                                    <% if (departDate != null && !departDate.isEmpty()) { %>
                                    <p class="mt-1 text-xs text-slate-600">Departure: <%= esc(departDate) %></p>
                                    <% } %>
                                    <% if (returnDate != null && !returnDate.isEmpty()) { %>
                                    <p class="text-xs text-slate-600">Return: <%= esc(returnDate) %></p>
                                    <% } %>
                                    <p class="mt-2 font-semibold">PACKAGE PRICE: RM <%= rm(pkgPrice) %>/person</p>
                                    <% for (Object[] d : discounts) { %>
                                    <p class="text-xs text-red-600">- <%= esc(((String) d[0]).toUpperCase()) %>: -RM <%= rm((Double) d[1]) %></p>
                                    <% } %>
                                </td>
                                <td class="border border-slate-300 px-3 py-3 text-right align-top">
                                    <%= rm(pkgPrice) %>
                                    <% for (Object[] d : discounts) { %><br><span class="text-red-600">-<%= rm((Double) d[1]) %></span><% } %>
                                </td>
                                <td class="border border-slate-300 px-3 py-3 text-right align-top">
                                    <%= rm(totalAmount) %>
                                    <% for (Object[] d : discounts) { %><br><span class="text-red-600">-<%= rm((Double) d[1]) %></span><% } %>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="3" class="border border-slate-300 px-3 py-2 text-right font-bold text-[#0B2D4D]">TOTAL AMOUNT (RM)</td>
                                <td class="border border-slate-300 bg-emerald-50 px-3 py-2 text-right font-bold text-[#0B2D4D]"><%= rm(grandTotal) %></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <!-- Travelers -->
                <% if (!travelers.isEmpty()) { %>
                <div class="mb-6 rounded-xl border border-slate-200 p-4">
                    <p class="mb-2 text-xs font-bold tracking-wide text-[#0B2D4D]">TRAVELER DETAILS (<%= travelers.size() %>)</p>
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead>
                                <tr class="text-left text-xs text-slate-400">
                                    <th class="py-1 pr-3">#</th>
                                    <th class="py-1 pr-3">Full Name</th>
                                    <th class="py-1 pr-3">Passport</th>
                                    <th class="py-1 pr-3">IC</th>
                                    <th class="py-1 pr-3">Nationality</th>
                                    <th class="py-1">DOB</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (int i = 0; i < travelers.size(); i++) {
                                       String[] tv = travelers.get(i); %>
                                <tr class="border-t border-slate-100">
                                    <td class="py-1.5 pr-3 text-slate-500"><%= i + 1 %></td>
                                    <td class="py-1.5 pr-3 font-medium text-[#0B2D4D]"><%= esc(tv[0]) %></td>
                                    <td class="py-1.5 pr-3"><%= dash(tv[1]) %></td>
                                    <td class="py-1.5 pr-3"><%= dash(tv[2]) %></td>
                                    <td class="py-1.5 pr-3"><%= dash(tv[3]) %></td>
                                    <td class="py-1.5"><%= dash(tv[4]) %></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
                <% } %>

                <!-- Bank + Terms -->
                <div class="grid gap-6 sm:grid-cols-2">
                    <div class="rounded-xl border border-slate-200 p-4">
                        <p class="mb-2 text-xs font-bold tracking-wide text-[#0B2D4D]">COMPANY ACCOUNT DETAILS</p>
                        <p class="text-sm"><span class="text-slate-500">Bank:</span> <%= esc(bankName) %></p>
                        <p class="text-sm"><span class="text-slate-500">Account Name:</span> <%= esc(bankAccName) %></p>
                        <p class="text-sm"><span class="text-slate-500">Account No:</span> <%= esc(bankAccNo) %></p>
                        <div class="mt-3 border-t border-slate-100 pt-3 text-sm">
                            <div class="flex justify-between">
                                <span class="text-slate-500">Pay now (<%= esc(paymentCategory) %>)</span>
                                <span class="font-semibold text-[#C9962C]">RM <%= rm(payNow) %></span>
                            </div>
                            <div class="flex justify-between">
                                <span class="text-slate-500">Balance later</span>
                                <span>RM <%= rm(balanceDue) %></span>
                            </div>
                        </div>
                    </div>

                    <div class="rounded-xl border border-slate-200 p-4">
                        <p class="mb-2 text-xs font-bold tracking-wide text-[#0B2D4D]">TERMS &amp; CONDITIONS</p>
                        <ul class="list-inside list-disc space-y-1 text-[11px] leading-relaxed text-slate-500">
                            <li>Payment must be made before the due date stated above.</li>
                            <li>Deposit is non-refundable once tickets &amp; ground are issued.</li>
                            <li>Full payment 45 days before departure (subject to change).</li>
                            <li>Prices may change with date/itinerary changes.</li>
                            <li>All payments go into the company account.</li>
                            <li>Customers must upload the payment slip as proof.</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <!-- Action bar -->
        <div class="no-print mt-6 flex flex-wrap gap-3">
            <% if (cancelled) { %>
                <div class="flex-1 rounded-lg border border-slate-200 bg-slate-50 px-4 py-3 text-center text-sm font-semibold text-slate-600">This booking has been cancelled</div>
            <% } else if (inReview) { %>
                <div class="flex-1 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-center text-sm font-semibold text-amber-700">Payment proof uploaded - waiting for staff verification</div>
            <% } else if (!"Paid".equals(paymentStatus) && !depositApproved) { %>
                <a href="${pageContext.request.contextPath}/PaymentHandler?booking=<%= bookingID %>" class="flex-1 rounded-lg bg-[#0B2D4D] px-4 py-3 text-center text-sm font-semibold text-white hover:bg-[#123a63]">Upload Payment Receipt</a>
            <% } else if (depositApproved) { %>
                <div class="flex-1 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-center text-sm font-semibold text-amber-700">
                    Deposit verified — balance of RM <%= rm(balanceDue) %> still due
                </div>
                <a href="${pageContext.request.contextPath}/PaymentHandler?booking=<%= bookingID %>" class="rounded-lg bg-[#0B2D4D] px-4 py-3 text-sm font-semibold text-white hover:bg-[#123a63]">Pay Balance</a>
            <% } else { %>
                <div class="flex-1 rounded-lg border border-emerald-200 bg-emerald-50 px-4 py-3 text-center text-sm font-semibold text-emerald-700">
                    Payment verified — no further action needed
                </div>
            <% } %>
            <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="rounded-lg border border-slate-200 bg-white px-4 py-3 text-sm font-medium text-slate-600 hover:bg-slate-50">Home</a>
            <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="rounded-lg border border-slate-200 bg-white px-4 py-3 text-sm font-medium text-slate-600 hover:bg-slate-50">My Bookings</a>
        </div>
    </main>

    <script>
        lucide.createIcons();

        const notifToggle = document.getElementById('notif-toggle');
        const notifDropdown = document.getElementById('notif-dropdown');
        const profileToggle = document.getElementById('profile-toggle');
        const profileMenu = document.getElementById('profile-menu');

        notifToggle.addEventListener('click', function (event) {
            event.stopPropagation();
            notifDropdown.classList.toggle('hidden');
            profileMenu.classList.add('hidden');
        });

        profileToggle.addEventListener('click', function (event) {
            event.stopPropagation();
            profileMenu.classList.toggle('hidden');
            notifDropdown.classList.add('hidden');
        });

        document.addEventListener('click', function (event) {
            if (!notifDropdown.contains(event.target) && !notifToggle.contains(event.target)) {
                notifDropdown.classList.add('hidden');
            }
            if (!profileMenu.contains(event.target) && !profileToggle.contains(event.target)) {
                profileMenu.classList.add('hidden');
            }
        });

        document.getElementById('mark-all-read').addEventListener('click', function () {
            const badge = document.getElementById('notif-badge');
            if (badge) badge.remove();
            document.getElementById('notif-new').textContent = '0 new';
            try { fetch('${pageContext.request.contextPath}/NotificationHandler?action=customerReadAll', {credentials: 'same-origin'}); } catch (e) {}
            this.textContent = 'All caught up';
            this.disabled = true;
        });
    </script>
</body>
</html>