<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    Customer cu = (Customer) request.getAttribute("customer");
    List<Booking> recent = (List<Booking>) request.getAttribute("bookings");
    List<TravelPackage> featured = (List<TravelPackage>) request.getAttribute("featured");
    Booking upcoming = (Booking) request.getAttribute("upcoming");
    int totalBookings = (Integer) request.getAttribute("totalBookings");
    double pendingPayment = (Double) request.getAttribute("pendingPayment");
    boolean profileComplete = (Boolean) request.getAttribute("profileComplete");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Dashboard | Go4Travel</title>

    <!-- Tailwind is retained from the original dashboard design -->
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
                <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="rounded-lg px-4 py-2 text-sm font-medium text-[#0B2D4D] bg-slate-100">Home</a>
                <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">Packages</a>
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

    <main id="home" class="mx-auto max-w-[1440px] px-4 py-6 sm:px-6 lg:px-8 lg:py-8">

        <% if (!profileComplete) { %>
        <div class="mb-6 rounded-2xl border border-amber-200 bg-amber-50 p-5">
            <div class="flex items-start gap-3">
                <div class="mt-0.5 flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-amber-100 text-amber-700">
                    <i data-lucide="alert-triangle" class="h-5 w-5"></i>
                </div>
                <div class="flex-1">
                    <p class="font-semibold text-amber-800">Complete your profile before booking</p>
                    <p class="mt-1 text-sm text-amber-700">Please update your phone number and passport details before making a booking.</p>
                    <a href="${pageContext.request.contextPath}/ManageProfileHandler" class="mt-3 inline-flex items-center gap-1.5 rounded-lg bg-amber-600 px-4 py-2 text-sm font-semibold text-white hover:bg-amber-700">
                        <i data-lucide="user" class="h-4 w-4"></i> Complete Profile
                    </a>
                </div>
            </div>
        </div>
        <% } %>

        <section class="relative mb-8 overflow-hidden rounded-3xl bg-[#0B2D4D]">
            <div class="absolute -left-20 -top-24 h-72 w-72 rounded-full bg-white/5"></div>
            <div class="absolute -bottom-24 -right-14 h-64 w-64 rounded-full bg-[#C9962C]/10"></div>
            <div class="relative grid gap-8 p-6 sm:p-10 lg:grid-cols-[1.2fr_0.8fr] lg:p-12">
                <div>
                    <p class="mb-3 inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-3 py-1 text-xs font-semibold uppercase tracking-[0.2em] text-white/60">Welcome Back</p>
                    <h1 class="max-w-2xl text-2xl font-extrabold leading-tight tracking-tight text-white sm:text-3xl lg:text-[2.55rem]"><%= Html.esc(cu.getName()) %></h1>
                    <p class="mt-4 max-w-2xl text-sm leading-7 text-white/70 sm:text-base">
                        Manage your bookings, track payments, and browse your favourite packages — all in one fast, tidy place.
                    </p>
                    <div class="mt-8 flex flex-wrap gap-3">
                        <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="inline-flex items-center gap-2 rounded-xl bg-[#C9962C] px-5 py-3 text-sm font-semibold text-white shadow-lg hover:bg-[#b8861e]">
                            Browse Packages <i data-lucide="arrow-right" class="h-4 w-4"></i>
                        </a>
                    </div>
                </div>
            </div>
        </section>

        <section class="mb-10 grid gap-5 md:grid-cols-3">
            <div class="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
                <div class="mb-4 flex h-11 w-11 items-center justify-center rounded-xl bg-[#0B2D4D]/[0.06] text-[#0B2D4D]">
                    <i data-lucide="plane-takeoff" class="h-5 w-5"></i>
                </div>
                <p class="text-xs font-semibold uppercase tracking-wide text-slate-400">Upcoming Trip</p>
                <% if (upcoming != null) { %>
                <p class="mt-2 text-lg font-bold text-[#0B2D4D]"><%= Html.esc(upcoming.getDestination()) %></p>
                <p class="mt-1 text-sm text-slate-500"><%= Html.date(upcoming.getDepartDate()) %></p>
                <% } else { %>
                <p class="mt-2 text-lg font-bold text-[#0B2D4D]">No upcoming trip</p>
                <p class="mt-1 text-sm text-slate-500">Book a package to get started</p>
                <% } %>
            </div>

            <div class="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
                <div class="mb-4 flex h-11 w-11 items-center justify-center rounded-xl bg-[#C9962C]/10 text-[#C9962C]">
                    <i data-lucide="receipt-text" class="h-5 w-5"></i>
                </div>
                <p class="text-xs font-semibold uppercase tracking-wide text-slate-400">Total Bookings</p>
                <p class="mt-2 text-3xl font-bold text-[#0B2D4D]"><%= totalBookings %></p>
                <p class="mt-1 text-sm text-slate-500">Your complete booking history</p>
            </div>

            <div class="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
                <div class="mb-4 flex h-11 w-11 items-center justify-center rounded-xl bg-amber-50 text-amber-600">
                    <i data-lucide="wallet" class="h-5 w-5"></i>
                </div>
                <p class="text-xs font-semibold uppercase tracking-wide text-slate-400">Pending Payment</p>
                <p class="mt-2 text-3xl font-bold text-[#0B2D4D]">RM <%= Html.rm(pendingPayment) %></p>
                <p class="mt-1 text-sm text-slate-500">Outstanding payments still due</p>
            </div>
        </section>

        <section id="packages" class="mb-10">
            <div class="mb-5 flex items-end justify-between gap-4">
                <div>
                    <h2 class="text-lg font-semibold text-[#0B2D4D]">Featured Packages</h2>
                    <p class="mt-1 text-sm text-slate-500">Curated trips selected for you</p>
                </div>
                <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="inline-flex items-center gap-1 text-sm font-medium text-[#C9962C] hover:underline">View all <i data-lucide="chevron-right" class="h-4 w-4"></i></a>
            </div>

            <div class="grid gap-5 md:grid-cols-2 xl:grid-cols-4">
                <% for (TravelPackage fp : featured) { %>
                <article class="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm transition-transform hover:-translate-y-1">
                    <div class="relative">
                        <img src="<%= Html.esc(fp.getImageUrl()) %>" alt="<%= Html.esc(fp.getDestination()) %>" class="h-44 w-full object-cover">
                        <div class="absolute bottom-3 left-3"><span class="rounded-full border border-white/10 bg-white/20 px-3 py-1 text-xs font-semibold text-white backdrop-blur"><%= fp.getAvailableSlots() %> slots left</span></div>
                    </div>
                    <div class="p-5">
                        <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-400">Package</p>
                        <h3 class="mt-2 text-lg font-bold text-[#0B2D4D]"><%= Html.esc(fp.getDestination()) %></h3>
                        <p class="mt-1 text-sm text-slate-500"><%= Html.esc(fp.getDuration()) %> journey</p>
                        <div class="mt-4 flex items-end justify-between">
                            <div><p class="text-xs text-slate-400">From</p><p class="text-2xl font-bold text-[#0B2D4D]">RM <%= Html.rm(fp.getPrice()) %></p></div>
                            <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=detail&id=<%= fp.getPackageID() %>" class="rounded-lg border border-[#0B2D4D] px-3 py-2 text-sm font-medium text-[#0B2D4D] hover:bg-[#0B2D4D] hover:text-white">Details</a>
                        </div>
                    </div>
                </article>
                <% } %>
                <% if (featured.isEmpty()) { %><p class="text-sm text-slate-400">No packages available right now.</p><% } %>
            </div>
        </section>

        <section id="bookings" class="mb-10">
            <div class="mb-5 flex items-end justify-between gap-4">
                <div>
                    <h2 class="text-lg font-semibold text-[#0B2D4D]">Recent Bookings</h2>
                    <p class="mt-1 text-sm text-slate-500">Your booking history</p>
                </div>
                <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="inline-flex items-center gap-1 text-sm font-medium text-[#C9962C] hover:underline">View all <i data-lucide="chevron-right" class="h-4 w-4"></i></a>
            </div>

            <div class="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-slate-100">
                        <thead class="bg-slate-50/60">
                            <tr>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Booking ID</th>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Package</th>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Booking Date</th>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Amount</th>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Status</th>
                                <th class="px-5 py-4 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">Action</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                            <% for (Booking rb : recent) { %>
                            <tr class="hover:bg-slate-50/60">
                                <td class="px-5 py-4 text-sm font-semibold text-[#0B2D4D]">#BK<%= rb.getBookingID() %></td>
                                <td class="px-5 py-4 text-sm text-slate-700"><%= Html.esc(rb.getDestination()) %></td>
                                <td class="px-5 py-4 text-sm text-slate-500"><%= Html.date(rb.getBookingDate()) %></td>
                                <td class="px-5 py-4 text-sm font-medium text-slate-700">RM <%= Html.rm(rb.getTotalAmount()) %></td>
                                <td class="px-5 py-4"><div class="flex flex-wrap gap-2">
                                    <span class="rounded-full border px-2.5 py-1 text-xs font-medium <%= Html.badge(rb.getStatus()) %>"><%= Html.esc(rb.getStatus()) %></span>
                                    <span class="rounded-full border px-2.5 py-1 text-xs font-medium <%= Html.badge(rb.getPaymentStatus()) %>"><%= Html.esc(rb.getPaymentStatus()) %></span>
                                </div></td>
                                <td class="px-5 py-4"><a href="${pageContext.request.contextPath}/BookingHandler?action=invoice&booking=<%= rb.getBookingID() %>" class="rounded-lg border border-slate-200 px-3 py-2 text-sm font-medium text-slate-700 hover:border-[#0B2D4D]">Invoice</a></td>
                            </tr>
                            <% } %>
                            <% if (recent.isEmpty()) { %><tr><td colspan="6" class="px-5 py-8 text-center text-sm text-slate-400">No bookings yet.</td></tr><% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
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
            var nb = document.getElementById('notif-badge'); if (nb) nb.remove();
            document.getElementById('notif-new').textContent = '0 new';
            try { fetch('${pageContext.request.contextPath}/NotificationHandler?action=customerReadAll', {credentials: 'same-origin'}); } catch (e) {}
            this.textContent = 'All caught up';
            this.disabled = true;
        });
    </script>
</body>
</html>
