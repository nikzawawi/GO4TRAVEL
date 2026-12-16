<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Package Details | Go4Travel</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">

    <style>
        body { font-family: 'Inter', sans-serif; }
        .gallery-thumb { transition: border-color .15s ease, opacity .15s ease; }
        .gallery-thumb:hover { opacity: .85; }
    </style>
</head>

<body class="bg-[#F5F7FA] text-slate-800 antialiased">

    <%
        com.go4travel.domain.TravelPackage tp = (com.go4travel.domain.TravelPackage) request.getAttribute("pkg");
        boolean packageAvailable = tp != null;
        String destination = tp.getDestination() == null ? "" : com.go4travel.util.Html.esc(tp.getDestination());
        String category = tp.getCategory().equals("All") ? "Cultural" : tp.getCategory();
        String itinerary = com.go4travel.util.Html.esc(tp.getItinerary());
        String accommodation = com.go4travel.util.Html.esc(tp.getAccommodation());
        String transportation = com.go4travel.util.Html.esc(tp.getTransportation());
        String duration = com.go4travel.util.Html.esc(tp.getDuration());
        int availableSlots = tp.getAvailableSlots();
        double price = tp.getPrice();
        double depositAmount = tp.getDepositAmount();
        String departureDateText = com.go4travel.util.Html.date(tp.getDepartureDate());
        String returnDateText = com.go4travel.util.Html.date(tp.getReturnDate());
        boolean expired = tp.isBookingClosed();
        boolean full = availableSlots <= 0;
        java.util.List<String> uploadedPics = tp.getImageUrls();      // photos uploaded by staff (if any)
        String[] gallery = uploadedPics.isEmpty()
            ? new String[] { tp.getImageUrl(),
                "https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?auto=format&fit=crop&w=1200&q=85",
                "https://images.unsplash.com/photo-1513407030348-c983a97b98d8?auto=format&fit=crop&w=1200&q=85" }
            : uploadedPics.toArray(new String[0]);
    %>

    <header class="bg-white border-b border-slate-200 sticky top-0 z-40">
        <div class="max-w-[1200px] mx-auto px-6 h-16 flex items-center justify-between">
            <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="flex items-center gap-2.5">
                <div class="w-9 h-9 bg-[#0B2D4D] rounded-lg flex items-center justify-center">
                    <i data-lucide="plane" class="w-4 h-4 text-[#C9962C]"></i>
                </div>
                <div>
                    <p class="font-bold text-[#0B2D4D] text-lg leading-none tracking-tight">Go4Travel</p>
                    <p class="text-[10px] text-slate-400">by Al-Alamiyyah</p>
                </div>
            </a>

            <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=list" class="text-sm text-slate-600 hover:text-[#0B2D4D] flex items-center gap-1.5">
                <i data-lucide="arrow-left" class="w-4 h-4"></i>
                Back to packages
            </a>
        </div>
    </header>

    <main class="max-w-[1000px] mx-auto px-6 py-8">

        <% if (!packageAvailable) { %>
            <div class="rounded-2xl bg-white border border-slate-200 p-10 text-center text-slate-500">
                Package not found.
            </div>
        <% } else { %>

        <div class="rounded-2xl bg-white border border-slate-200 shadow-sm overflow-hidden">

            <!-- Hero image -->
            <div class="relative h-64">
                <img id="heroImg"
                     src="<%= gallery[0] %>"
                     class="w-full h-full object-cover"
                     alt="<%= destination %>">

                <div class="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent"></div>

                <div class="absolute bottom-5 left-6 text-white">
                    <span class="rounded-full bg-[#C9962C] px-3 py-1 text-xs font-semibold">
                        <%= category %>
                    </span>
                    <h1 class="text-3xl font-bold mt-2"><%= destination %></h1>
                </div>
            </div>

            <!-- Image gallery -->
            <div class="px-6 pt-4">
                <div class="flex gap-2 flex-wrap">
                    <% for (int i = 0; i < gallery.length; i++) { %>
                        <button type="button"
                                onclick="changeHeroImage(this, '<%= gallery[i] %>')"
                                class="gallery-thumb h-16 w-24 overflow-hidden rounded-lg border-2 <%= i == 0 ? "border-[#C9962C]" : "border-slate-200" %>">
                            <img src="<%= gallery[i] %>" alt="Package image <%= i + 1 %>"
                                 class="h-full w-full object-cover">
                        </button>
                    <% } %>
                </div>
            </div>

            <div class="p-6 grid md:grid-cols-3 gap-6">

                <!-- Package information -->
                <div class="md:col-span-2 space-y-5">

                    <div>
                        <h3 class="font-semibold text-[#0B2D4D] mb-2 flex items-center gap-2">
                            <i data-lucide="map" class="w-4 h-4 text-[#C9962C]"></i>
                            Itinerary
                        </h3>
                        <p class="text-sm text-slate-600 leading-relaxed whitespace-pre-line"><%= itinerary %></p>
                    </div>

                    <div class="grid sm:grid-cols-2 gap-4">

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Accommodation</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="bed" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= accommodation %>
                            </p>
                        </div>

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Transportation</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="bus" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= transportation %>
                            </p>
                        </div>

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Duration</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="calendar" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= com.go4travel.util.Html.days(tp.getDuration()) %>
                            </p>
                        </div>

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Available Slots</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="users" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= availableSlots %>
                            </p>
                        </div>

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Departure</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="plane-takeoff" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= departureDateText %>
                            </p>
                        </div>

                        <div class="rounded-xl bg-slate-50 p-4">
                            <p class="text-xs text-slate-400 mb-1">Return</p>
                            <p class="text-sm font-medium text-[#0B2D4D] flex items-center gap-2">
                                <i data-lucide="plane-landing" class="w-4 h-4 text-[#C9962C]"></i>
                                <%= returnDateText %>
                            </p>
                        </div>

                    </div>
                </div>

                <!-- Booking summary -->
                <aside class="rounded-xl border border-slate-200 p-5 h-fit">
                    <p class="text-sm text-slate-400">Price per person</p>
                    <p class="text-3xl font-bold text-[#0B2D4D] mb-1">
                        MYR <%= String.format("%,.2f", price) %>
                    </p>
                    <p class="text-xs text-slate-500 mb-4">
                        Deposit: MYR <%= String.format("%,.2f", depositAmount) %>
                    </p>

                    <% if (expired) { %>
                        <div class="rounded-lg bg-slate-100 border border-slate-300 px-4 py-3 text-sm text-slate-600 text-center">
                            Booking for this trip is closed (less than 30 days before departure).
                        </div>
                    <% } else if (full) { %>
                        <div class="rounded-lg bg-red-50 border border-red-200 px-4 py-3 text-sm text-red-700 text-center">
                            Fully booked.
                        </div>
                    <% } else { %>
       <button type="button"
            onclick="window.location.href='${pageContext.request.contextPath}/BookingHandler?action=form&id=<%= tp.getPackageID() %>'"
            class="block w-full text-center rounded-lg bg-[#0B2D4D] px-4 py-3 text-sm font-semibold text-white hover:bg-[#0d3660]">
        Book Now
    </button>
                    <% } %>

                    <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=itinerary&id=<%= tp.getPackageID() %>" class="block text-center text-sm font-medium text-[#C9962C] mt-3 hover:underline">View full itinerary notes</a>
                    <p class="text-xs text-slate-400 text-center mt-3">
                        Secure your seat with a deposit
                    </p>
                </aside>

            </div>
        </div>
        <% } %>

    </main>

    <script>
        lucide.createIcons();

        function changeHeroImage(button, imageUrl) {
            document.getElementById("heroImg").src = imageUrl;

            document.querySelectorAll(".gallery-thumb").forEach(function (thumb) {
                thumb.classList.remove("border-[#C9962C]");
                thumb.classList.add("border-slate-200");
            });

            button.classList.remove("border-slate-200");
            button.classList.add("border-[#C9962C]");
        }

    </script>

</body>
</html>
