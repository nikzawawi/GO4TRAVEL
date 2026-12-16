<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account | Go4Travel</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="bg-[#F5F7FA] text-slate-800 antialiased">
    <div class="min-h-screen flex items-center justify-center px-6 py-10">
        <div class="w-full max-w-[440px] bg-white rounded-2xl shadow-sm border border-slate-200 p-8">
            <div class="flex items-center gap-2.5 mb-6">
                <div class="w-10 h-10 bg-[#0B2D4D] rounded-lg flex items-center justify-center">
                    <i data-lucide="plane" class="w-5 h-5 text-[#C9962C]"></i>
                </div>
                <div>
                    <p class="font-bold text-[#0B2D4D] text-lg leading-none">Go4Travel</p>
                    <p class="text-[10px] text-slate-400">by Al-Alamiyyah</p>
                </div>
            </div>

            <h2 class="text-2xl font-bold text-[#0B2D4D] mb-1">Create your account</h2>
            <p class="text-slate-500 text-sm mb-6">Start booking your next journey.</p>

            <% java.util.List<String> _errs = (java.util.List<String>) request.getAttribute("errors"); %>
            <% if (_errs != null && !_errs.isEmpty()) { %>
            <div id="messageBox" class="mb-5 rounded-lg border px-4 py-3 text-sm bg-red-50 border-red-200 text-red-700"><ul class="list-disc list-inside"><% for (String _e : _errs) { %><li><%= com.go4travel.util.Html.esc(_e) %></li><% } %></ul></div>
            <% } else { %><div id="messageBox" class="hidden mb-5 rounded-lg border px-4 py-3 text-sm"></div><% } %>

            <!-- Dummy form: JavaScript only, no Servlet or database -->
            <form id="registerForm" method="post" action="${pageContext.request.contextPath}/register" class="space-y-4">
                <div>
                    <label for="username" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Username</label>
                    <input id="username" name="username" value="<%= com.go4travel.util.Html.esc(request.getParameter("username")) %>" type="text" placeholder="Enter username" required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                </div>
                <div>
                    <label for="fullName" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Full name</label>
                    <input id="fullName" name="name" value="<%= com.go4travel.util.Html.esc(request.getParameter("name")) %>" type="text" placeholder="Enter your full name" required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                </div>
                <div>
                    <label for="email" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Email</label>
                    <input id="email" name="email" value="<%= com.go4travel.util.Html.esc(request.getParameter("email")) %>" type="email" placeholder="example@email.com" required class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                </div>
                <div>
                    <label for="phone" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Phone number</label>
                    <input id="phone" name="phone" value="<%= com.go4travel.util.Html.esc(request.getParameter("phone")) %>" type="tel" placeholder="+60 12-345 6789" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                </div>
                <div class="grid grid-cols-2 gap-3">
                    <div>
                        <label for="password" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Password</label>
                        <input id="password" name="password" type="password" placeholder="Password" required minlength="6" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                    </div>
                    <div>
                        <label for="confirmPassword" class="block text-sm font-medium text-[#0B2D4D] mb-1.5">Confirm</label>
                        <input id="confirmPassword" name="password2" type="password" placeholder="Confirm" required minlength="6" class="w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20 focus:border-[#0B2D4D]">
                    </div>
                </div>
                <button type="submit" class="w-full py-3 bg-[#0B2D4D] text-white rounded-lg text-sm font-semibold hover:bg-[#0d3660] transition-colors shadow-sm">Create account</button>
            </form>

            <p class="mt-6 text-center text-sm text-slate-500">
                Already have an account?
                <a href="${pageContext.request.contextPath}/login" class="text-[#C9962C] font-medium hover:underline">Sign in</a>
            </p>
        </div>
    </div>

    <script>
        lucide.createIcons();

        const form = document.getElementById('registerForm');
        const messageBox = document.getElementById('messageBox');

        form.addEventListener('submit', function (event) {
            if (document.getElementById('password').value !== document.getElementById('confirmPassword').value) {
                event.preventDefault();
                messageBox.className = 'mb-5 rounded-lg border px-4 py-3 text-sm bg-red-50 border-red-200 text-red-700';
                messageBox.textContent = 'Password and confirmation password do not match.';
            }
        });
    </script>
</body>
</html>
