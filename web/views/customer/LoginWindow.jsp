
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%@page import="com.go4travel.util.Html"%>
<%
    String role = (String) request.getAttribute("role"); if (role == null) role = "customer";
    String identifier = (String) request.getAttribute("identifier"); if (identifier == null) identifier = "";
    String error = (String) request.getAttribute("error"); if (error == null) error = "";
    String success = (String) request.getAttribute("success"); if (success == null) success = "";
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Sign in - Go4Travel</title>

<link rel="stylesheet"
      href="${pageContext.request.contextPath}/css/style.css">
</head>

<body>

<div class="auth-split">

    <!-- LEFT PANEL -->
    <div class="auth-left">

        <div class="brand">

            <div class="brand-icon">
                <svg viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">

                    <path d="M17.8 19.2 16 11l3.5-3.5C21 6 21.5 4 21 3c-1-.5-3 0-4.5 1.5L13 8 4.8 6.2c-.5-.1-.9.1-1.1.5l-.3.5c-.2.5-.1 1 .3 1.3L9 12l-2 3H4l-1 1 3 2 2 3 1-1v-3l3-2 3.5 5.3c.3.4.8.5 1.3.3l.5-.2c.4-.3.6-.7.5-1.2z"/>

                </svg>
            </div>

            <div>
                <div class="brand-name">Go4Travel</div>
                <div class="brand-sub">
                    by Al-Alamiyyah Travel &amp; Tours
                </div>
            </div>

        </div>

        <h1>
            Your journey to sacred &amp; beautiful destinations starts here.
        </h1>

        <p class="lead">
            Book Umrah and travel packages, manage travelers,
            upload payments, and track your trips — all in one place.
        </p>

        <div class="feature">
            <span class="ico">&#9919;</span>
            Secure booking &amp; verified payments
        </div>

        <div class="feature">
            <span class="ico">&#9786;</span>
            Manage multiple travelers easily
        </div>

        <div class="feature">
            <span class="ico">&#9742;</span>
            Dedicated travel support
        </div>

    </div>


    <!-- RIGHT PANEL -->
    <div class="auth-right">

        <div class="auth-box">

            <h2>Sign in</h2>

            <p class="sub">
                Access your Al-Alamiyyah travel account.
            </p>


            <!-- LOGIN TABS -->
            <div class="tabs">

                <button type="button"
                        class="tab active"
                        id="tabCustomer">

                    Customer

                </button>

                <button type="button"
                        class="tab"
                        id="tabStaff">

                    Staff

                </button>

            </div>


            <!-- DUMMY MESSAGE -->
            <div id="messageBox" class="alert<%= !error.isEmpty() ? " error" : (!success.isEmpty() ? " success" : "") %>" style="display:<%= (!error.isEmpty() || !success.isEmpty()) ? "block" : "none" %>;"><%= Html.esc(!error.isEmpty() ? error : success) %></div>


            <!-- CUSTOMER LOGIN -->
            <form id="formCustomer" method="post" action="${pageContext.request.contextPath}/login">

                <input type="hidden"
                       name="role"
                       value="customer">

                <label for="identifier">
                    Username or Email
                </label>

                <input type="text"
                       id="identifier" name="identifier" value="<%= "customer".equals(role) ? Html.esc(identifier) : "" %>"
                       placeholder="you@example.com"
                       required
                       autofocus>


                <label for="password">
                    Passwordyuy
                </label>

                <input type="password"
                       id="password"
                       name="password"
                       placeholder="••••••••"
                       required>


                <button type="submit" class="btn">
                    Sign in to Go4Travel
                </button>

                <div class="center">
                    New customer?
                    <a href="${pageContext.request.contextPath}/register">Create an account</a>
                </div>

            </form>


            <!-- STAFF LOGIN -->
            <form id="formStaff" method="post" action="${pageContext.request.contextPath}/login" style="display:none;">

                <input type="hidden"
                       name="role"
                       value="staff">

                <label for="staffId">
                    Staff ID
                </label>

                <input type="text"
                       id="staffId"
                       name="identifier"
                       placeholder="Enter your Staff ID"
                       autocomplete="username"
                       required>


                <label for="staffPassword">
                    Password
                </label>

                <input type="password"
                       id="staffPassword"
                       name="password"
                       placeholder="••••••••"
                       required>


                <button type="submit" class="btn">
                    Sign in as Staff
                </button>

            </form>


            <div class="auth-foot">
                Al-Alamiyyah Travel &amp; Tours Sdn. Bhd.
            </div>

        </div>

    </div>

</div>


<!-- JAVASCRIPT: DUMMY INTERACTION -->
<script>
(function () {
    var tc = document.getElementById('tabCustomer');
    var ts = document.getElementById('tabStaff');
    var fc = document.getElementById('formCustomer');
    var fs = document.getElementById('formStaff');
    var message = document.getElementById('messageBox');
    function show(staff) {
        tc.className = 'tab' + (staff ? '' : ' active');
        ts.className = 'tab' + (staff ? ' active' : '');
        fc.style.display = staff ? 'none' : '';
        fs.style.display = staff ? '' : 'none';
    }
    tc.onclick = function () { show(false); message.style.display = 'none'; };
    ts.onclick = function () { show(true); message.style.display = 'none'; };
    show(<%= "staff".equals(role) %>);
})();
</script>

</body>
</html>
