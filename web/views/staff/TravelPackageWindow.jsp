<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.*, com.go4travel.util.Html, com.go4travel.domain.*" %>
<%
    String ctx = request.getContextPath();
    String navActive = "Manage Packages";
    String staffRole = "Package management workspace";
    String sidebarNote = "Create and monitor travel packages before they appear for customers.";
    List<TravelPackage> packages = (List<TravelPackage>) request.getAttribute("packages");
    String success = (String) request.getAttribute("success");
    List<String> errors = (List<String>) request.getAttribute("errors");
    int activeCount = 0;
    StringBuilder json = new StringBuilder("[");
    for (int i = 0; i < packages.size(); i++) {
        TravelPackage p = packages.get(i);
        boolean open = TravelPackage.isOpen(p.getStatus());
        if (open) activeCount++;
        if (i > 0) json.append(',');
        json.append('{')
            .append("\"id\":").append(p.getPackageID())
            .append(",\"packageName\":").append(Html.jsonString(p.getPackageName()))
            .append(",\"destination\":").append(Html.jsonString(p.getDestination()))
            .append(",\"itinerary\":").append(Html.jsonString(p.getItinerary()))
            .append(",\"price\":").append(p.getPrice())
            .append(",\"deposit\":").append(p.getDepositAmount())
            .append(",\"type\":").append(Html.jsonString(Html.days(p.getDuration())))
            .append(",\"transportation\":").append(Html.jsonString(p.getTransportation()))
            .append(",\"accommodation\":").append(Html.jsonString(p.getAccommodation()))
            .append(",\"slots\":").append(p.getAvailableSlots())
            .append(",\"status\":").append(Html.jsonString(open ? "Available" : "Inactive"))
            .append(",\"active\":").append(open)
            .append(",\"travelPic\":").append(Html.jsonString(p.getImageUrl()))
            .append(",\"photoFiles\":[");
        { java.util.List<String> pf = p.getImageFiles(), pu = p.getImageUrls();
          for (int k = 0; k < pf.size(); k++) { if (k > 0) json.append(','); json.append(Html.jsonString(pf.get(k))); }
          json.append("],\"photoUrls\":[");
          for (int k = 0; k < pu.size(); k++) { if (k > 0) json.append(','); json.append(Html.jsonString(pu.get(k))); } }
        json.append(']')
            .append(",\"departureDate\":").append(Html.jsonString(Html.iso(p.getDepartureDate())))
            .append(",\"returnDate\":").append(Html.jsonString(Html.iso(p.getReturnDate())))
            .append('}');
    }
    json.append(']');
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Go4Travel - Staff Package Dashboard</title>
    <style>

        :root {
            --primary: #002340;
            --primary-soft: #0B3558;
            --accent: #F8B129;
            --accent-dark: #D99210;
            --bg: #F4F6F9;
            --surface: #FFFFFF;
            --line: #DDE5EF;
            --text: #1A202C;
            --muted: #718096;
            --success: #0E9F6E;
            --warning: #B7791F;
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
        textarea,
        select {
            font: inherit;
        }

        .app-shell {
            min-height: 100vh;
            display: grid;
            grid-template-columns: 280px minmax(0, 1fr);
        }

        .sidebar {
            background:
                linear-gradient(180deg, rgba(0, 35, 64, 0.97), rgba(0, 20, 38, 0.98)),
                url("https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80");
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
            font-weight: 800;
        }

        .brand-box {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            display: grid;
            place-items: center;
            background: var(--accent);
        }

        .staff-panel {
            padding: 18px;
            border: 1px solid rgba(255, 255, 255, 0.15);
            border-radius: 8px;
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(8px);
        }

        .staff-panel .role {
            color: #CBD5E1;
            font-size: 13px;
            margin-top: 4px;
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
            color: #E2E8F0;
            font-weight: 700;
            padding: 0 12px;
            text-decoration: none;
            background: none;
            border: none;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .nav-item:hover {
            background: rgba(248, 177, 41, 0.12);
            color: #FFFFFF;
        }

        .nav-item.active {
            background: rgba(248, 177, 41, 0.25);
            color: #FFFFFF;
        }

        .sidebar-note {
            margin-top: auto;
            color: #CBD5E1;
            line-height: 1.5;
            font-size: 14px;
        }

        .dashboard {
            min-width: 0;
            padding: 28px;
            display: grid;
            gap: 22px;
        }

        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
        }

        .topbar h1 {
            color: var(--primary);
            font-size: clamp(25px, 3vw, 36px);
            line-height: 1.15;
        }

        .topbar p {
            color: var(--muted);
            margin-top: 6px;
            font-size: 15px;
        }

        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            min-height: 38px;
            white-space: nowrap;
            padding: 0 14px;
            border: 1px solid #F4D08A;
            border-radius: 999px;
            background: #FFF8E8;
            color: var(--warning);
            font-weight: 800;
            font-size: 14px;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 14px;
        }

        .metric {
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: 8px;
            padding: 18px;
            min-height: 112px;
        }

        .metric span {
            color: var(--muted);
            font-size: 13px;
            font-weight: 700;
        }

        .metric strong {
            display: block;
            color: var(--primary);
            font-size: 30px;
            margin-top: 8px;
        }

        .work-grid {
            display: grid;
            grid-template-columns: minmax(320px, 420px) minmax(0, 1fr);
            gap: 18px;
            align-items: start;
        }

        .panel {
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: 8px;
            overflow: hidden;
        }

        .panel-header {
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

        .package-form {
            padding: 20px;
            display: grid;
            gap: 16px;
        }

        .input-group {
            display: grid;
            gap: 8px;
        }

        .input-group label {
            color: var(--primary);
            font-size: 14px;
            font-weight: 800;
        }

        .input-group input,
        .input-group textarea,
        .input-group select {
            width: 100%;
            border: 1px solid #CBD5E1;
            border-radius: 8px;
            background: #FFFFFF;
            color: var(--text);
            outline: none;
            padding: 13px 14px;
            font-size: 15px;
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        .input-group textarea {
            min-height: 104px;
            resize: vertical;
        }

        .input-group input:focus,
        .input-group textarea:focus,
        .input-group select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(0, 35, 64, 0.08);
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
        }

        .btn-action {
            width: 100%;
            min-height: 50px;
            border: 0;
            border-radius: 8px;
            background: var(--accent);
            color: #FFFFFF;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(248, 177, 41, 0.24);
            transition: background 0.2s, transform 0.2s;
        }

        .btn-action:hover {
            background: var(--accent-dark);
            transform: translateY(-1px);
        }

        .toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 16px 20px;
            border-bottom: 1px solid var(--line);
            background: #FBFCFE;
        }

        .search-wrap {
            flex: 1;
            max-width: 340px;
        }

        .search-wrap input {
            width: 100%;
            border: 1px solid #CBD5E1;
            border-radius: 8px;
            padding: 11px 12px;
            outline: none;
        }

        .package-count {
            color: var(--muted);
            font-size: 14px;
            font-weight: 700;
        }

        .package-list {
            display: grid;
        }

        .flash-message {
            border-radius: 8px;
            padding: 12px 14px;
            background: #EAF8F2;
            color: var(--success);
            font-weight: 700;
        }

        .flash-message.error {
            background: #FFF1F2;
            color: var(--danger);
        }

        .package-card {
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 18px;
            padding: 18px 20px;
            border-bottom: 1px solid var(--line);
        }

        .package-image {
            width: 100%;
            max-width: 220px;
            height: 130px;
            object-fit: cover;
            border-radius: 8px;
            margin-bottom: 12px;
            border: 1px solid var(--line);
        }

        .package-card:last-child {
            border-bottom: 0;
        }

        .package-title {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 10px;
            color: var(--primary);
            font-size: 18px;
            font-weight: 850;
        }

        .slot-badge {
            border-radius: 999px;
            padding: 5px 9px;
            background: #EAF8F2;
            color: var(--success);
            font-size: 12px;
            font-weight: 850;
        }

        .itinerary {
            color: #4A5568;
            line-height: 1.55;
            margin-top: 8px;
            max-width: 760px;
        }

        .package-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 12px;
        }

        .meta-chip {
            border: 1px solid #E2E8F0;
            border-radius: 8px;
            background: #F8FAFC;
            color: #334155;
            padding: 7px 9px;
            font-size: 13px;
            font-weight: 700;
        }

        .package-actions {
            display: flex;
            justify-content: flex-end;
            margin-top: 12px;
        }

        .edit-btn {
            border: 0;
            border-radius: 999px;
            padding: 8px 12px;
            background: var(--accent);
            color: #fff;
            font-weight: 700;
            cursor: pointer;
        }

        .delete-btn {
            border: 0;
            border-radius: 999px;
            padding: 8px 12px;
            background: #E53E3E;
            color: #fff;
            font-weight: 700;
            cursor: pointer;
        }

        .price-block {
            min-width: 132px;
            text-align: right;
        }

        .price-block strong {
            color: var(--primary);
            font-size: 20px;
            display: block;
        }

        .price-block span {
            color: var(--muted);
            font-size: 12px;
            font-weight: 700;
        }

        .empty-state {
            padding: 34px 20px;
            text-align: center;
            color: var(--muted);
        }

        @media (max-width: 1060px) {
            .app-shell {
                grid-template-columns: 1fr;
            }

            .sidebar {
                min-height: auto;
                padding: 20px;
            }

            .sidebar-note {
                display: none;
            }

            .work-grid,
            .summary-grid {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 720px) {
            .dashboard {
                padding: 18px;
            }

            .topbar,
            .toolbar,
            .package-card {
                align-items: stretch;
                flex-direction: column;
            }

            .topbar {
                display: grid;
            }

            .summary-grid,
            .work-grid,
            .form-row {
                grid-template-columns: 1fr;
            }

            .package-card {
                grid-template-columns: 1fr;
            }

            .price-block {
                text-align: left;
            }
        }
        /* ===== list-first + clickable cards ===== */
        .list-first { margin-top: 8px; }
        .package-card.is-clickable { cursor: pointer; transition: transform .12s ease, box-shadow .12s ease, border-color .12s ease; }
        .package-card.is-clickable:hover { transform: translateY(-2px); box-shadow: 0 10px 24px rgba(15,23,42,.10); border-color: #cbd5e1; }
        .card-hint { margin-top: 10px; font-size: 12px; font-weight: 600; color: #2563eb; }
        .itin-list { margin: 6px 0 0; padding-left: 18px; color: #475569; font-size: 13px; line-height: 1.5; }
        .itin-list li { margin: 2px 0; }
        .itin-more { display:inline-block; margin-top:4px; font-size:12px; color:#94a3b8; }

        /* ===== modal ===== */
        .modal-overlay { position: fixed; inset: 0; background: rgba(15,23,42,.55); display: none; align-items: flex-start; justify-content: center; padding: 40px 16px; z-index: 1000; overflow-y: auto; }
        .modal-overlay.open { display: flex; }
        .modal-box { background: #fff; border-radius: 18px; width: min(760px, 100%); padding: 26px; position: relative; box-shadow: 0 30px 60px rgba(15,23,42,.3); }
        .modal-close { position: absolute; top: 14px; right: 16px; border: none; background: #f1f5f9; width: 34px; height: 34px; border-radius: 50%; font-size: 20px; cursor: pointer; color: #475569; }
        .modal-close:hover { background: #e2e8f0; }
        .modal-actions { display: flex; gap: 10px; margin-top: 20px; }
        .modal-actions .edit-btn, .modal-actions .delete-btn { padding: 11px 18px; border-radius: 10px; font-weight: 600; cursor: pointer; border: none; }
        .view-gallery { display: flex; gap: 8px; overflow-x: auto; margin-bottom: 14px; }
        .view-gallery img { height: 120px; border-radius: 10px; object-fit: cover; }
        .view-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px 18px; }
        .view-grid > div { display: flex; flex-direction: column; }
        .view-grid span { font-size: 12px; color: #94a3b8; }
        .view-grid strong { font-size: 14px; color: #1e293b; }
    
    </style>
</head>
<body>
    <div class="app-shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="dashboard">
            <header class="topbar">
                <div>
                    <h1>Manage Travel Packages</h1>
                    <p>Add destinations, itineraries, prices, accommodation details, duration, and available slots.</p>
                </div>
                <div class="status-pill">Today: <%= activeCount %> active packages</div>
            </header>

            <% if (success != null) { %><div class="flash-message"><%= Html.esc(success) %></div><% } %>
            <% if (errors != null) { for (String er : errors) { %><div class="flash-message error"><%= Html.esc(er) %></div><% } } %>

            <section class="summary-grid" aria-label="Package summary">
                <div class="metric">
                    <span>Active Packages</span>
                    <strong id="activePackages">3</strong>
                </div>
                <div class="metric">
                    <span>Total Slots</span>
                    <strong id="totalSlots">56</strong>
                </div>
                <div class="metric">
                    <span>Average Price</span>
                    <strong id="averagePrice">RM 2,130</strong>
                </div>
                <div class="metric">
                    <span>Featured Destination</span>
                    <strong id="featuredDestination">Istanbul</strong>
                </div>
            </section>

            <section class="list-first">
                <article class="panel">
                    <div class="panel-header" style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
                        <div>
                            <h2>Travel Package List</h2>
                            <p>Click a package to view details, then choose Edit or Delete.</p>
                        </div>
                        <button type="button" class="btn-action" id="openAddBtn" style="width:auto;padding:12px 20px">+ Add Package</button>
                    </div>

                    <div class="toolbar">
                        <div class="search-wrap">
                            <input type="search" id="packageSearch" placeholder="Search destination or accommodation">
                        </div>
                        <span class="package-count" id="packageCount">3 packages</span>
                    </div>

                    <div class="package-list" id="packageList"></div>
                </article>
            </section>

            <!-- ===== MODAL: package detail + edit/delete + add ===== -->
            <div class="modal-overlay" id="pkgModal" aria-hidden="true">
              <div class="modal-box" role="dialog" aria-modal="true">
                <button type="button" class="modal-close" id="modalClose" aria-label="Close">&times;</button>

                <!-- View pane -->
                <div id="viewPane">
                  <div id="viewBody"></div>
                  <div class="modal-actions">
                    <button type="button" class="edit-btn" id="viewEditBtn">Edit Package</button>
                    <form method="post" action="<%= ctx %>/TravelPackageHandler" id="viewDeleteForm" onsubmit="return confirm('Delete this package? This cannot be undone.');" style="display:inline">
                      <input type="hidden" name="action" value="delete">
                      <input type="hidden" name="packageID" id="viewDeleteId" value="">
                      <button type="submit" class="delete-btn">Delete Package</button>
                    </form>
                  </div>
                </div>

                <!-- Form pane (Add / Edit) -->
                <div id="formPane" style="display:none">
                    <div class="panel-header">
                        <h2 id="formTitle">Add Package</h2>
                        <p>Fill in the package details for the next available trip.</p>
                    </div>

                    <form class="package-form" id="packageForm" method="post" action="<%= ctx %>/TravelPackageHandler" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="save">
                        <input type="hidden" id="packageId" name="packageID" value="">
                        <div class="input-group">
                            <label for="packageName">Package Name</label>
                            <input type="text" id="packageName" name="packageName" placeholder="e.g., Seoul Autumn Explorer" required>
                        </div>

                        <div class="input-group">
                            <label for="destination">Destination</label>
                            <input type="text" id="destination" name="destination" placeholder="e.g., Seoul, South Korea" required>
                        </div>

                        <div class="input-group">
                            <label for="itinerary">Itinerary</label>
                            <textarea id="itinerary" name="itinerary" placeholder="e.g., Day 1 arrival, Day 2 city tour, Day 3 island visit" required></textarea>
                        </div>

                        <div class="form-row">
                            <div class="input-group">
                                <label for="price">Package Price (RM)</label>
                                <input type="number" id="price" name="price" min="1" step="0.01" placeholder="2499" required>
                            </div>

                            <div class="input-group">
                                <label for="deposit">Deposit Amount (RM)</label>
                                <input type="number" id="deposit" name="depositAmount" min="0" step="0.01" placeholder="500" required>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="input-group">
                                <label for="duration">Duration (Days)</label>
                                <input type="number" id="duration" name="duration" min="1" placeholder="e.g. 5" required>
                            </div>

                            <div class="input-group">
                                <label for="transportation">Transportation</label>
                                <select id="transportation" name="transportation" required>
                                    <option value="">Select transportation</option>
                                    <option value="Flight">Flight</option>
                                    <option value="Flight + Coach">Flight + Coach</option>
                                    <option value="Coach">Coach</option>
                                </select>
                            </div>
                        </div>

                        <div class="input-group">
                            <label for="accommodation">Accommodation</label>
                            <select id="accommodation" name="accommodation" required>
                                <option value="">Select accommodation</option>
                                <option>3-star hotel with breakfast</option>
                                <option>4-star hotel with breakfast</option>
                                <option>5-star hotel with breakfast</option>
                                <option>Beach resort with airport transfer</option>
                                <option>Central hotel near metro station</option>
                                <option value="other">Other (specify)</option>
                            </select>
                            <input type="text" id="accommodationCustom" name="accommodation_custom" placeholder="Specify accommodation" style="display:none; margin-top:8px;">
                        </div>

                        <div class="form-row">
                            <div class="input-group">
                                <label for="slots">Slots Available</label>
                                <input type="number" id="slots" name="availableSlots" min="0" placeholder="20" required>
                                <small style="color:#64748b;font-size:12px">Slots go down automatically when staff verify a customer payment (not when the booking is only created), and go back up if that booking is cancelled.</small>
                            </div>

                            <div class="input-group">
                                <label for="status">Status</label>
                                <select id="status" name="status">
                                    <option value="Available">Active</option>
                                    <option value="Inactive">Inactive</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="input-group">
                                <label for="departureDate">Departure Date</label>
                                <input type="date" id="departureDate" name="departureDate" min="<%= java.time.LocalDate.now() %>">
                            </div>
                            <div class="input-group">
                                <label for="returnDate">Return Date <span style="font-size:11px;color:#94a3b8">(auto from duration)</span></label>
                                <input type="date" id="returnDate" name="returnDate" readonly style="background:#f1f5f9">
                            </div>
                        </div>
                        <p style="font-size:12px;color:#64748b;margin:-6px 0 10px">Setting a departure date automatically adds this package to the trip calendar.</p>

                        <div class="input-group">
                            <label for="packageImage">Package Photos <span style="font-size:11px;color:#94a3b8">(up to 5 photos, JPG or PNG, max 5 MB each. The first one is the cover. If empty, a picture is chosen from the destination)</span></label>
                            <div id="currentPhotos" style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:6px"></div>
                            <input type="file" id="packageImage" name="packageImage" accept="image/jpeg,image/png" multiple>
                            <div id="photoPreview" style="display:flex;flex-wrap:wrap;gap:8px;margin-top:8px"></div>
                        </div>

                        <button class="btn-action" id="submitBtn" type="submit">Add Travel Package</button>
                    </form>
                </div>
              </div>
            </div>
            <!-- ===== END MODAL ===== -->
        </main>
    </div>

    <script>
        const packages = <%= json %>;

        const form = document.getElementById("packageForm");
        const list = document.getElementById("packageList");
        const search = document.getElementById("packageSearch");
        const count = document.getElementById("packageCount");
        const activePackages = document.getElementById("activePackages");
        const totalSlots = document.getElementById("totalSlots");
        const averagePrice = document.getElementById("averagePrice");
        const featuredDestination = document.getElementById("featuredDestination");

        const formatPrice = (amount) => 'RM ' + Number(amount).toLocaleString("en-MY");
        const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

        // Format itinerary nicely: split "Day 1 ..., Day 2 ..." or newlines into a clean list.
        function formatItinerary(text, full) {
            if (!text) return '<span style="color:#94a3b8">No itinerary yet.</span>';
            let parts = String(text).split(/\r?\n|(?=Day\s*\d+)|;|•/).map(s => s.replace(/^[\s,:-]+/,'').trim()).filter(Boolean);
            if (parts.length <= 1) {
                parts = String(text).split(',').map(s => s.trim()).filter(Boolean);
            }
            if (!full && parts.length > 3) {
                const shown = parts.slice(0,3).map(p => '<li>' + esc(p) + '</li>').join('');
                return '<ul class="itin-list">' + shown + '</ul><span class="itin-more">+' + (parts.length-3) + ' more days</span>';
            }
            return '<ul class="itin-list">' + parts.map(p => '<li>' + esc(p) + '</li>').join('') + '</ul>';
        }

        function renderPackages() {
            const query = search.value.trim().toLowerCase();
            const filtered = packages.filter((item) => {
                return item.destination.toLowerCase().includes(query) ||
                    item.packageName.toLowerCase().includes(query) ||
                    item.accommodation.toLowerCase().includes(query) ||
                    item.type.toLowerCase().includes(query) ||
                    item.transportation.toLowerCase().includes(query);
            });

            count.textContent = filtered.length + ' package' + (filtered.length === 1 ? "" : "s");

            if (filtered.length === 0) {
                list.innerHTML = '<div class="empty-state">No packages match the current search.</div>';
                return;
            }

            list.innerHTML = filtered.map((item, idx) => {
                return '<article class="package-card is-clickable" data-id="' + item.id + '" tabindex="0" role="button" aria-label="View ' + esc(item.destination) + '">' +
                    '<div>' +
                        (item.travelPic ? '<img src="' + esc(item.travelPic) + '" alt="' + esc(item.destination) + '" class="package-image">' : '') +
                        '<div class="package-title">' +
                            '<span style="color:#94a3b8;font-weight:700">#' + (idx + 1) + '</span> ' + esc(item.destination) +
                            ' <span class="slot-badge">' + item.slots + ' slots | ' + esc(item.status) + '</span>' +
                        '</div>' +
                        ((item.departureDate || item.returnDate) ? '<div style="font-size:12px;color:#475569;margin:4px 0">&#9992; ' + (item.departureDate || '-') + ' &rarr; ' + (item.returnDate || '-') + '</div>' : '') +
                        formatItinerary(item.itinerary, false) +
                        '<div class="package-meta">' +
                            '<span class="meta-chip">' + esc(item.type) + '</span>' +
                            '<span class="meta-chip">' + esc(item.transportation) + '</span>' +
                            '<span class="meta-chip">' + esc(item.accommodation) + '</span>' +
                        '</div>' +
                        '<div class="card-hint">Click to manage &rarr;</div>' +
                    '</div>' +
                    '<div class="price-block">' +
                        '<strong>' + formatPrice(item.price) + '</strong>' +
                        '<span>per person</span>' +
                        '<span class="meta-chip">Deposit: ' + formatPrice(item.deposit) + '</span>' +
                    '</div>' +
                '</article>';
            }).join("");

            list.querySelectorAll('.package-card').forEach((card) => {
                const id = card.dataset.id;
                card.addEventListener('click', () => openView(id));
                card.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); openView(id); } });
            });
        }

        function updateSummary() {
            const openPackages = packages.filter((item) => item.active);
            const slots = packages.reduce((sum, item) => sum + Number(item.slots), 0);
            const average = packages.length ? packages.reduce((sum, item) => sum + Number(item.price), 0) / packages.length : 0;

            activePackages.textContent = openPackages.length;
            totalSlots.textContent = slots;
            averagePrice.textContent = formatPrice(Math.round(average));
            featuredDestination.textContent = packages.length ? packages[0].destination.split(",")[0] : "-";
        }

        // ===== Modal logic (view -> edit/delete, and add) =====
        const modal = document.getElementById('pkgModal');
        const viewPane = document.getElementById('viewPane');
        const formPane = document.getElementById('formPane');
        const viewBody = document.getElementById('viewBody');

        function openModal() { modal.classList.add('open'); modal.setAttribute('aria-hidden','false'); document.body.style.overflow='hidden'; }
        function closeModal() { modal.classList.remove('open'); modal.setAttribute('aria-hidden','true'); document.body.style.overflow=''; }

        function openView(packageId) {
            const item = packages.find((p) => String(p.id) === String(packageId));
            if (!item) return;
            const imgs = (item.photoUrls && item.photoUrls.length) ? item.photoUrls : (item.travelPic ? [item.travelPic] : []);
            viewBody.innerHTML =
                '<h2 style="margin:0 0 4px">' + esc(item.destination) + '</h2>' +
                '<div style="color:#64748b;font-size:13px;margin-bottom:12px">' + esc(item.packageName) + ' &middot; ' + esc(item.status) + ' &middot; ' + item.slots + ' slots &middot; ' + esc(item.type) + '</div>' +
                (imgs.length ? '<div class="view-gallery">' + imgs.map(s => '<img src="' + esc(s) + '" alt="">').join('') + '</div>' : '') +
                '<div class="view-grid">' +
                    '<div><span>Price</span><strong>' + formatPrice(item.price) + '</strong></div>' +
                    '<div><span>Deposit</span><strong>' + formatPrice(item.deposit) + '</strong></div>' +
                    '<div><span>Transport</span><strong>' + esc(item.transportation) + '</strong></div>' +
                    '<div><span>Accommodation</span><strong>' + esc(item.accommodation) + '</strong></div>' +
                    '<div><span>Departure</span><strong>' + (item.departureDate || '-') + '</strong></div>' +
                    '<div><span>Return</span><strong>' + (item.returnDate || '-') + '</strong></div>' +
                '</div>' +
                '<h3 style="margin:14px 0 6px">Itinerary</h3>' +
                formatItinerary(item.itinerary, true);
            document.getElementById('viewDeleteId').value = item.id;
            document.getElementById('viewEditBtn').onclick = () => openEdit(item.id);
            viewPane.style.display = 'block';
            formPane.style.display = 'none';
            openModal();
        }

        function openAdd() {
            resetForm();
            document.getElementById('formTitle').textContent = 'Add Package';
            document.getElementById('submitBtn').textContent = 'Add Travel Package';
            viewPane.style.display = 'none';
            formPane.style.display = 'block';
            openModal();
        }

        function openEdit(packageId) {
            fillForm(packageId);
            document.getElementById('formTitle').textContent = 'Edit Package';
            viewPane.style.display = 'none';
            formPane.style.display = 'block';
            openModal();
        }

        document.getElementById('openAddBtn').addEventListener('click', openAdd);
        document.getElementById('modalClose').addEventListener('click', closeModal);
        modal.addEventListener('click', (e) => { if (e.target === modal) closeModal(); });
        document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeModal(); });

        // Select a value; if the list does not have it, add it (e.g. an older package with other wording)
        function setSelect(id, value) {
            const el = document.getElementById(id);
            if (!value) { el.value = ''; return; }
            let found = Array.from(el.options).some((o) => o.value === value || o.text === value);
            if (!found) { const o = document.createElement('option'); o.value = value; o.textContent = value; el.insertBefore(o, el.options[el.options.length - (id === 'accommodation' ? 1 : 0)]); }
            el.value = value;
        }

        function fillForm(packageId) {
            const packageItem = packages.find((item) => String(item.id) === String(packageId));
            if (!packageItem) return;

            document.getElementById("packageId").value = packageItem.id;
            document.getElementById("packageName").value = packageItem.packageName;
            document.getElementById("destination").value = packageItem.destination;
            document.getElementById("itinerary").value = packageItem.itinerary;
            document.getElementById("price").value = packageItem.price;
            document.getElementById("deposit").value = packageItem.deposit;
            document.getElementById("duration").value = String(packageItem.type).replace(/\s+days$/i, "");
            setSelect("transportation", packageItem.transportation);
            setSelect("accommodation", packageItem.accommodation);
            document.getElementById("slots").value = packageItem.slots;
            document.getElementById("status").value = packageItem.status;
            var depEl = document.getElementById("departureDate");
            var retEl = document.getElementById("returnDate");
            if (depEl) {
                depEl.value = (packageItem.departureDate || "").substring(0,10);
                // a date in the past cannot be chosen; an old date that is already saved may stay unchanged
                var today = new Date().toISOString().substring(0,10);
                depEl.min = (depEl.value && depEl.value < today) ? depEl.value : today;
            }
            if (retEl) retEl.value = (packageItem.returnDate || "").substring(0,10);
            showCurrentPhotos(packageItem.photoFiles || [], packageItem.photoUrls || []);
            var pfEl = document.getElementById("packageImage"); if (pfEl) pfEl.value = "";
            document.getElementById("photoPreview").innerHTML = "";
            document.getElementById("submitBtn").textContent = "Update Travel Package";
            document.getElementById("packageName").focus();
        }

        function resetForm() {
            form.reset();
            showCurrentPhotos([], []); document.getElementById("photoPreview").innerHTML = "";
            var dEl = document.getElementById("departureDate");
            if (dEl) dEl.min = new Date().toISOString().substring(0,10);
            document.getElementById("packageId").value = "";
            document.getElementById("status").value = "Available";
            document.getElementById("accommodationCustom").style.display = "none";
            document.getElementById("submitBtn").textContent = "Add Travel Package";
        }

        // photos already saved for this package: each has a "keep" tick box (untick = delete the photo)
        function showCurrentPhotos(files, urls) {
            var box = document.getElementById("currentPhotos");
            box.innerHTML = "";
            files.forEach(function (f, i) {
                var d = document.createElement("label");
                d.style.cssText = "display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11px;color:#475569;cursor:pointer";
                d.innerHTML = '<img src="' + esc(urls[i]) + '" alt="" style="width:92px;height:68px;object-fit:cover;border-radius:8px;border:1px solid #e2e8f0">' +
                              '<span><input type="checkbox" name="keepImage" value="' + esc(f) + '" checked> Keep' + (i === 0 ? ' (cover)' : '') + '</span>';
                box.appendChild(d);
            });
        }
        document.getElementById("packageImage").addEventListener("change", function () {
            var pv = document.getElementById("photoPreview");
            pv.innerHTML = "";
            var files = Array.prototype.slice.call(this.files || []);
            var kept = document.querySelectorAll('#currentPhotos input[name=keepImage]:checked').length;
            if (kept + files.length > 5) { alert("A package can have at most 5 photos (" + kept + " already kept)."); this.value = ""; return; }
            for (var i = 0; i < files.length; i++) {
                if (files[i].size > 5 * 1024 * 1024) { alert("Each package photo must be 5 MB or smaller."); this.value = ""; pv.innerHTML = ""; return; }
                if (!/^image\/(jpeg|png)$/.test(files[i].type)) { alert("Package photos must be JPG or PNG pictures."); this.value = ""; pv.innerHTML = ""; return; }
            }
            files.forEach(function (f) {
                var r = new FileReader();
                r.onload = function (e) { var im = document.createElement("img"); im.src = e.target.result; im.style.cssText = "width:92px;height:68px;object-fit:cover;border-radius:8px;border:1px solid #e2e8f0"; pv.appendChild(im); };
                r.readAsDataURL(f);
            });
        });

        form.addEventListener("submit", () => {
            const packageId = document.getElementById("packageId").value;
            document.getElementById("submitBtn").textContent = packageId ? "Updating..." : "Adding...";
        });

        document.getElementById("accommodation").addEventListener("change", function () {
            const custom = document.getElementById("accommodationCustom");
            if (this.value === 'other') {
                custom.style.display = 'block';
                custom.focus();
            } else {
                custom.style.display = 'none';
                custom.value = '';
            }
        });

        document.getElementById("packageForm").addEventListener("reset", function () {
            document.getElementById("accommodationCustom").style.display = 'none';
        });
        search.addEventListener("input", renderPackages);

        // Auto-calculate Return Date from Departure Date + Duration (days).
        (function(){
            function calcReturn(){
                var dur = parseInt((document.getElementById('duration').value || '0'), 10);
                var dep = document.getElementById('departureDate').value;
                var ret = document.getElementById('returnDate');
                if (dep && dur > 0) {
                    var d = new Date(dep + 'T00:00:00');
                    d.setDate(d.getDate() + (dur - 1)); // an N-day trip returns on day N
                    var mm = String(d.getMonth()+1).padStart(2,'0');
                    var dd = String(d.getDate()).padStart(2,'0');
                    ret.value = d.getFullYear() + '-' + mm + '-' + dd;
                }
            }
            document.getElementById('duration').addEventListener('input', calcReturn);
            document.getElementById('departureDate').addEventListener('change', calcReturn);
        })();

        updateSummary();
        renderPackages();
    </script>
</body>
</html>
