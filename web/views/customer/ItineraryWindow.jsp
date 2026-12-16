<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    TravelPackage tp = (TravelPackage) request.getAttribute("pkg");
    TripDetails details = (TripDetails) request.getAttribute("details");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Itinerary | Go4Travel</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">
    <header class="bg-white border-b border-slate-200 sticky top-0 z-40">
        <div class="max-w-[1200px] mx-auto px-6 h-16 flex items-center justify-between">
            <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="flex items-center gap-2.5">
                <div class="w-9 h-9 bg-[#0B2D4D] rounded-lg flex items-center justify-center"><i data-lucide="plane" class="w-4 h-4 text-[#C9962C]"></i></div>
                <div><p class="font-bold text-[#0B2D4D] text-lg leading-none tracking-tight">Go4Travel</p><p class="text-[10px] text-slate-400">by Al-Alamiyyah</p></div>
            </a>
            <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=detail&id=<%= tp.getPackageID() %>" class="text-sm text-slate-600 hover:text-[#0B2D4D] flex items-center gap-1.5">
                <i data-lucide="arrow-left" class="w-4 h-4"></i> Back to package
            </a>
        </div>
    </header>
    <main class="max-w-[800px] mx-auto px-6 py-8">
        <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-6">
            <h1 class="text-2xl font-bold text-[#0B2D4D]"><%= Html.esc(tp.getDestination()) %></h1>
            <p class="text-sm text-slate-500 mb-5"><%= Html.esc(tp.getPackageName()) %> &middot; <%= Html.esc(tp.getDuration()) %></p>
            <h2 class="font-semibold text-[#0B2D4D] mb-2 flex items-center gap-2"><i data-lucide="map" class="w-4 h-4 text-[#C9962C]"></i> Day-by-day itinerary</h2>
            <p class="text-sm text-slate-600 leading-relaxed"><%= Html.nl2br(tp.getItinerary()) %></p>
            <% if (details != null && details.getNotes() != null && !details.getNotes().trim().isEmpty()) { %>
            <h2 class="font-semibold text-[#0B2D4D] mt-6 mb-2 flex items-center gap-2"><i data-lucide="notebook-pen" class="w-4 h-4 text-[#C9962C]"></i> Notes from our team</h2>
            <p class="text-sm text-slate-600 leading-relaxed"><%= Html.nl2br(details.getNotes()) %></p>
            <% } %>
        </div>
    </main>
    <script>lucide.createIcons();</script>
</body>
</html>
