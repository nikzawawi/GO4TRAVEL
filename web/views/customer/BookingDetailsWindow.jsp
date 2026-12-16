<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    Booking b = (Booking) request.getAttribute("booking");
    TravelPackage pkg = (TravelPackage) request.getAttribute("pkg");
    Customer cu = (Customer) request.getAttribute("customer");
    List<Traveler> tvs = (List<Traveler>) request.getAttribute("travelers");
    String tripNotes = (String) request.getAttribute("tripNotes");
    String ctx = request.getContextPath();
    // flight / hotel / bus details are shown only after staff have sent them
    String tFlight = b.isTripSent() ? b.getFlightPNR() : null, tHotel = b.isTripSent() ? b.getHotelRoomNo() : null, tBus = b.isTripSent() ? b.getBusNo() : null;
    if (!b.isTripSent()) tripNotes = null;
    boolean hasTrip = (tFlight != null && !tFlight.trim().isEmpty())
                   || (tHotel != null && !tHotel.trim().isEmpty())
                   || (tBus != null && !tBus.trim().isEmpty())
                   || (tripNotes != null && !tripNotes.trim().isEmpty());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking #BK<%= b.getBookingID() %> | Go4Travel</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        @media print {
            .no-print { display: none !important; }
            body { background: #fff !important; }
            .sheet { box-shadow: none !important; border: none !important; }
            .traveler-card { break-inside: avoid; }
        }
    </style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">
<main class="mx-auto max-w-[900px] px-4 py-6 sm:px-6">

    <div class="no-print mb-4 flex items-center justify-between">
        <a href="<%= ctx %>/BookingHandler?action=myBookings" class="inline-flex items-center gap-1.5 text-sm font-medium text-slate-600 hover:text-[#0B2D4D]"><i data-lucide="arrow-left" class="h-4 w-4"></i> Back to My Bookings</a>
        <button onclick="window.print()" class="inline-flex items-center gap-1.5 rounded-lg bg-[#0B2D4D] px-4 py-2 text-sm font-semibold text-white hover:bg-[#123a63]"><i data-lucide="printer" class="h-4 w-4"></i> Print / Save PDF</button>
    </div>

    <div class="sheet overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">

        <div class="flex items-center justify-between bg-[#0B2D4D] px-6 py-5 text-white">
            <div>
                <p class="text-lg font-bold">Al-Alamiyyah Travel &amp; Tours</p>
                <p class="text-xs text-white/70">Booking Confirmation &amp; Itinerary</p>
            </div>
            <div class="text-right">
                <p class="text-xs text-white/70">Booking No.</p>
                <p class="text-2xl font-extrabold">#BK<%= b.getBookingID() %></p>
            </div>
        </div>

        <div class="space-y-6 p-6">

            <!-- Package + status -->
            <div class="grid gap-6 sm:grid-cols-2">
                <div>
                    <p class="text-[11px] font-semibold uppercase tracking-wide text-slate-400">Package</p>
                    <p class="mt-1 text-lg font-bold text-[#0B2D4D]"><%= Html.esc(b.getDestination()) %></p>
                    <p class="text-sm text-slate-500"><%= Html.days(pkg.getDuration()) %></p>
                    <div class="mt-3 flex gap-8 text-sm">
                        <div><p class="text-[11px] text-slate-400">Departure</p><p class="font-semibold text-[#0B2D4D]"><%= Html.date(b.getDepartDate()) %></p></div>
                        <div><p class="text-[11px] text-slate-400">Return</p><p class="font-semibold text-[#0B2D4D]"><%= Html.date(b.getReturnDate()) %></p></div>
                    </div>
                </div>
                <div>
                    <p class="text-[11px] font-semibold uppercase tracking-wide text-slate-400">Status &amp; Payment</p>
                    <p class="mt-1"><span class="rounded-full border px-2.5 py-1 text-xs font-medium <%= Html.badge(b.getStatus()) %>"><%= Html.esc(b.getStatus()) %></span></p>
                    <dl class="mt-3 space-y-1 text-sm">
                        <div class="flex justify-between"><dt class="text-slate-500">Total</dt><dd class="font-bold text-[#0B2D4D]">MYR <%= Html.rm(b.getTotalAmount()) %></dd></div>
                        <div class="flex justify-between"><dt class="text-slate-500">Paid</dt><dd class="font-semibold text-emerald-600">MYR <%= Html.rm(b.getAmountPaid()) %></dd></div>
                        <div class="flex justify-between"><dt class="text-slate-500">Balance</dt><dd class="font-semibold text-red-600">MYR <%= Html.rm(b.getBalanceDue()) %></dd></div>
                        <div class="flex justify-between"><dt class="text-slate-500">Balance due by</dt><dd><%= Html.date(b.getDueDate()) %></dd></div>
                    </dl>
                </div>
            </div>

            <!-- Booked by -->
            <div class="rounded-xl bg-slate-50 p-4 text-sm">
                <p class="text-[11px] font-semibold uppercase tracking-wide text-slate-400">Booked by</p>
                <p class="mt-1 font-semibold text-[#0B2D4D]"><%= Html.esc(cu.getName()) %></p>
                <p class="text-slate-500"><%= Html.esc(cu.getEmail()) %> &middot; <%= Html.dash(cu.getPhoneNo()) %></p>
                <p class="mt-1 text-xs text-slate-400">Booking date: <%= Html.dateTime(b.getBookingDate()) %> &middot; Payment plan: <%= Html.esc(b.getPaymentCategory()) %></p>
            </div>

            <!-- Travelers -->
            <div>
                <p class="mb-3 flex items-center gap-2 text-sm font-semibold text-[#0B2D4D]"><i data-lucide="users" class="h-4 w-4 text-[#C9962C]"></i> Travelers (<%= tvs.size() %>)</p>
                <% for (int i = 0; i < tvs.size(); i++) {
                       Traveler t = tvs.get(i);
                       String[][] personal = {{"Full Name", t.getFullName()}, {"Father's Name", t.getFatherName()}, {"Mother's Name", t.getMotherName()},
                           {"Grandfather Name", t.getGrandfatherName()}, {"Family Name", t.getFamilyName()}, {"Nationality", t.getNationality()},
                           {"Date of Birth", Html.date(t.getDateOfBirth())}, {"Gender", t.getGender()}, {"Religion", t.getReligion()},
                           {"Marital Status", t.getMaritalStatus()}, {"Place of Birth", t.getPlaceOfBirth()}, {"Occupation", t.getOccupation()}};
                       String[][] identity = {{"IC No.", t.getIcNo()}, {"Passport No.", t.getPassportNo()}, {"Passport Issue Date", Html.date(t.getPassportIssueDate())},
                           {"Passport Expiry Date", Html.date(t.getPassportExpiryDate())}, {"Mobile No.", t.getPhoneNo()}, {"Email", t.getEmail()}};
                       String[][] kin = {{"Name", t.getKinName()}, {"Relationship", t.getKinRelationship()}, {"IC No.", t.getKinICNo()}, {"Phone", t.getKinPhoneNo()}};
                       String[][] docs = {{"IC", t.getIcImageFile()}, {"Passport", t.getPassportImageFile()}, {"Photo", t.getPhotoImageFile()}}; %>
                <div class="traveler-card mb-4 rounded-xl border border-slate-200 p-4">
                    <p class="mb-3 font-bold text-[#0B2D4D]">Traveler <%= i + 1 %>: <%= Html.esc(t.getFullName()) %></p>

                    <p class="mb-2 text-[11px] font-bold uppercase tracking-wide text-[#C9962C]">Personal Information</p>
                    <div class="grid grid-cols-2 gap-x-6 gap-y-2 text-sm sm:grid-cols-3">
                        <% for (String[] f : personal) { %><div><p class="text-[11px] text-slate-400"><%= f[0] %></p><p class="font-medium text-[#0B2D4D] break-words"><%= Html.dash(f[1]) %></p></div><% } %>
                    </div>

                    <p class="mb-2 mt-4 text-[11px] font-bold uppercase tracking-wide text-[#C9962C]">Identity &amp; Contact</p>
                    <div class="grid grid-cols-2 gap-x-6 gap-y-2 text-sm sm:grid-cols-3">
                        <% for (String[] f : identity) { %><div><p class="text-[11px] text-slate-400"><%= f[0] %></p><p class="font-medium text-[#0B2D4D] break-words"><%= Html.dash(f[1]) %></p></div><% } %>
                    </div>
                    <div class="mt-2 text-sm"><p class="text-[11px] text-slate-400">Address</p><p class="font-medium text-[#0B2D4D]"><%= Html.dash(t.getAddress()) %></p></div>

                    <p class="mb-2 mt-4 text-[11px] font-bold uppercase tracking-wide text-[#C9962C]">Next of Kin</p>
                    <div class="grid grid-cols-2 gap-x-6 gap-y-2 text-sm sm:grid-cols-3">
                        <% for (String[] f : kin) { %><div><p class="text-[11px] text-slate-400"><%= f[0] %></p><p class="font-medium text-[#0B2D4D] break-words"><%= Html.dash(f[1]) %></p></div><% } %>
                    </div>
                    <div class="mt-2 text-sm"><p class="text-[11px] text-slate-400">Address</p><p class="font-medium text-[#0B2D4D]"><%= Html.dash(t.getKinAddress()) %></p></div>

                    <p class="mb-2 mt-4 text-[11px] font-bold uppercase tracking-wide text-[#C9962C]">Uploaded Documents</p>
                    <div class="flex flex-wrap gap-3">
                        <% for (String[] dc : docs) { %>
                        <div class="text-center">
                            <% if (dc[1] != null && !dc[1].isEmpty()) { %>
                            <a href="<%= ctx %>/files/<%= Html.esc(dc[1]) %>" target="_blank"><img src="<%= ctx %>/files/<%= Html.esc(dc[1]) %>" alt="<%= dc[0] %>" class="h-20 w-28 rounded-lg border border-slate-200 object-cover"></a>
                            <% } else { %><div class="flex h-20 w-28 items-center justify-center rounded-lg border border-dashed border-slate-300 text-[11px] text-slate-400">Not uploaded</div><% } %>
                            <p class="mt-1 text-[11px] text-slate-500"><%= dc[0] %></p>
                        </div>
                        <% } %>
                    </div>
                </div>
                <% } %>
            </div>

            <!-- Trip details & itinerary -->
            <div class="rounded-xl border border-dashed border-slate-300 p-4">
                <p class="mb-3 flex items-center gap-2 text-sm font-semibold text-[#0B2D4D]"><i data-lucide="map" class="h-4 w-4 text-[#C9962C]"></i> Trip Details &amp; Itinerary</p>
                <% if (hasTrip) { %>
                <div class="mb-3 grid gap-2 text-sm sm:grid-cols-3">
                    <% if (tFlight != null && !tFlight.trim().isEmpty()) { %><div><p class="text-[11px] text-slate-400">Flight PNR</p><p class="font-semibold text-[#0B2D4D]"><%= Html.esc(tFlight) %></p></div><% } %>
                    <% if (tHotel != null && !tHotel.trim().isEmpty()) { %><div><p class="text-[11px] text-slate-400">Hotel Room</p><p class="font-semibold text-[#0B2D4D]"><%= Html.esc(tHotel) %></p></div><% } %>
                    <% if (tBus != null && !tBus.trim().isEmpty()) { %><div><p class="text-[11px] text-slate-400">Bus No.</p><p class="font-semibold text-[#0B2D4D]"><%= Html.esc(tBus) %></p></div><% } %>
                </div>
                <% if (tripNotes != null && !tripNotes.trim().isEmpty()) { %>
                <p class="mb-1 text-[11px] font-semibold uppercase text-slate-400">Notes from our team</p>
                <p class="mb-3 text-sm text-slate-600"><%= Html.nl2br(tripNotes) %></p>
                <% } %>
                <% } else { %>
                <p class="mb-3 text-xs italic text-slate-400">Trip details (flight, hotel, room) will appear here once our staff have prepared and sent them. The default package itinerary is:</p>
                <% } %>
                <p class="text-sm leading-relaxed text-slate-600"><%= Html.nl2br(pkg.getItinerary()) %></p>
            </div>

        </div>
    </div>
</main>
<script>lucide.createIcons();</script>
</body>
</html>
