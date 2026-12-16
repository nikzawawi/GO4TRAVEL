<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title>Something went wrong | Go4Travel</title>
<script src="https://cdn.tailwindcss.com"></script></head>
<body class="flex min-h-screen items-center justify-center bg-[#F5F7FA] p-6 text-slate-800">
<div class="max-w-lg rounded-2xl border border-slate-200 bg-white p-8 text-center shadow-sm">
<h1 class="text-2xl font-bold text-[#0B2D4D]">Something went wrong</h1>
<p class="mt-3 text-sm text-slate-500">Sorry, we could not complete that request. Please go back and try again.</p>
<% String _m = (String) request.getAttribute("errorMessage"); if (_m != null) { %><p class="mt-3 break-words rounded-lg bg-slate-50 p-3 text-xs text-slate-500"><%= com.go4travel.util.Html.esc(_m) %></p><% } %>
<a href="<%= request.getContextPath() %>/login" class="mt-6 inline-block rounded-lg bg-[#0B2D4D] px-5 py-2.5 text-sm font-semibold text-white">Back to login</a>
</div></body></html>
