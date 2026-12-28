
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.text.SimpleDateFormat"%>

<%@page import="com.go4travel.util.Html"%>
<%
    com.go4travel.domain.Customer cu = (com.go4travel.domain.Customer) request.getAttribute("customer");
    String name = cu.getName() == null ? "" : cu.getName();
    String email = cu.getEmail() == null ? "" : cu.getEmail();
    String phoneNo = cu.getPhoneNo() == null ? "" : cu.getPhoneNo();
    String dateOfBirth = Html.iso(cu.getDateOfBirth());
    String nationality = cu.getNationality() == null ? "" : cu.getNationality();
    String passportNo = cu.getPassportNo() == null ? "" : cu.getPassportNo();
    String passportIssueDate = Html.iso(cu.getPassportIssueDate());
    String passportExpiryDate = Html.iso(cu.getPassportExpiryDate());
    String bankName = cu.getBankName() == null ? "" : cu.getBankName();
    String accountName = cu.getAccountName() == null ? "" : cu.getAccountName();
    String accountNo = cu.getAccountNo() == null ? "" : cu.getAccountNo();
    int totalBookings = (Integer) request.getAttribute("totalBookings");
    double totalSpent = (Double) request.getAttribute("totalSpent");
    String initials = Html.initials(name);
    String customerSince = Html.esc(cu.getUsername());
    String okMsg = (String) request.getAttribute("success");
    java.util.List<String> errList = (java.util.List<String>) request.getAttribute("errors");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Profile | Go4Travel</title>

    <!-- Tailwind CSS -->
    <script src="https://cdn.tailwindcss.com"></script>

    <!-- Lucide Icons -->
    <script src="https://unpkg.com/lucide@latest"></script>

    <!-- Google Fonts -->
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
                <a href="${pageContext.request.contextPath}/BookingHandler?action=myBookings" class="rounded-lg px-4 py-2 text-sm font-medium text-slate-600 hover:bg-slate-50 hover:text-[#0B2D4D]">My Bookings</a>
                <a href="${pageContext.request.contextPath}/ManageProfileHandler" class="rounded-lg px-4 py-2 text-sm font-medium text-[#0B2D4D] bg-slate-100">Profile</a>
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


    <!-- MAIN CONTENT -->
    <main class="max-w-[900px] mx-auto px-6 py-8">

        <!-- CUSTOMER PROFILE HEADER -->
        <div class="mb-6 flex items-start gap-6">

            <div class="h-20 w-20 flex-shrink-0 rounded-xl bg-[#0B2D4D] flex items-center justify-center text-white text-2xl font-bold">
                <%= initials %>
            </div>

            <div>

                <h1 class="text-xl font-bold text-[#0B2D4D]">
                    <%= name %>
                </h1>

                <p class="text-sm text-slate-500">
                    Username: <%= customerSince %>
                </p>

                <p class="mt-2 text-sm text-slate-500">
                    <%= totalBookings %> bookings · MYR
                    <%= String.format("%,.2f", totalSpent) %> spent
                </p>

            </div>

        </div>


        <!-- SUCCESS MESSAGE (DUMMY) -->
        <% if (okMsg != null) { %>
        <div id="successMessage" class="mb-5 rounded-lg bg-emerald-50 border border-emerald-200 px-4 py-3 text-sm text-emerald-700"><%= Html.esc(okMsg) %></div>
        <% } %>
        <% if (errList != null && !errList.isEmpty()) { %>
        <div class="mb-5 rounded-lg bg-red-50 border border-red-200 px-4 py-3 text-sm text-red-700"><ul class="list-disc list-inside"><% for (String _e : errList) { %><li><%= Html.esc(_e) %></li><% } %></ul></div>
        <% } %>


        <!-- PROFILE FORM -->
        <p class="mb-3 text-xs text-slate-500"><span class="text-red-500">*</span> Required field. Phone: 0123456789 &middot; Passport: A12345678 &middot; Account no.: numbers only.</p>
        <form id="profileForm" method="post" action="${pageContext.request.contextPath}/ManageProfileHandler" class="space-y-6">

            <!-- ================================= -->
            <!-- PERSONAL INFORMATION -->
            <!-- ================================= -->

            <section class="rounded-2xl bg-white border border-slate-200 shadow-sm p-6">

                <h2 class="font-semibold text-[#0B2D4D] mb-4 flex items-center gap-2">

                    <i data-lucide="user"
                       class="w-4 h-4 text-[#C9962C]"></i>

                    Personal Information

                </h2>


                <div class="grid sm:grid-cols-2 gap-4">

                    <!-- FULL NAME -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Full name <span class="text-red-500">*</span>
                        </label>

                        <input type="text"
                               name="name" style="text-transform:uppercase" oninput="this.value=this.value.toUpperCase()"
                               placeholder="As shown in passport"
                               value="<%= Html.esc(name) %>"
                               required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- EMAIL -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Email <span class="text-red-500">*</span>
                        </label>

                        <input type="email"
                               name="email"
                               placeholder="name@example.com"
                               value="<%= Html.esc(email) %>"
                               required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- PHONE -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Phone <span class="text-red-500">*</span>
                        </label>

                        <input type="text"
                               name="phoneNo"
                               value="<%= Html.esc(phoneNo) %>"
                               required inputmode="tel" maxlength="11" placeholder="0123456789" pattern="^01\d{8,9}$" title="Malaysian mobile number, e.g. 0123456789" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- DATE OF BIRTH -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Date of birth <span class="text-red-500">*</span>
                        </label>

                        <input type="date"
                               name="dateOfBirth"
                               value="<%= Html.esc(dateOfBirth) %>"
                               required max="<%= java.time.LocalDate.now() %>" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- NATIONALITY -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Nationality <span class="text-red-500">*</span>
                        </label>

                        <select name="nationality" required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20"><%= com.go4travel.util.Formats.options(com.go4travel.util.Formats.NATIONALITIES, nationality) %></select>

                    </div>

                </div>

            </section>


            <!-- ================================= -->
            <!-- PASSPORT DETAILS -->
            <!-- ================================= -->

            <section class="rounded-2xl bg-white border border-slate-200 shadow-sm p-6">

                <h2 class="font-semibold text-[#0B2D4D] mb-4 flex items-center gap-2">

                    <i data-lucide="book-open"
                       class="w-4 h-4 text-[#C9962C]"></i>

                    Passport Details

                </h2>


                <div class="grid sm:grid-cols-2 gap-4">

                    <!-- PASSPORT NUMBER -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Passport No. <span class="text-red-500">*</span>
                        </label>

                        <input type="text"
                               name="passportNo"
                               value="<%= Html.esc(passportNo) %>"
                               required maxlength="10" placeholder="A12345678" style="text-transform:uppercase" oninput="this.value=this.value.toUpperCase()" pattern="^[A-Za-z]{1,2}\d{7,8}$" title="1-2 letters followed by 7-8 digits, e.g. A12345678" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <div></div>


                    <!-- ISSUE DATE -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Issue date <span class="text-red-500">*</span>
                        </label>

                        <input type="date"
                               name="passportIssueDate"
                               value="<%= Html.esc(passportIssueDate) %>"
                               required max="<%= java.time.LocalDate.now() %>" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- EXPIRY DATE -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Expiry date <span class="text-red-500">*</span>
                        </label>

                        <input type="date"
                               name="passportExpiryDate"
                               value="<%= Html.esc(passportExpiryDate) %>"
                               required min="<%= java.time.LocalDate.now().plusDays(1) %>" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>

                </div>

            </section>


            <!-- ================================= -->
            <!-- BANK DETAILS -->
            <!-- ================================= -->

            <section class="rounded-2xl bg-white border border-slate-200 shadow-sm p-6">

                <h2 class="font-semibold text-[#0B2D4D] mb-4 flex items-center gap-2">

                    <i data-lucide="landmark"
                       class="w-4 h-4 text-[#C9962C]"></i>

                    Bank Details (for refunds)

                </h2>


                <div class="grid sm:grid-cols-3 gap-4">

                    <!-- BANK NAME -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Bank name <span class="text-red-500">*</span>
                        </label>

                        <select name="bankName" required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20"><%= com.go4travel.util.Formats.options(com.go4travel.util.Formats.BANKS, bankName) %></select>

                    </div>


                    <!-- ACCOUNT NAME -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Account name <span class="text-red-500">*</span>
                        </label>

                        <input type="text"
                               name="accountName" style="text-transform:uppercase" oninput="this.value=this.value.toUpperCase()"
                               placeholder="Name as in your bank account"
                               value="<%= Html.esc(accountName) %>"
                               required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>


                    <!-- ACCOUNT NUMBER -->
                    <div>

                        <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                            Account no. <span class="text-red-500">*</span>
                        </label>

                        <input type="text"
                               name="accountNo"
                               value="<%= Html.esc(accountNo) %>"
                               required inputmode="numeric" maxlength="16" placeholder="Numbers only" pattern="^\d{8,16}$" title="8-16 digits, numbers only" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20">

                    </div>

                </div>

            </section>


            <!-- SAVE BUTTON -->
            <button type="submit"
                    class="rounded-lg bg-[#0B2D4D] px-6 py-3 text-sm font-semibold text-white hover:bg-[#0d3660] transition-colors shadow-sm">

                Save Changes

            </button>

        </form>

    </main>


    <!-- JAVASCRIPT -->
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
