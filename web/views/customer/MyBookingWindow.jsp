<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.*, java.time.*, java.time.format.DateTimeFormatter, java.net.URLEncoder" %>
<%!
    // ---------- Model dummy ----------
    public static class Bk {
        int id; String dest; String img;
        LocalDate bookingDate, depart, ret;
        int pax;
        double total, balance, paid;
        String status, payStatus;
        double refundAmount; String refundStatus; String staffNote;
        boolean rated;
        String flightPNR, hotelName, hotelRoom, hotelAddress, flightDetails, tripNote;
        boolean hasTicket;
        List<String[]> travelers = new ArrayList<String[]>();
    }

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH);

    private String fmt(LocalDate d) { return d == null ? "-" : d.format(FMT); }
    private String rm(double v) { return new DecimalFormat("#,##0.00").format(v); }
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String js(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("'", "\\'").replace("\"", "&quot;");
    }
    private String stars(int n) { StringBuilder sb = new StringBuilder(); for (int k = 0; k < n; k++) sb.append("\u2605"); return sb.toString(); }
    private String emptyToNull(String s) { return (s == null || s.trim().isEmpty()) ? null : s; }
    private String nl2br(String s) { return esc(s).replace("\n", "<br>"); }
    private String dash(String s) { return (s == null || s.isEmpty()) ? "-" : esc(s); }

    private String statusBadge(String s) {
        if ("Awaiting Payment".equals(s)) return "bg-blue-50 text-blue-700 border-blue-200";
        if ("Pending Approval".equals(s) || "Balance Review".equals(s)) return "bg-amber-50 text-amber-700 border-amber-200";
        if ("Approved".equals(s) || "Confirmed".equals(s) || "Paid".equals(s)) return "bg-emerald-50 text-emerald-700 border-emerald-200";
        if ("Rejected".equals(s)) return "bg-red-50 text-red-700 border-red-200";
        return "bg-slate-100 text-slate-600 border-slate-200";
    }
    private String payBadge(String s) {
        if ("Pending".equals(s)) return "bg-amber-50 text-amber-700 border-amber-200";
        if ("Partial".equals(s)) return "bg-blue-50 text-blue-700 border-blue-200";
        if ("Paid".equals(s) || "Verified".equals(s)) return "bg-emerald-50 text-emerald-700 border-emerald-200";
        if ("Rejected".equals(s)) return "bg-red-50 text-red-700 border-red-200";
        return "bg-slate-100 text-slate-600 border-slate-200";
    }

    // Polisi refund: {peratus, jumlah, hariBaki (-1 jika tiada tarikh)}
    private double[] refundPolicy(LocalDate depart, double paid, LocalDate today) {
        if (depart == null) return new double[]{0, 0, -1};
        long days = java.time.temporal.ChronoUnit.DAYS.between(today, depart);
        int pct = days >= 60 ? 75 : 50;
        return new double[]{pct, paid * pct / 100.0, days};
    }

%>
<%
    LocalDate today = LocalDate.now();
    List<Bk> bookings = new ArrayList<Bk>();
    List<com.go4travel.domain.Booking> real = (List<com.go4travel.domain.Booking>) request.getAttribute("bookings");
    Map<Integer, List<com.go4travel.domain.Traveler>> tvMap = (Map<Integer, List<com.go4travel.domain.Traveler>>) request.getAttribute("travelersByBooking");
    Map<Integer, String> noteMap = (Map<Integer, String>) request.getAttribute("notesByPackage");
    Set<Integer> ratedIds = (Set<Integer>) request.getAttribute("ratedIds");
    for (com.go4travel.domain.Booking rb : real) {
        Bk b = new Bk();
        b.id = rb.getBookingID(); b.dest = rb.getDestination();
        com.go4travel.domain.TravelPackage tmp = new com.go4travel.domain.TravelPackage(); tmp.setDestination(rb.getDestination());
        b.img = tmp.getImageUrl();
        b.bookingDate = rb.getBookingDate() == null ? null : new java.sql.Date(rb.getBookingDate().getTime()).toLocalDate();
        b.depart = rb.getDepartDate() == null ? null : new java.sql.Date(rb.getDepartDate().getTime()).toLocalDate();
        b.ret = rb.getReturnDate() == null ? null : new java.sql.Date(rb.getReturnDate().getTime()).toLocalDate();
        b.pax = rb.getTotalPax(); b.total = rb.getTotalAmount(); b.balance = rb.getBalanceDue(); b.paid = rb.getAmountPaid();
        b.status = rb.getStatus(); b.payStatus = rb.getPaymentStatus();
        b.refundAmount = rb.getRefundAmount(); b.refundStatus = rb.getRefundStatus();
        if ("Rejected".equals(rb.getStatus())) { String rj = emptyToNull(rb.getStaffRejectReason()); b.staffNote = rj == null ? "Your payment proof could not be verified. Please upload a new, clearer receipt." : rj + "."; }
        else if ("Cancelled".equals(rb.getStatus())) {
            if (rb.isCancelledByStaff()) {
                String why = emptyToNull(rb.getStaffCancelReason());
                b.staffNote = why == null ? "Cancelled by Al-Alamiyyah staff." : "Cancelled by Al-Alamiyyah staff. Reason: " + why + ".";
            } else b.staffNote = "Cancelled by customer.";
        }
        b.rated = ratedIds.contains(rb.getBookingID());
        // trip details are shown to the customer only after staff have sent them
        boolean tripSent = rb.isTripSent();
        b.flightPNR = tripSent ? emptyToNull(rb.getFlightPNR()) : null;
        b.hotelRoom = tripSent ? emptyToNull(rb.getHotelRoomNo()) : null;
        b.flightDetails = (!tripSent || emptyToNull(rb.getBusNo()) == null) ? null : "Bus No: " + rb.getBusNo();
        b.tripNote = tripSent ? emptyToNull(noteMap.get(rb.getPackageID())) : null;
        for (com.go4travel.domain.Traveler t : tvMap.get(rb.getBookingID())) {
            b.travelers.add(new String[]{t.getFullName(), t.getIcNo(), t.getPassportNo(), t.getNationality(), com.go4travel.util.Html.date(t.getDateOfBirth()),
                t.getGender(), t.getReligion(), com.go4travel.util.Html.date(t.getPassportExpiryDate()), t.getPhoneNo(), t.getOccupation(),
                t.getKinName(), t.getKinRelationship(), t.getKinPhoneNo()});
        }
        bookings.add(b);
    }
    String flashMsg = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings | Go4Travel</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- External project stylesheet -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">

    <style>
        body { font-family: 'Inter', sans-serif; }
    </style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">

    <!-- ================= HEADER ================= -->
    <header class="sticky top-0 z-40 border-b border-slate-200 bg-white/95 backdrop-blur">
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
                            <p class="text-sm font-semibold text-[#0B2D4D]"><%= com.go4travel.util.Html.esc(request.getAttribute("custName")) %></p>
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
    <main class="mx-auto max-w-[1000px] px-4 py-6 sm:px-6 lg:py-8">
        <h1 class="mb-1 text-2xl font-bold text-[#0B2D4D]">My Bookings</h1>
        <p class="mb-6 text-sm text-slate-500">Track and manage all your travel bookings.</p>

        <!-- Flash message (dummy, diisi oleh JavaScript) -->
        <div id="flash" class="mb-5 <%= flashMsg == null ? "hidden " : "" %>rounded-lg border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700"><%= flashMsg == null ? "" : esc(flashMsg) %></div>

        <% if (bookings.isEmpty()) { %>
            <div class="rounded-2xl border border-slate-200 bg-white p-10 text-center text-slate-500">
                You have no bookings yet. <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="font-medium text-[#C9962C] hover:underline">Browse packages</a>
            </div>
        <% } else { %>
        <div class="space-y-4">
            <% for (Bk b : bookings) {
                   boolean paidOk = b.status.equals("Approved") || b.status.equals("Paid") || b.status.equals("Confirmed");
                   LocalDate tripEnd = b.ret != null ? b.ret : b.depart;
                   boolean tripPassed = tripEnd != null && tripEnd.isBefore(today);
                   boolean isDone = paidOk && tripPassed;
                   boolean isCancelled = b.status.equalsIgnoreCase("Cancelled");
                   boolean alreadyDeparted = b.depart != null && b.depart.isBefore(today);
                   boolean canCancel = !isCancelled && !alreadyDeparted
                                    && (b.depart == null || java.time.temporal.ChronoUnit.DAYS.between(today, b.depart) >= 30);
                   boolean fullyPaid = b.payStatus.equals("Paid") || isCancelled;
                   boolean balanceStage = (b.status.equals("Approved") || b.status.equals("Confirmed")) && b.balance > 0;
                   boolean hasTrip = (b.flightPNR != null) || (b.flightDetails != null) || (b.hotelRoom != null)
                                  || (b.hotelName != null) || (b.tripNote != null) || b.hasTicket;
                   double[] pol = refundPolicy(b.depart, b.paid, today);
            %>
            <div class="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
                <div class="flex flex-col sm:flex-row">
                    <img src="<%= esc(b.img) %>" class="h-32 object-cover sm:h-auto sm:w-44" alt="">
                    <div class="flex-1 p-5">

                        <div class="flex items-start justify-between gap-4">
                            <div>
                                <h3 class="font-semibold text-[#0B2D4D]"><%= esc(b.dest) %></h3>
                                <p class="mt-0.5 text-xs text-slate-400">Booking #<%= b.id %> · <%= fmt(b.bookingDate) %> · <%= b.pax %> pax</p>
                            </div>
                            <span class="shrink-0 rounded-full border px-2.5 py-1 text-xs <%= statusBadge(b.status) %>"><%= esc(b.status) %></span>
                        </div>

                        <div class="mt-3 flex flex-wrap items-center gap-x-6 gap-y-1 text-sm">
                            <span class="text-slate-500">Total: <span class="font-semibold text-[#0B2D4D]">MYR <%= rm(b.total) %></span></span>
                            <span class="text-slate-500">Balance: <span class="font-semibold text-[#0B2D4D]">MYR <%= rm(b.balance) %></span></span>
                            <span class="rounded-full border px-2 py-0.5 text-xs <%= payBadge(b.payStatus) %>"><%= esc(b.payStatus) %></span>
                        </div>

                        <% if (b.status.equals("Awaiting Payment")) { %>
                        <div class="mt-3 rounded-xl border border-blue-200 bg-blue-50 p-4">
                            <p class="flex items-center gap-1.5 text-xs font-semibold text-blue-800"><i data-lucide="info" class="h-3.5 w-3.5"></i> This booking is not confirmed yet</p>
                            <p class="mt-1 text-xs text-blue-700">Your seat is reserved but the booking only counts once you <strong>upload your payment receipt</strong> and our staff approves it. Please upload your receipt below.</p>
                        </div>
                        <% } %>

                        <% if (b.status.equals("Rejected")) { %>
                        <div class="mt-3 rounded-xl border border-red-200 bg-red-50 p-4">
                            <p class="flex items-center gap-1.5 text-xs font-semibold text-red-700"><i data-lucide="alert-circle" class="h-3.5 w-3.5"></i> Payment proof was rejected</p>
                            <% if (b.staffNote != null && !b.staffNote.trim().isEmpty()) { %>
                                <p class="mt-1 text-xs text-red-700"><span class="font-medium">Reason from staff:</span> <%= esc(b.staffNote) %></p>
                            <% } else { %>
                                <p class="mt-1 text-xs text-red-700">Your payment proof could not be verified.</p>
                            <% } %>
                            <p class="mt-1 text-xs text-red-600">What to do: please re-check your payment and <strong>upload a clearer / correct receipt</strong> using the button below. If you think this is a mistake, contact us at +6018-3813938.</p>
                        </div>
                        <% } %>

                        <% if (isCancelled) { %>
                        <div class="mt-3 rounded-xl border border-slate-300 bg-slate-50 p-4">
                            <p class="flex items-center gap-1.5 text-xs font-semibold text-slate-700"><i data-lucide="x-circle" class="h-3.5 w-3.5"></i> This booking has been cancelled</p>
                            <% if (b.staffNote != null && !b.staffNote.trim().isEmpty()) { %>
                                <p class="mt-1 text-xs text-slate-600"><span class="font-medium">Reason:</span> <%= esc(b.staffNote) %></p>
                            <% } %>
                            <% if (b.refundAmount > 0) { %>
                                <p class="mt-1 text-xs text-slate-600">
                                    A refund of <strong>MYR <%= rm(b.refundAmount) %></strong>
                                    <% if ("Refunded".equals(b.refundStatus)) { %>
                                        has been <span class="font-semibold text-emerald-700">completed</span> to your registered bank account.
                                    <% } else { %>
                                        is <span class="font-semibold text-amber-700">being processed</span> to your registered bank account. We will contact you shortly.
                                    <% } %>
                                </p>
                            <% } %>
                            <p class="mt-1 text-xs text-slate-500">For any questions, contact us at +6018-3813938.</p>
                        </div>
                        <% } %>

                        <% if (hasTrip) { %>
                        <div class="mt-3 rounded-xl border border-[#0B2D4D]/10 bg-[#0B2D4D]/[0.03] p-4">
                            <p class="mb-2 flex items-center gap-1.5 text-xs font-semibold text-[#0B2D4D]"><i data-lucide="plane" class="h-3.5 w-3.5 text-[#C9962C]"></i> Your Trip Details</p>
                            <div class="grid gap-x-6 gap-y-1.5 text-xs sm:grid-cols-2">
                                <% if (b.flightPNR != null) { %><div><span class="text-slate-400">Flight PNR:</span> <span class="font-medium text-[#0B2D4D]"><%= esc(b.flightPNR) %></span></div><% } %>
                                <% if (b.hotelName != null) { %><div><span class="text-slate-400">Hotel:</span> <span class="font-medium text-[#0B2D4D]"><%= esc(b.hotelName) %></span></div><% } %>
                                <% if (b.hotelRoom != null) { %><div><span class="text-slate-400">Hotel Room:</span> <span class="font-medium text-[#0B2D4D]"><%= esc(b.hotelRoom) %></span></div><% } %>
                            </div>
                            <% if (b.hotelAddress != null) { %>
                                <p class="mt-2 text-xs"><span class="text-slate-400">Hotel Address:</span> <span class="text-[#0B2D4D]"><%= nl2br(b.hotelAddress) %></span>
                                    <a href="https://www.google.com/maps/search/?api=1&query=<%= URLEncoder.encode(b.hotelAddress, "UTF-8") %>" target="_blank" class="ml-1 inline-flex items-center gap-1 font-semibold text-[#C9962C] hover:underline"><i data-lucide="map-pin" class="h-3 w-3"></i> Open in Maps</a>
                                </p>
                            <% } %>
                            <% if (b.flightDetails != null) { %>
                                <p class="mt-2 text-xs"><span class="text-slate-400">Flight:</span> <span class="text-[#0B2D4D]"><%= nl2br(b.flightDetails) %></span></p>
                            <% } %>
                            <% if (b.tripNote != null) { %>
                                <p class="mt-2 text-xs"><span class="text-slate-400">Itinerary / Notes:</span><br><span class="text-[#0B2D4D]"><%= nl2br(b.tripNote) %></span></p>
                            <% } %>
                        </div>
                        <% } %>

                        <!-- Action buttons -->
                        <div class="mt-4 flex flex-wrap gap-2">
                            <a href="${pageContext.request.contextPath}/BookingHandler?action=details&booking=<%= b.id %>" class="inline-flex items-center gap-1.5 rounded-lg bg-[#0B2D4D] px-3.5 py-2 text-xs font-semibold text-white hover:bg-[#123a63]"><i data-lucide="file-text" class="h-3.5 w-3.5"></i> View / Print Details</a>
                            <a href="${pageContext.request.contextPath}/BookingHandler?action=invoice&booking=<%= b.id %>" class="rounded-lg border border-slate-200 px-3.5 py-2 text-xs font-medium text-slate-600 hover:bg-slate-50">View Invoice</a>

                            <% if (!fullyPaid) { %>
                                <a href="${pageContext.request.contextPath}/PaymentHandler?booking=<%= b.id %>" class="rounded-lg border border-slate-200 px-3.5 py-2 text-xs font-medium text-slate-600 hover:bg-slate-50"><%= balanceStage ? "Pay Balance" : "Upload Receipt" %></a>
                            <% } %>

                            <% if (isDone && !b.rated) { %>
                                <button type="button" onclick="document.getElementById('fb-<%= b.id %>').classList.toggle('hidden')" class="rounded-lg border border-[#C9962C] px-3.5 py-2 text-xs font-medium text-[#C9962C] hover:bg-[#C9962C]/5">Leave Feedback</button>
                            <% } else if (b.rated) { %>
                                <span class="flex items-center gap-1 py-2 text-xs text-emerald-600"><i data-lucide="check" class="h-3.5 w-3.5"></i> Feedback submitted</span>
                            <% } %>

                            <% if (canCancel) { %>
                                <button type="button"
                                    onclick="openCancelModal(<%= b.id %>, '<%= js(b.dest) %>', <%= b.paid %>, <%= (int) pol[0] %>, <%= pol[1] %>, <%= pol[2] < 0 ? "null" : String.valueOf((long) pol[2]) %>)"
                                    class="rounded-lg border border-red-300 bg-red-50 px-3.5 py-2 text-xs font-semibold text-red-600 hover:bg-red-100">Cancel Booking</button>
                            <% } %>
                        </div>

                        <!-- Feedback form -->
                        <% if (isDone && !b.rated) { %>
                        <form id="fb-<%= b.id %>" method="post" action="${pageContext.request.contextPath}/FeedbackHandler" class="mt-4 hidden space-y-3 rounded-xl bg-slate-50 p-4">
                            <div>
                                <label class="mb-1 block text-xs font-medium text-[#0B2D4D]">Rating</label>
                                <input type="hidden" name="bookingID" value="<%= b.id %>">
                            <select name="rating" class="w-full rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm">
                                    <% for (int i = 5; i >= 1; i--) { %>
                                        <option value="<%= i %>"><%= stars(i) %> (<%= i %>)</option>
                                    <% } %>
                                </select>
                            </div>
                            <textarea name="comment" rows="2" required placeholder="Your comment..." class="w-full rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm"></textarea>
                            <textarea name="suggestion" rows="2" required placeholder="Suggestions..." class="w-full rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm"></textarea>
                            <button type="submit" class="rounded-lg bg-[#C9962C] px-4 py-2 text-xs font-semibold text-white hover:bg-[#b8861e]">Submit Feedback</button>
                        </form>
                        <% } %>

                        <!-- Travelers -->
                        <% if (!b.travelers.isEmpty()) { %>
                        <button type="button" onclick="document.getElementById('tv-<%= b.id %>').classList.toggle('hidden')" class="mt-3 inline-flex items-center gap-1.5 text-xs font-medium text-[#0B2D4D] hover:underline">
                            <i data-lucide="users" class="h-3.5 w-3.5"></i> View / hide traveler details (<%= b.travelers.size() %>)
                        </button>
                        <div id="tv-<%= b.id %>" class="mt-3 hidden space-y-3">
                            <% for (int ti = 0; ti < b.travelers.size(); ti++) {
                                   String[] t = b.travelers.get(ti); %>
                            <div class="rounded-xl border border-slate-200 p-4">
                                <p class="mb-2 text-xs font-semibold text-[#0B2D4D]">Traveler <%= ti + 1 %>: <%= esc(t[0]) %></p>
                                <div class="grid gap-x-5 gap-y-1.5 text-xs sm:grid-cols-3">
                                    <div><span class="text-slate-400">IC:</span> <%= dash(t[1]) %></div>
                                    <div><span class="text-slate-400">Passport:</span> <%= dash(t[2]) %></div>
                                    <div><span class="text-slate-400">Nationality:</span> <%= dash(t[3]) %></div>
                                    <div><span class="text-slate-400">DOB:</span> <%= dash(t[4]) %></div>
                                    <div><span class="text-slate-400">Gender:</span> <%= dash(t[5]) %></div>
                                    <div><span class="text-slate-400">Religion:</span> <%= dash(t[6]) %></div>
                                    <div><span class="text-slate-400">Passport expiry:</span> <%= dash(t[7]) %></div>
                                    <div><span class="text-slate-400">Phone:</span> <%= dash(t[8]) %></div>
                                    <div><span class="text-slate-400">Occupation:</span> <%= dash(t[9]) %></div>
                                </div>
                                <div class="mt-2 grid gap-x-5 gap-y-1.5 border-t border-slate-100 pt-2 text-xs sm:grid-cols-3">
                                    <div><span class="text-slate-400">Next of kin:</span> <%= dash(t[10]) %></div>
                                    <div><span class="text-slate-400">Relationship:</span> <%= dash(t[11]) %></div>
                                    <div><span class="text-slate-400">Kin phone:</span> <%= dash(t[12]) %></div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>

                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>
    </main>

    <!-- ================= CANCEL MODAL ================= -->
    <div id="cancelModal" class="fixed inset-0 z-50 hidden items-center justify-center bg-black/50 p-4">
        <div class="w-full max-w-lg overflow-hidden rounded-2xl bg-white shadow-xl">
            <div class="bg-[#0B2D4D] px-6 py-4 text-white">
                <h3 class="text-lg font-bold">Cancel Booking — Refund Policy</h3>
                <p class="text-xs text-white/70" id="cm_pkg"></p>
            </div>
            <div class="space-y-4 p-6 text-sm text-slate-700">
                <p>Please read our cancellation &amp; refund policy before confirming. The refund is calculated automatically based on how many days before departure you cancel:</p>
                <table class="w-full overflow-hidden rounded-lg border border-slate-200 text-xs">
                    <thead class="bg-slate-50 text-slate-500">
                        <tr><th class="px-3 py-2 text-left">When you cancel</th><th class="px-3 py-2 text-right">Refund (of amount paid)</th></tr>
                    </thead>
                    <tbody>
                        <tr class="border-t border-slate-100"><td class="px-3 py-2">60 days or more before departure</td><td class="px-3 py-2 text-right font-semibold">75%</td></tr>
                        <tr class="border-t border-slate-100"><td class="px-3 py-2">30 – 59 days before departure</td><td class="px-3 py-2 text-right font-semibold">50%</td></tr>
                    </tbody>
                </table>
                <div class="rounded-xl border border-amber-200 bg-amber-50 p-4">
                    <p class="text-xs text-amber-700" id="cm_days"></p>
                    <p class="mt-1">Your refund for this cancellation: <span class="font-bold text-[#0B2D4D]" id="cm_refund"></span> <span class="text-slate-500" id="cm_percent"></span></p>
                    <p class="mt-1 text-xs text-slate-500">Refund (if any) will be transferred to your registered bank account after staff processing.</p>
                </div>
                <p class="text-xs text-slate-500">This action cannot be undone.</p>
            </div>
            <div class="flex gap-3 border-t border-slate-100 px-6 py-4">
                <button type="button" onclick="closeCancelModal()" class="flex-1 rounded-lg border border-slate-200 px-4 py-2.5 text-sm font-medium text-slate-600 hover:bg-slate-50">Keep Booking</button>
                <form id="cm_form" method="post" action="${pageContext.request.contextPath}/BookingHandler" class="flex-1 flex"><input type="hidden" name="action" value="cancel"><input type="hidden" name="bookingID" id="cm_bid" value="">
                <button type="submit" id="cm_confirm" class="flex-1 w-full rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700">Confirm Cancellation</button></form>
            </div>
        </div>
    </div>

    <script>
        lucide.createIcons();

        // ---------- Header dropdowns ----------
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

        // ---------- Flash message ----------
        function showFlash(msg) {
            const f = document.getElementById('flash');
            f.textContent = msg;
            f.classList.remove('hidden');
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        // ---------- Cancel modal ----------
        var currentCancelId = null;
        function openCancelModal(bid, pkg, paid, percent, refund, daysLeft) {
            currentCancelId = bid; document.getElementById('cm_bid').value = bid;
            document.getElementById('cm_pkg').textContent = pkg + ' — Booking B' + String(bid).padStart(4, '0');
            document.getElementById('cm_refund').textContent = 'MYR ' + Number(refund).toFixed(2);
            document.getElementById('cm_percent').textContent = '(' + percent + '% of MYR ' + Number(paid).toFixed(2) + ' paid)';
            document.getElementById('cm_days').textContent = (daysLeft === null)
                ? 'Departure date not set yet.'
                : (daysLeft + ' day(s) left before departure — the ' + percent + '% tier applies.');
            var m = document.getElementById('cancelModal');
            m.classList.remove('hidden'); m.classList.add('flex');
        }
        function closeCancelModal() {
            var m = document.getElementById('cancelModal');
            m.classList.add('hidden'); m.classList.remove('flex');
        }
        document.getElementById('cancelModal').addEventListener('click', function (e) {
            if (e.target === this) closeCancelModal();
        });
    </script>
</body>
</html>