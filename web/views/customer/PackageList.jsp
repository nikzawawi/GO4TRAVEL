<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.*, java.time.*, java.net.URLEncoder" %>
<%!
    private String rm(double v) {
        return new DecimalFormat("#,##0.00").format(v);
    }
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    // Sama seperti categoryOf() dalam PHP: tentukan kategori dari nama destinasi
    private String categoryOf(String dest) {
        String d = dest.toLowerCase();
        if (d.contains("umrah") || d.contains("makkah") || d.contains("madinah") || d.contains("jordan")) return "Religious";
        if (d.contains("swiss") || d.contains("maldives") || d.contains("dubai")) return "Luxury";
        if (d.contains("bali") || d.contains("kinabalu") || d.contains("nepal")) return "Adventure";
        return "Cultural";
    }
%>
<%
    LocalDate today = LocalDate.now();
    List<Object[]> all = new ArrayList<Object[]>();
    for (com.go4travel.domain.TravelPackage tp : (List<com.go4travel.domain.TravelPackage>) request.getAttribute("packages")) {
        int dur = 0;
        try { dur = Integer.parseInt(tp.getDuration().replaceAll("[^0-9].*$", "")); } catch (Exception ex) { }
        LocalDate dep = tp.getDepartureDate() == null ? null : tp.getDepartureDate().toLocalDate();
        all.add(new Object[]{tp.getPackageID(), tp.getDestination(), tp.getItinerary() == null ? "" : tp.getItinerary(), dur, tp.getPrice(),
            tp.getAvailableSlots(), dep, tp.getImageUrl()});
    }

    // ===================== CARIAN & TAPISAN =====================
    String q = request.getParameter("q");
    if (q == null) q = "";
    q = q.trim();
    String cat = request.getParameter("category");
    if (cat == null || cat.isEmpty()) cat = "All";

    List<Object[]> packages = new ArrayList<Object[]>();
    for (Object[] p : all) {
        String dest = (String) p[1];
        String itin = (String) p[2];
        if (!cat.equals("All") && !categoryOf(dest).equals(cat)) continue;
        if (!q.isEmpty()
            && !dest.toLowerCase().contains(q.toLowerCase())
            && !itin.toLowerCase().contains(q.toLowerCase())) continue;
        packages.add(p);
    }

    String[] categories = {"All", "Religious", "Cultural", "Adventure", "Luxury"};
    String qEnc = URLEncoder.encode(q, "UTF-8");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Travel Packages | Go4Travel</title>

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
                <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="rounded-lg px-4 py-2 text-sm font-medium text-[#0B2D4D] bg-slate-100">Packages</a>
                <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">My Bookings</a>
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
    <main class="mx-auto max-w-[1440px] px-4 py-6 sm:px-6 lg:px-8 lg:py-8">

        <% String _flashErr = (String) request.getAttribute("error"); if (_flashErr != null) { %>
        <div class="mb-5 rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700"><%= esc(_flashErr) %></div>
        <% } %>

        <!-- Title + search -->
        <div class="mb-6 flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
            <div>
                <h1 class="text-2xl font-bold text-[#0B2D4D]">Travel Packages</h1>
                <p class="text-sm text-slate-500">Explore our curated collection of destinations.</p>
            </div>
            <form method="get" action="${pageContext.request.contextPath}/TravelPackageHandler" class="flex items-center gap-2">
                <input type="hidden" name="action" value="list">
                <input type="hidden" name="category" value="<%= esc(cat) %>">
                <div class="relative">
                    <i data-lucide="search" class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400"></i>
                    <input name="q" value="<%= esc(q) %>" placeholder="Search destinations..."
                           class="w-full rounded-lg border border-slate-200 bg-white py-2.5 pl-9 pr-3 text-sm focus:border-[#C9962C] focus:outline-none focus:ring-2 focus:ring-[#C9962C]/30 md:w-72">
                </div>
                <button type="submit" class="rounded-lg bg-[#C9962C] px-4 py-2.5 text-sm font-semibold text-white hover:bg-[#b8861e]">Search</button>
            </form>
        </div>

        <!-- Category tabs -->
        <nav class="mb-6 flex flex-wrap gap-2">
            <% for (String c : categories) {
                   String href = request.getContextPath() + "/TravelPackageHandler?action=list&category=" + c + (q.isEmpty() ? "" : "&q=" + qEnc);
                   boolean active = cat.equals(c); %>
                <a href="<%= href %>"
                   class="rounded-lg px-4 py-2 text-sm font-medium <%= active ? "bg-[#0B2D4D] text-white" : "border border-slate-200 bg-white text-slate-600 hover:bg-slate-50" %>"><%= c %></a>
            <% } %>
        </nav>

        <!-- Package grid -->
        <% if (packages.isEmpty()) { %>
            <div class="rounded-2xl border border-slate-200 bg-white p-10 text-center text-slate-500">No packages match your search.</div>
        <% } else { %>
            <div class="grid gap-6 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
                <% for (Object[] p : packages) {
                       int id            = (Integer) p[0];
                       String dest       = (String) p[1];
                       int duration      = (Integer) p[3];
                       double price      = (Double) p[4];
                       int slots         = (Integer) p[5];
                       LocalDate depart  = (LocalDate) p[6];
                       String img        = (String) p[7];
                       boolean full      = slots <= 0;
                       boolean expired   = depart != null && java.time.temporal.ChronoUnit.DAYS.between(today, depart) < 30;
                       String pcat       = categoryOf(dest); %>
                <article class="flex flex-col overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm transition-transform hover:-translate-y-1 <%= expired ? "opacity-75" : "" %>">
                    <div class="relative h-44">
                        <img src="<%= esc(img) %>" alt="<%= esc(dest) %>" class="h-full w-full object-cover <%= expired ? "grayscale" : "" %>">
                        <div class="absolute left-3 top-3 rounded-full bg-white/90 px-3 py-1 text-xs font-semibold text-slate-700"><%= esc(pcat) %></div>
                        <% if (expired) { %>
                            <div class="absolute right-3 top-3 rounded-full bg-slate-700 px-3 py-1 text-xs font-semibold text-white">Booking closed</div>
                        <% } else if (full) { %>
                            <div class="absolute right-3 top-3 rounded-full bg-red-500 px-3 py-1 text-xs font-semibold text-white">Fully Booked</div>
                        <% } else { %>
                            <div class="absolute right-3 top-3 rounded-full bg-[#C9962C] px-3 py-1 text-xs font-semibold text-white"><%= slots %> slots left</div>
                        <% } %>
                    </div>

                    <div class="flex flex-1 flex-col p-5">
                        <h3 class="text-lg font-semibold text-[#0B2D4D]"><%= esc(dest) %></h3>
                        <div class="mt-2 flex items-center gap-3 text-sm text-slate-500">
                            <span class="flex items-center gap-1 text-amber-500"><i data-lucide="star" class="h-4 w-4"></i> 4.8</span>
                            <span class="flex items-center gap-1"><i data-lucide="calendar" class="h-4 w-4"></i> <%= duration %> Days</span>
                        </div>

                        <% if (expired) { %>
                            <p class="mt-2 text-xs font-semibold text-slate-500">Booking for this trip is closed (less than 30 days before departure).</p>
                        <% } %>

                        <div class="mt-auto flex items-end justify-between pt-4">
                            <div>
                                <p class="text-xs text-slate-400">per person</p>
                                <p class="text-lg font-bold text-[#0B2D4D]">MYR <%= rm(price) %></p>
                            </div>
                            <% if (expired) { %>
                                <span class="cursor-not-allowed rounded-lg bg-slate-200 px-4 py-2 text-sm font-semibold text-slate-500">Expired</span>
                            <% } else { %>
                                <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=detail&id=<%= id %>" class="rounded-lg bg-[#0B2D4D] px-4 py-2 text-sm font-semibold text-white hover:bg-[#123a63]">View Details</a>
                            <% } %>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>

        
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