<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>

<%!
    public String getValue(String[] values, int index) {
        if (values == null ||
            index >= values.length ||
            values[index] == null ||
            values[index].trim().isEmpty()) {
            return "-";
        }

        return values[index];
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    com.go4travel.domain.TravelPackage tp = (com.go4travel.domain.TravelPackage) request.getAttribute("pkg");
    com.go4travel.handler.PendingBooking pending = (com.go4travel.handler.PendingBooking) request.getAttribute("pending");
    String destination = com.go4travel.util.Html.esc(tp.getDestination());
    String duration = com.go4travel.util.Html.esc(tp.getDuration());
    String travelPic = com.go4travel.util.Html.esc(tp.getImageUrl());
    double price = tp.getPrice();
    double depositAmount = tp.getDepositAmount();
    String paymentCategory = pending.getPaymentCategory();
    boolean selfTravel = pending.isAccountHolderTravelling();

    // ==========================================
    // TRAVELER DATA
    // ==========================================
    String[] fieldNames = {
        "fullName", "fatherName", "motherName",
        "grandfatherName", "familyName", "nationality",
        "icNo", "passportNo", "passportIssueDate",
        "passportExpiryDate", "dateOfBirth", "gender",
        "religion", "maritalStatus", "placeOfBirth",
        "occupation", "phoneNo", "email", "address",
        "kinName", "kinRelationship", "kinIcNo",
        "kinPhoneNo", "kinAddress"
    };

    String[] fieldLabels = {
        "Full Name", "Father's Name", "Mother's Name",
        "Grandfather", "Family Name", "Nationality",
        "IC No.", "Passport No.", "Passport Issue",
        "Passport Expiry", "Date of Birth", "Gender",
        "Religion", "Marital Status", "Place of Birth",
        "Occupation", "Mobile No.", "Email", "Address",
        "Next of Kin Name", "Relationship", "Next of Kin IC",
        "Next of Kin Phone", "Next of Kin Address"
    };

    Map<String,String[]> travelerData =
    new LinkedHashMap<String,String[]>();

    for(String field : fieldNames) {
        travelerData.put(field, request.getParameterValues("t_" + field + "[]"));
    }

    String[] names = travelerData.get("fullName");

    int totalPax = names == null ? 0 : names.length;

    double totalAmount = price * totalPax;

    double payNow = paymentCategory.equals("Full")
        ? totalAmount
        : depositAmount * totalPax;

    double balanceDue = totalAmount - payNow;

    String[] icFiles = request.getParameterValues("t_icImage[]");
    String[] passportFiles = request.getParameterValues("t_passportImage[]");
    String[] photoFiles = request.getParameterValues("t_photoImage[]");


%>

<!DOCTYPE html>
<html lang="en">
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Confirm Booking | Go4Travel</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>

    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap"
          rel="stylesheet">

    <style>
        body {
            font-family: 'Inter', sans-serif;
        }
    </style>

</head>

<body class="bg-[#F5F7FA] text-slate-800 antialiased">

<!-- HEADER -->
<header class="bg-white border-b border-slate-200 sticky top-0 z-40">

    <div class="max-w-[1200px] mx-auto px-6 h-16 flex items-center justify-between">

        <a href="${pageContext.request.contextPath}/CustomerHandler?action=dashboard" class="flex items-center gap-2.5">

            <div class="w-9 h-9 bg-[#0B2D4D] rounded-lg flex items-center justify-center">
                <i data-lucide="plane" class="w-4 h-4 text-[#C9962C]"></i>
            </div>

            <div>
                <p class="font-bold text-[#0B2D4D] text-lg leading-none">
                    Go4Travel
                </p>
                <p class="text-[10px] text-slate-400">
                    by Al-Alamiyyah
                </p>
            </div>

        </a>

        <form method="post" action="${pageContext.request.contextPath}/BookingHandler" style="margin:0">
            <input type="hidden" name="action" value="edit">
            <button type="submit"
           class="text-sm text-slate-600 hover:text-[#0B2D4D] flex items-center gap-1.5">

            <i data-lucide="pencil" class="w-4 h-4"></i>
            Edit details

        </button>
        </form>

    </div>

</header>


<main class="max-w-[900px] mx-auto px-6 py-8">

    <!-- PAGE HEADING -->
    <div class="mb-6 flex items-center gap-3">

        <div class="w-9 h-9 rounded-full bg-amber-100 text-amber-700 flex items-center justify-center">

            <i data-lucide="shield-check" class="w-5 h-5"></i>

        </div>

        <div>

            <h1 class="text-xl font-bold text-[#0B2D4D]">
                Please double-check your booking
            </h1>

            <p class="text-sm text-slate-500">
                Make sure every traveler detail is correct before you confirm.
            </p>

        </div>

    </div>


    <!-- PACKAGE SUMMARY -->
    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5 mb-5">

        <div class="flex items-center gap-4">

            <img src="<%= travelPic %>"
                 class="w-16 h-16 rounded-xl object-cover"
                 alt="Package">

            <div class="flex-1">

                <h2 class="font-bold text-[#0B2D4D]">
                    <%= destination %>
                </h2>

                <p class="text-sm text-slate-500">
                    <%= com.go4travel.util.Html.days(tp.getDuration()) %> ·
                    <%= totalPax %> traveler(s) ·
                    <%= selfTravel ? "You are travelling" : "Booking for others" %>
                </p>

            </div>

        </div>

    </div>


    <!-- TRAVELER DETAILS -->
    <% for(int i = 0; i < totalPax; i++) { %>

    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5 mb-4">

        <h3 class="font-semibold text-[#0B2D4D] flex items-center gap-2 mb-4">

            <i data-lucide="user" class="w-4 h-4 text-[#C9962C]"></i>

            Traveler <%= i + 1 %>

            <% if(i == 0 && selfTravel) { %>
                (You)
            <% } %>

        </h3>


        <div class="grid sm:grid-cols-3 gap-4">

            <% for(int j = 0; j < 19; j++) { %>

            <div>

                <p class="text-xs text-slate-400">
                    <%= fieldLabels[j] %>
                </p>

                <p class="text-sm font-medium text-[#0B2D4D] break-words">
                    <%= getValue(travelerData.get(fieldNames[j]),i) %>
                </p>

            </div>

            <% } %>

        </div>


        <!-- NEXT OF KIN -->
        <div class="mt-4 pt-4 border-t border-slate-100">

            <p class="text-sm font-semibold text-[#0B2D4D] mb-3">
                Next of Kin
            </p>

            <div class="grid sm:grid-cols-3 gap-4">

                <% for(int j = 19; j < 24; j++) { %>

                <div>

                    <p class="text-xs text-slate-400">
                        <%= fieldLabels[j] %>
                    </p>

                    <p class="text-sm font-medium text-[#0B2D4D] break-words">
                        <%= getValue(travelerData.get(fieldNames[j]),i) %>
                    </p>

                </div>

                <% } %>

            </div>

        </div>

        <!-- DOCUMENTS (preview of what the customer uploaded - check that they are clear and correct) -->
        <div class="mt-4 pt-4 border-t border-slate-100">

            <p class="text-sm font-semibold text-[#0B2D4D] mb-3">
                Documents (please check they are clear and correct)
            </p>

            <div class="grid grid-cols-3 gap-3">

                <%
                    String[][] documents = {
                        {"IC", getValue(icFiles,i)},
                        {"Passport", getValue(passportFiles,i)},
                        {"Passport-size Photo", getValue(photoFiles,i)}
                    };

                    for(String[] doc : documents) {
                        String dv = doc[1];
                %>

                <div>

                    <p class="text-[11px] text-slate-400 mb-1"><%= doc[0] %></p>

                    <div class="flex h-36 items-center justify-center rounded-lg border border-slate-200 bg-slate-50 text-xs text-[#0B2D4D] p-1 text-center break-all overflow-hidden">

                        <% if (dv.startsWith("data:image/")) { %>
                            <img src="<%= com.go4travel.util.Html.esc(dv) %>" alt="<%= doc[0] %>" class="max-h-full max-w-full object-contain rounded">
                        <% } else if (dv.startsWith("PDF:")) { %>
                            <div><i data-lucide="file-text" class="w-6 h-6 mx-auto mb-1 text-emerald-600"></i><%= com.go4travel.util.Html.esc(dv.substring(4)) %></div>
                        <% } else { %>
                            <span class="text-slate-400">Not uploaded</span>
                        <% } %>

                    </div>

                </div>

                <% } %>

            </div>

        </div>
    </div>

    <% } %>


    <!-- PAYMENT SUMMARY -->
    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5 mb-6">

        <h3 class="font-semibold text-[#0B2D4D] mb-3">
            Payment Summary
        </h3>

        <div class="space-y-3 text-sm">

            <div class="flex justify-between">

                <span class="text-slate-500">
                    Package price
                </span>

                <span>
                    MYR <%= String.format("%,.2f",price) %>
                    × <%= totalPax %>
                </span>

            </div>


            <div class="flex justify-between">

                <span class="text-slate-500">
                    Total amount
                </span>

                <span class="font-semibold text-[#0B2D4D]">
                    MYR <%= String.format("%,.2f",totalAmount) %>
                </span>

            </div>


            <div class="flex justify-between">

                <span class="text-slate-500">
                    Payment option
                </span>

                <span>
                    <%= paymentCategory %>
                </span>

            </div>


            <div class="flex justify-between">

                <span class="text-slate-500">
                    Pay now
                </span>

                <span class="font-semibold text-[#C9962C]">
                    MYR <%= String.format("%,.2f",payNow) %>
                </span>

            </div>


            <div class="flex justify-between">

                <span class="text-slate-500">
                    Balance later
                </span>

                <span>
                    MYR <%= String.format("%,.2f",balanceDue) %>
                </span>

            </div>

        </div>

    </div>


    <!-- CONFIRMATION BUTTONS -->
    <div class="flex flex-col sm:flex-row gap-3">

        <form method="post" action="${pageContext.request.contextPath}/BookingHandler" class="flex-1 flex"><input type="hidden" name="action" value="edit">
        <button type="submit"
                class="flex-1 text-center rounded-lg border border-slate-200 px-4 py-3 text-sm font-medium text-slate-600 hover:bg-slate-50">

            Go back &amp; edit

        </button></form>


<form method="post" action="${pageContext.request.contextPath}/BookingHandler" class="flex-1 flex"><input type="hidden" name="action" value="confirm">
<button type="submit"
        class="flex-1 rounded-lg bg-[#0B2D4D] px-4 py-3 text-sm font-semibold text-white hover:bg-[#0d3660]">

    Confirm &amp; Create Booking

</button></form>

    </div>

</main>


<script>

lucide.createIcons();


</script>

</body>
</html>
