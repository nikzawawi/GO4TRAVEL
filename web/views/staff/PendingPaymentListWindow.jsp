<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Bookings";
    String staffRole = "Payment verification";
    String sidebarNote = "Review the customer's payment proof before approving a booking.";
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    Map<Integer, Payment> proofs = (Map<Integer, Payment>) request.getAttribute("proofs");
    String success = (String) request.getAttribute("success");
    String error = (String) request.getAttribute("error");
    int unreadNoti = (Integer) request.getAttribute("unreadStaff");
    long nowMs = System.currentTimeMillis();

    int pendingCount = 0, awaitingTripCount = 0, overdueCount = 0;
    double totalBalance = 0;
    TreeSet<String> packageOptions = new TreeSet<String>();
    List<String> reviewOf = new ArrayList<String>();
    for (Booking b : bookings) {
        String review;
        boolean overdue = b.getBalanceDue() > 0 && b.getDueDate() != null && b.getDueDate().getTime() < nowMs - 86400000L;
        if (overdue) review = "Overdue";
        else if (b.isInReview()) review = "Need Review";
        else if ("Paid".equals(b.getPaymentStatus()) || "Verified".equals(b.getPaymentStatus())) review = "Verified";
        else review = b.getPaymentStatus() == null ? "" : b.getPaymentStatus();
        reviewOf.add(review);
        if (review.equals("Need Review")) pendingCount++;
        if (review.equals("Overdue")) overdueCount++;
        boolean paid = "Paid".equals(b.getPaymentStatus()) || "Verified".equals(b.getPaymentStatus()) || b.getBalanceDue() <= 0;
        if (paid && !b.isTripSent() && !"Cancelled".equals(b.getStatus())) awaitingTripCount++;
        totalBalance += b.getBalanceDue();
        if (b.getDestination() != null && !b.getDestination().isEmpty()) packageOptions.add(b.getDestination());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Go4Travel - Staff Booking Dashboard</title>
    <style>

        :root {
            --primary: #0F2742;
            --primary-soft: #173C63;
            --accent: #F2A922;
            --bg: #F3F6FA;
            --surface: #FFFFFF;
            --line: #DCE5EF;
            --text: #1D2733;
            --muted: #66788A;
            --success: #0E8F65;
            --danger: #C53030;
            --warning: #A36A00;
            --info: #2563EB;
            --font: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            min-height: 100vh;
            background: var(--bg);
            color: var(--text);
            font-family: var(--font);
        }

        button,
        input,
        select,
        textarea {
            font: inherit;
        }

        .app-shell {
            min-height: 100vh;
            display: grid;
            grid-template-columns: 280px minmax(0, 1fr);
        }

        .sidebar {
            background:
                linear-gradient(180deg, rgba(15, 39, 66, 0.97), rgba(7, 23, 39, 0.98)),
                url("https://images.unsplash.com/photo-1436491865332-7a61a109cc05?auto=format&fit=crop&w=900&q=80");
            background-size: cover;
            background-position: center;
            color: #FFFFFF;
            padding: 28px 24px;
            display: flex;
            flex-direction: column;
            gap: 28px;
            position: sticky;
            top: 0;
            height: 100vh;
            align-self: start;
            overflow-y: auto;
            flex-shrink: 0;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 23px;
            font-weight: 850;
        }

        .brand-box {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            display: grid;
            place-items: center;
            background: var(--accent);
            color: #111827;
        }

        .staff-panel {
            padding: 18px;
            border: 1px solid rgba(255, 255, 255, 0.16);
            border-radius: 8px;
            background: rgba(255, 255, 255, 0.09);
        }

        .staff-panel .role,
        .sidebar-note {
            color: #CAD5E2;
            line-height: 1.5;
            font-size: 14px;
        }

        .nav-list {
            display: grid;
            gap: 8px;
        }

        .nav-item {
            min-height: 42px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 10px;
            color: #E7EDF5;
            font-weight: 750;
            padding: 0 12px;
            text-decoration: none;
        }

        .nav-item.active,
        .nav-item:hover {
            background: rgba(242, 169, 34, 0.24);
            color: #FFFFFF;
        }

        .sidebar-note {
            margin-top: auto;
        }

        .dashboard {
            min-width: 0;
            padding: 28px;
            display: grid;
            gap: 22px;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
        }

        .topbar h1 {
            color: var(--primary);
            font-size: clamp(26px, 3vw, 38px);
            line-height: 1.15;
        }

        .topbar p {
            color: var(--muted);
            margin-top: 6px;
        }

        .today-pill {
            min-height: 38px;
            white-space: nowrap;
            padding: 9px 14px;
            border: 1px solid #F4CF82;
            border-radius: 999px;
            background: #FFF7E5;
            color: var(--warning);
            font-weight: 850;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 14px;
        }

        .metric {
            min-height: 112px;
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: 8px;
            padding: 18px;
            transition: transform .12s ease, box-shadow .12s ease, border-color .12s ease;
        }
        .metric-click { cursor: pointer; }
        .metric-click:hover { transform: translateY(-2px); box-shadow: 0 10px 24px rgba(15,23,42,.10); border-color: var(--accent); }
        .metric-active { border-color: var(--accent); box-shadow: 0 0 0 2px rgba(242,169,34,.3); }

        .metric span {
            color: var(--muted);
            font-size: 13px;
            font-weight: 800;
        }

        .metric strong {
            display: block;
            margin-top: 8px;
            color: var(--primary);
            font-size: 28px;
        }

        .panel {
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: 8px;
            overflow: hidden;
        }

        .panel-header,
        .toolbar {
            padding: 18px 20px;
            border-bottom: 1px solid var(--line);
        }

        .panel-header h2 {
            color: var(--primary);
            font-size: 20px;
        }

        .panel-header p {
            color: var(--muted);
            margin-top: 4px;
            font-size: 14px;
        }

        .toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: flex-end;
            gap: 14px;
            background: #FBFCFE;
        }
        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 4px;
            flex: 1 1 180px;
        }
        .filter-label {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #64748b;
        }
        .reset-btn {
            padding: 9px 16px;
            border: 1px solid #C9D5E3;
            background: #fff;
            color: #475569;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            height: 40px;
        }
        .reset-btn:hover { background: #f1f5f9; }

        .toolbar input,
        .toolbar select,
        textarea {
            width: 100%;
            border: 1px solid #C9D5E3;
            border-radius: 8px;
            background: #FFFFFF;
            color: var(--text);
            outline: none;
            padding: 11px 12px;
        }

        .table-wrap {
            overflow-x: visible;
        }

        table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0 10px;
            min-width: 1180px;
        }

        th,
        td {
            padding: 16px 16px;
            text-align: left;
            vertical-align: top;
            font-size: 14px;
        }

        /* card-like rows so each booking is visually separated */
        tbody tr {
            background: #fff;
            box-shadow: 0 1px 3px rgba(15,23,42,.06);
        }
        tbody tr:hover { box-shadow: 0 6px 18px rgba(15,23,42,.10); }
        tbody td { border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
        tbody td:first-child { border-left: 1px solid var(--line); border-radius: 12px 0 0 12px; }
        tbody td:last-child { border-right: 1px solid var(--line); border-radius: 0 12px 12px 0; }

        /* stacked pills/labels get consistent vertical spacing (fixes crowding) */
        td .pill { margin-top: 6px; }
        td .pill:first-child { margin-top: 0; }
        td .muted + .pill { margin-top: 6px; }

        th {
            background: transparent;
            color: var(--primary);
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 0;
            padding-bottom: 4px;
        }

        .booking-title {
            color: var(--primary);
            font-weight: 850;
        }

        .muted {
            color: var(--muted);
            font-size: 13px;
            margin-top: 3px;
        }
        .cell-label { font-size: 11px; text-transform: uppercase; letter-spacing: .03em; color: #94a3b8; font-weight: 700; margin-bottom: 4px; }

        .pill {
            display: inline-flex;
            align-items: center;
            min-height: 28px;
            border-radius: 999px;
            padding: 4px 10px;
            font-size: 12px;
            font-weight: 850;
            white-space: nowrap;
        }

        .pill.pending,
        .pill.need-review {
            background: #FFF7E5;
            color: var(--warning);
        }

        .pill.verified,
        .pill.confirmed,
        .pill.paid {
            background: #EAF8F2;
            color: var(--success);
        }

        .pill.rejected,
        .pill.overdue {
            background: #FFF1F1;
            color: var(--danger);
        }

        .pill.info {
            background: #EAF1FF;
            color: var(--info);
        }

        .proof-link {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 34px;
            border-radius: 8px;
            padding: 7px 10px;
            background: var(--primary);
            color: #FFFFFF;
            text-decoration: none;
            font-weight: 800;
        }

        .actions {
            display: grid;
            gap: 8px;
            min-width: 220px;
        }

        .actions textarea {
            width: 100%;
            border: 1px solid var(--line);
            border-radius: 8px;
            padding: 8px 10px;
            resize: vertical;
        }

        .action-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
        }

        .btn {
            min-height: 40px;
            padding: 0 14px;
            border: 0;
            border-radius: 8px;
            color: #FFFFFF;
            font-weight: 850;
            cursor: pointer;
            transition: transform .1s ease, filter .1s ease;
        }
        .btn:hover { filter: brightness(1.05); transform: translateY(-1px); }

        /* the two quick links in the action cell */
        .proof-link {
            display: inline-block;
            font-weight: 700;
            color: var(--info);
            text-decoration: none;
            margin-bottom: 2px;
        }
        .proof-link:hover { text-decoration: underline; }

        .btn.verify {
            background: var(--success);
        }

        .btn.reject {
            background: var(--danger);
        }

        .flash-message {
            border-radius: 8px;
            padding: 12px 14px;
            background: #EAF8F2;
            color: var(--success);
            font-weight: 750;
        }

        .flash-message.error {
            background: #FFF1F1;
            color: var(--danger);
        }

        .empty-state {
            padding: 34px 20px;
            color: var(--muted);
            text-align: center;
        }

        @media (max-width: 1100px) {
            .app-shell {
                grid-template-columns: 1fr;
            }

            .sidebar {
                min-height: auto;
            }

            .sidebar-note {
                display: none;
            }

            .summary-grid {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 760px) {
            .dashboard {
                padding: 18px;
            }

            .topbar,
            .toolbar {
                display: grid;
                grid-template-columns: 1fr;
            }

            .summary-grid {
                grid-template-columns: 1fr;
            }
        }
        /* ===== Booking cards (gempak redesign) ===== */
        .booking-cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 18px;
        }
        .bcard {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            padding: 18px;
            box-shadow: 0 1px 3px rgba(15,23,42,.06);
            display: flex;
            flex-direction: column;
            gap: 14px;
            transition: transform .14s ease, box-shadow .14s ease;
        }
        .bcard:hover { transform: translateY(-3px); box-shadow: 0 16px 34px rgba(15,23,42,.12); }
        .bcard.is-cancelled { opacity: .72; }
        .bcard-head { display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; }
        .bcard-ref { font-size: 11px; font-weight: 800; letter-spacing: .05em; color: var(--accent); }
        .bcard-cust { font-size: 17px; font-weight: 800; color: var(--primary); line-height: 1.2; margin-top: 2px; }
        .bcard-sub { display:block; font-size: 12px; color: var(--muted); margin-top: 2px; }
        .bcard-status { align-self: flex-start; }
        .bcard-pay { background: #f8fafc; border-radius: 12px; padding: 12px 14px; }
        .bcard-pay-row { display: flex; justify-content: space-between; align-items: center; font-size: 13px; color: #475569; }
        .bcard-amt { font-weight: 800; color: var(--primary); }
        .bcard-bar { height: 7px; background: #e2e8f0; border-radius: 999px; margin: 9px 0; overflow: hidden; }
        .bcard-bar span { display: block; height: 100%; background: linear-gradient(90deg,#16a34a,#22c55e); border-radius: 999px; }
        .bcard-pay-foot { font-size: 12px; color: var(--muted); }
        .bcard-mid { display: flex; flex-direction: column; gap: 8px; }
        .bcard-proof { display: flex; flex-direction: column; gap: 2px; }
        .chip-todo { display:inline-block; background:#fef3c7; color:#92400e; font-size:12px; font-weight:700; padding:5px 11px; border-radius:8px; }
        .bcard-links { display: flex; flex-wrap: wrap; gap: 8px; }
        .bcard-links a { flex: 1; min-width: 130px; text-align: center; font-size: 12px; font-weight: 700; color: var(--primary); background: #f1f5f9; padding: 9px 10px; border-radius: 9px; text-decoration: none; transition: background .1s ease; }
        .bcard-links a:hover { background: #e2e8f0; }
        .bcard-actions { border-top: 1px dashed var(--line); padding-top: 14px; }
        .bcard-actions .actions { min-width: 0; }
        .btn-cancel { width:100%; min-height:38px; border:1px solid #fca5a5; background:#fff; color:#b91c1c; border-radius:8px; font-weight:800; font-size:12px; cursor:pointer; transition: background .1s ease; }
        .btn-cancel:hover { background:#fef2f2; }
    
    </style>
</head>
<body>
    <div class="app-shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="dashboard">
            <header class="topbar">
                <div>
                    <h1>Customer Booking Dashboard</h1>
                    <p>Review bookings, view payment proofs, and approve payments before a booking is confirmed.</p>
                </div>
                <div style="display:flex;flex-direction:column;align-items:flex-end;gap:6px">
                    <div style="display:flex;align-items:center;gap:12px">
                        <a href="<%= ctx %>/StaffDashboardHandler" style="position:relative;text-decoration:none;display:inline-flex;align-items:center;justify-content:center;width:40px;height:40px;border-radius:50%;background:#fff;border:1px solid #e2e8f0;font-size:18px" title="Notifications on Dashboard">
                            &#128276;
                            <% if (unreadNoti > 0) { %>
                                <span style="position:absolute;top:-4px;right:-4px;background:#dc2626;color:#fff;font-size:11px;font-weight:700;min-width:18px;height:18px;border-radius:999px;display:flex;align-items:center;justify-content:center;padding:0 4px"><%= unreadNoti > 99 ? "99+" : String.valueOf(unreadNoti) %></span>
                            <% } %>
                        </a>
                        <div class="today-pill"><%= new SimpleDateFormat("dd MMM yyyy").format(new Date()) %></div>
                    </div>
                    <div style="font-size:12px;color:#64748b">Logged in as <strong style="color:#002340">Staff</strong> (<%= Html.esc(request.getAttribute("staffEmail")) %>)</div>
                </div>
            </header>

            <% if (success != null) { %><div class="flash-message"><%= Html.esc(success) %></div><% } %>
            <% if (error != null) { %><div class="flash-message error"><%= Html.esc(error) %></div><% } %>

            <section class="summary-grid" aria-label="Booking summary">
                <div class="metric metric-click" data-quick="pending" title="Show bookings that need review">
                    <span>Pending Verification</span>
                    <strong><%= pendingCount %></strong>
                </div>
                <div class="metric metric-click" data-quick="tripdue" title="Paid in full - staff needs to send flight/room/itinerary">
                    <span>Ready for Trip Details</span>
                    <strong><%= awaitingTripCount %></strong>
                </div>
                <div class="metric metric-click" data-quick="overdue" title="Track pending payment: overdue balances">
                    <span>Overdue Balance</span>
                    <strong><%= overdueCount %></strong>
                </div>
                <div class="metric" title="Total money still owed by customers">
                    <span>Total Balance Due</span>
                    <strong><%= Html.money(totalBalance) %></strong>
                </div>
            </section>
            <p style="margin:-6px 0 14px;font-size:13px;color:#64788a">Tip: click <strong>Pending Verification</strong> or <strong>Overdue Balance</strong> to track payments that need action.</p>

            <section class="panel">
                <div class="panel-header">
                    <h2>Customer Bookings</h2>
                    <p>Use search and filters to focus on the payments that need review first.</p>
                </div>

                <div class="toolbar">
                    <div class="filter-group">
                        <label class="filter-label">Search</label>
                        <input type="search" id="bookingSearch" placeholder="Booking ID, customer, PNR or room...">
                    </div>
                    <div class="filter-group">
                        <label class="filter-label">Travel Package</label>
                        <select id="packageFilter">
                            <option value="">All packages</option>
                            <% for (String pkgName : packageOptions) { %>
                                <option value="<%= Html.esc(pkgName.toLowerCase()) %>"><%= Html.esc(pkgName) %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="filter-group">
                        <label class="filter-label">Booking Status</label>
                        <select id="bookingFilter">
                            <option value="">All statuses</option>
                            <option value="pending approval">Pending Approval</option>
                            <option value="balance review">Balance Review</option>
                            <option value="approved">Approved</option>
                            <option value="rejected">Rejected</option>
                            <option value="cancelled">Cancelled</option>
                        </select>
                    </div>
                    <div class="filter-group">
                        <label class="filter-label">Payment</label>
                        <select id="paymentFilter">
                            <option value="">All payments</option>
                            <option value="pending">Pending</option>
                            <option value="partial">Partial (deposit paid)</option>
                            <option value="paid">Paid (full)</option>
                            <option value="rejected">Rejected</option>
                        </select>
                    </div>
                    <button type="button" id="resetFilters" class="reset-btn">Reset</button>
                </div>

                <div class="table-wrap">
                    <div class="booking-cards" id="bookingTable">
                        <% if (bookings.isEmpty()) { %>
                            <div class="empty-state" style="grid-column:1/-1">No bookings found.</div>
                        <% } %>

                        <% for (int idx = 0; idx < bookings.size(); idx++) {
                            Booking booking = bookings.get(idx);
                            Payment proof = proofs.get(booking.getBookingID());
                            String reviewStatus = reviewOf.get(idx);
                            String paymentStatus = booking.getPaymentStatus() == null ? "" : booking.getPaymentStatus();
                            String bStatus = booking.getStatus();
                            String statusClass = bStatus.toLowerCase().replace(' ', '-');
                            String reviewClass = reviewStatus.toLowerCase().replace(' ', '-');
                            boolean isPaid = "Paid".equals(paymentStatus) || "Verified".equals(paymentStatus) || booking.getBalanceDue() <= 0;
                            boolean tripDone = booking.isTripSent();
                            boolean cancelled = "Cancelled".equals(bStatus);
                            boolean isApproved = !cancelled && ("Approved".equals(bStatus) || "Confirmed".equals(bStatus) || "Verified".equals(paymentStatus) || "Paid".equals(paymentStatus));
                            boolean isRejected = "Rejected".equals(bStatus);
                            List<String> todo = new ArrayList<String>();
                            if (!isPaid) todo.add("collect payment");
                            if (!tripDone) todo.add("send trip details");
                            long pct = booking.getTotalAmount() > 0 ? Math.min(100, Math.round(booking.getAmountPaid() / booking.getTotalAmount() * 100)) : 0;
                            String search = (booking.getBookingID() + " " + booking.getCustomerName() + " " + (booking.getFlightPNR() == null ? "" : booking.getFlightPNR()) + " " + (booking.getHotelRoomNo() == null ? "" : booking.getHotelRoomNo())).toLowerCase();
                        %>
                            <article class="bcard <%= cancelled ? "is-cancelled" : "" %>"
                                data-search="<%= Html.esc(search) %>"
                                data-payment="<%= Html.esc(paymentStatus.toLowerCase()) %>"
                                data-status="<%= Html.esc(bStatus.toLowerCase()) %>"
                                data-review="<%= Html.esc(reviewStatus.toLowerCase()) %>"
                                data-trip="<%= (!isPaid ? "0" : (tripDone ? "0" : (cancelled ? "0" : "1"))) %>"
                                data-package="<%= Html.esc(booking.getDestination() == null ? "" : booking.getDestination().toLowerCase()) %>">

                                <div class="bcard-head">
                                    <div>
                                        <div class="bcard-ref">B<%= String.format("%04d", booking.getBookingID()) %></div>
                                        <div class="bcard-cust"><%= Html.esc(booking.getCustomerName()) %></div>
                                        <div class="bcard-sub"><%= Html.date(booking.getBookingDate()) %> &middot; <%= booking.getTotalPax() %> pax</div>
                                    </div>
                                    <div class="pill <%= Html.esc(statusClass) %> bcard-status"><%= Html.esc(bStatus) %></div>
                                </div>

                                <div class="bcard-pay">
                                    <div class="bcard-pay-row">
                                        <span><%= Html.esc(booking.getPaymentCategory()) %> &middot; <%= Html.esc(paymentStatus) %></span>
                                        <span class="bcard-amt"><%= Html.money(booking.getAmountPaid()) %> / <%= Html.money(booking.getTotalAmount()) %></span>
                                    </div>
                                    <div class="bcard-bar"><span style="width:<%= pct %>%"></span></div>
                                    <div class="bcard-pay-row bcard-pay-foot">
                                        <span>Balance: <strong><%= Html.money(booking.getBalanceDue()) %></strong></span>
                                        <span>Due: <%= booking.getDueDate() == null ? "-" : Html.iso(booking.getDueDate()) %></span>
                                    </div>
                                    <% if (!reviewStatus.isEmpty()) { %><div class="pill <%= Html.esc(reviewClass) %>" style="margin-top:8px"><%= Html.esc(reviewStatus) %></div><% } %>
                                </div>

                                <div class="bcard-mid">
                                    <div class="bcard-todo">
                                        <% if (cancelled) { %>
                                            <span class="pill reject">Cancelled</span>
                                        <% } else if (todo.isEmpty()) { %>
                                            <span class="pill verified">&#10003; Settled</span>
                                        <% } else { %>
                                            <span class="chip-todo">To do: <%= Html.esc(todo.size() == 2 ? todo.get(0) + " & " + todo.get(1) : todo.get(0)) %></span>
                                        <% } %>
                                    </div>
                                    <div class="bcard-proof">
                                        <% if (proof != null && proof.getFileName() != null && !proof.getFileName().isEmpty()) { %>
                                            <a class="proof-link" href="<%= ctx %>/files/<%= Html.esc(proof.getFileName()) %>" target="_blank" rel="noopener">&#128206; View receipt</a>
                                            <span class="bcard-sub"><%= Html.esc(proof.getVerifyStatus() == null ? "Pending" : proof.getVerifyStatus()) %></span>
                                        <% } else { %>
                                            <span class="bcard-sub">No receipt uploaded</span>
                                        <% } %>
                                    </div>
                                </div>

                                <div class="bcard-links">
                                    <a href="<%= ctx %>/BookingHandler?action=travelers&booking=<%= booking.getBookingID() %>" target="_blank" rel="noopener">&#128100; Traveler form</a>
                                    <a href="<%= ctx %>/BookingHandler?action=trip&booking=<%= booking.getBookingID() %>">&#9992; Flight / Room / Itinerary</a>
                                </div>

                                <div class="bcard-actions">
                                    <% if (cancelled) { %>
                                        <span class="pill reject">Refund <%= Html.esc(booking.getRefundStatus() == null ? "pending" : booking.getRefundStatus()) %></span>
                                    <% } else if (isRejected) { %>
                                        <span class="pill reject">Rejected &mdash; awaiting new proof</span><% if (booking.getStaffRejectReason() != null) { %><div style="font-size:12px;color:#b91c1c;margin-top:4px">Reason: <%= Html.esc(booking.getStaffRejectReason()) %></div><% } %>
                                    <% } else { %>
                                        <% if (isApproved) { %>
                                            <span class="pill verified">&#10003; Approved &amp; valid</span>
                                        <% } else { %>
                                            <form method="post" action="<%= ctx %>/PendingPaymentHandler" class="actions">
                                                <input type="hidden" name="bookingID" value="<%= booking.getBookingID() %>">
                                                <input type="hidden" name="action" value="">
                                                <select name="reason" style="padding:6px 8px;border:1px solid #cbd5e1;border-radius:8px;font-size:13px;margin-bottom:6px;width:100%">
                                                    <option value="">Reason (only needed to reject)...</option>
                                                    <% for (String why : Booking.STAFF_REJECT_REASONS) { %><option value="<%= Html.esc(why) %>"><%= Html.esc(why) %></option><% } %>
                                                </select>
                                                <div class="action-row">
                                                    <button class="btn verify" type="button" onclick="submitDecision(this,'verify')">Approve</button>
                                                    <button class="btn reject" type="button" onclick="submitDecision(this,'reject')">Reject</button>
                                                </div>
                                            </form>
                                        <% } %>
                                        <%-- Cancel & Refund only makes sense once money has actually been received --%>
                                        <% if (booking.getAmountPaid() > 0) { %>
                                        <form method="post" action="<%= ctx %>/PendingPaymentHandler" class="actions" style="margin-top:8px" onsubmit="return confirmCancel(this)">
                                            <input type="hidden" name="bookingID" value="<%= booking.getBookingID() %>">
                                            <input type="hidden" name="action" value="cancel_refund">
                                            <select name="reason" required style="padding:6px 8px;border:1px solid #cbd5e1;border-radius:8px;font-size:13px;margin-right:6px">
                                                <option value="">Reason to cancel...</option>
                                                <% for (String why : Booking.STAFF_CANCEL_REASONS) { %><option value="<%= Html.esc(why) %>"><%= Html.esc(why) %></option><% } %>
                                            </select>
                                            <button class="btn-cancel" type="submit">Cancel &amp; Refund</button>
                                        </form>
                                        <% } %>
                                    <% } %>
                                </div>
                            </article>
                        <% } %>
                    </div>
                </div>
            </section>
        </main>
    </div>

    <script>
        const search = document.getElementById('bookingSearch');
        const paymentFilter = document.getElementById('paymentFilter');
        const bookingFilter = document.getElementById('bookingFilter');
        const packageFilter = document.getElementById('packageFilter');
        const rows = Array.from(document.querySelectorAll('#bookingTable [data-search]'));

        let quickFilter = '';
        function filterRows() {
            const query = search.value.trim().toLowerCase();
            const payment = paymentFilter.value;
            const status = bookingFilter.value;
            const pkg = packageFilter ? packageFilter.value : '';

            rows.forEach((row) => {
                const matchesSearch = row.dataset.search.includes(query);
                const matchesPayment = !payment || row.dataset.payment === payment || (payment === 'pending' && row.dataset.review === 'need review');
                const matchesStatus = !status || row.dataset.status === status;
                const matchesPkg = !pkg || row.dataset.package === pkg;
                let matchesQuick = true;
                if (quickFilter === 'overdue') matchesQuick = (row.dataset.review === 'overdue');
                else if (quickFilter === 'pending') matchesQuick = (row.dataset.review === 'need review' || row.dataset.payment === 'pending');
                else if (quickFilter === 'tripdue') matchesQuick = (row.dataset.trip === '1');
                row.style.display = matchesSearch && matchesPayment && matchesStatus && matchesPkg && matchesQuick ? '' : 'none';
            });
        }

        search.addEventListener('input', filterRows);
        paymentFilter.addEventListener('change', filterRows);
        bookingFilter.addEventListener('change', filterRows);
        if (packageFilter) packageFilter.addEventListener('change', filterRows);

        // Clickable summary metrics = Track Pending Payment quick views
        document.querySelectorAll('.metric-click').forEach((m) => {
            m.addEventListener('click', () => {
                const q = m.dataset.quick;
                quickFilter = (quickFilter === q) ? '' : q;
                document.querySelectorAll('.metric-click').forEach(x => x.classList.remove('metric-active'));
                if (quickFilter) m.classList.add('metric-active');
                filterRows();
            });
        });

        const resetBtn = document.getElementById('resetFilters');
        if (resetBtn) resetBtn.addEventListener('click', function(){
            search.value = '';
            paymentFilter.value = '';
            bookingFilter.value = '';
            if (packageFilter) packageFilter.value = '';
            quickFilter = '';
            document.querySelectorAll('.metric-click').forEach(x => x.classList.remove('metric-active'));
            filterRows();
        });

        // Staff decision: require confirmation. Approve is final (cannot reject after).
        function submitDecision(btn, action) {
            const form = btn.closest('form');
            let msg;
            if (action === 'verify') {
                msg = 'Confirm APPROVE this booking?\n\nOnce approved, the payment is marked valid and you will NOT be able to reject it afterwards.';
            } else {
                const why = form.querySelector('select[name="reason"]');
                if (!why.value) { window.alert('Please choose the reason for rejecting this payment first.'); why.focus(); return; }
                msg = 'Confirm REJECT this payment?\n\nReason: ' + why.value + '\n\nThe customer will be asked to upload a new receipt.';
            }
            if (window.confirm(msg)) {
                if (action === 'verify') form.querySelector('select[name="reason"]').value = '';
                form.querySelector('input[name="action"]').value = action;
                form.submit();
            }
        }
        function confirmCancel(form) {
            return window.confirm('Cancel this booking due to an internal issue?\n\nA manual refund of everything paid so far will be recorded to the customer\'s bank account.');
        }
    </script>
</body>
</html>
