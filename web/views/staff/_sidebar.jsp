<%-- Staff sidebar (static include, same menu as the PHP sidebar.php).
     The page that includes it sets  navActive, staffRole, sidebarNote  before the include. --%>
<%
    String[][] _nav = {
        {"Dashboard", "/StaffDashboardHandler"},
        {"Manage Packages", "/TravelPackageHandler?action=manage"},
        {"Bookings", "/PendingPaymentHandler"},
        {"Booking Records", "/BookingHandler?action=records"},
        {"Customers", "/CustomerHandler?action=list"},
        {"Refunds", "/BookingHandler?action=refunds"},
        {"Manage Staff", "/ManageStaffHandler"},
        {"Calendar", "/TripCalendarHandler"},
        {"Analyze Feedback", "/FeedbackHandler"},
        {"Logout", "/logout"}};
%>
<style>
/* One sidebar look for every staff page (same as Refunds / Manage Staff / Calendar) */
.app-shell{display:flex !important;grid-template-columns:none !important;}
.app-shell > main,.app-shell > .dashboard,body > main{flex:1 1 auto !important;width:auto !important;min-width:0 !important;max-width:none !important;}
body > main,.app-shell > main{box-sizing:border-box;}
aside.sidebar{width:240px !important;min-height:0 !important;height:100vh !important;background:#002340 !important;background-image:none !important;color:#fff !important;padding:24px 16px !important;position:sticky !important;top:0;align-self:flex-start;overflow-y:auto;flex-shrink:0;display:block !important;backdrop-filter:none;}
aside.sidebar .brand{display:flex;align-items:center;gap:10px;font-weight:700;font-size:18px;margin:0 0 24px;color:#fff;}
aside.sidebar .brand-box{width:34px;height:34px;background:rgba(255,255,255,.12);border-radius:9px;display:flex;align-items:center;justify-content:center;}
aside.sidebar .staff-panel{background:rgba(255,255,255,.06);border:0;border-radius:12px;padding:14px;margin:0 0 18px;backdrop-filter:none;}
aside.sidebar .staff-panel strong{color:#fff;font-size:inherit;}
aside.sidebar .staff-panel .role{font-size:12px;color:#cbd5e1;margin:4px 0 0;line-height:normal;}
aside.sidebar .nav-list{display:flex;flex-direction:column;gap:4px;margin:0;}
aside.sidebar .nav-item{display:block;min-height:0;color:#cbd5e1;text-decoration:none;padding:10px 12px;border-radius:9px;font-size:14px;font-weight:400;background:none;border:0;}
aside.sidebar .nav-item:hover,aside.sidebar .nav-item.active{background:rgba(255,255,255,.12);color:#fff;}
aside.sidebar .sidebar-note{display:block !important;font-size:11px;color:#94a3b8;margin:18px 0 0;line-height:1.5;}
</style>
<aside class="sidebar">
    <div class="brand">
        <div class="brand-box" aria-hidden="true">
            <svg width="19" height="19" viewBox="0 0 24 24" fill="none">
                <path d="M21 16V14L13 9V3.5C13 2.67 12.33 2 11.5 2C10.67 2 10 2.67 10 3.5V9L2 14V16L10 13.5V19L8 20.5V22L11.5 21L15 22V20.5L13 19V13.5L21 16Z" fill="#fff"/>
            </svg>
        </div>
        <span>Go4Travel</span>
    </div>

    <div class="staff-panel">
        <strong>Staff Dashboard</strong>
        <p class="role"><%= com.go4travel.util.Html.esc(staffRole) %></p>
    </div>

    <nav class="nav-list" aria-label="Staff dashboard">
        <% for (String[] _n : _nav) { %>
        <a href="<%= request.getContextPath() + _n[1] %>"<%= _n[0].equals("Logout") ? " onclick=\"return confirm('Are you sure you want to log out?')\"" : "" %> class="nav-item<%= _n[0].equals(navActive) ? " active" : "" %>"><%= _n[0] %></a>
        <% } %>
    </nav>
    <p class="sidebar-note"><%= com.go4travel.util.Html.esc(sidebarNote) %></p>
</aside>
