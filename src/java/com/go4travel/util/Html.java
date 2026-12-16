package com.go4travel.util;

import java.text.DecimalFormat;
import java.text.SimpleDateFormat;

/** Helpers used inside the JSP pages. */
public final class Html {
    private Html() { }
    public static String esc(Object o) {
        if (o == null) return "";
        return o.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
    public static String initials(String n) {
        if (n == null || n.trim().isEmpty()) return "GT";
        String[] w = n.trim().split("\\s+");
        String r = w[0].substring(0, 1) + (w.length > 1 ? w[w.length - 1].substring(0, 1) : (w[0].length() > 1 ? w[0].substring(1, 2) : ""));
        return r.toUpperCase();
    }
    /** "6" -> "6 Days", "6 Days" -> "6 Days" (the duration column is free text). */
    public static String days(String d) {
        if (d == null || d.trim().isEmpty()) return "-";
        String t = d.trim();
        return t.matches("\\d+") ? t + " Days" : esc(t);
    }
    /** "RM 1,234.00" */
    public static String money(double v) { return "RM " + rm(v); }
    /** Coloured status pill used on the staff pages (same colours as the PHP statusPill()). */
    public static String pill(String s) {
        String[][] map = {{"Awaiting Payment","#fef3c7","#92400e"},{"Pending Approval","#dbeafe","#1e40af"},{"Balance Review","#dbeafe","#1e40af"},
            {"Approved","#dcfce7","#166534"},{"Paid","#dcfce7","#166534"},{"Partial","#fef9c3","#854d0e"},{"Confirmed","#dcfce7","#166534"},
            {"Cancelled","#fee2e2","#b91c1c"},{"Rejected","#fee2e2","#b91c1c"}};
        String bg = "#e2e8f0", fg = "#475569";
        for (String[] m : map) if (m[0].equals(s)) { bg = m[1]; fg = m[2]; }
        return "<span style='background:" + bg + ";color:" + fg + ";padding:3px 10px;border-radius:999px;font-size:12px;font-weight:600'>" + esc(s) + "</span>";
    }
    public static String rm(double v) { return new DecimalFormat("#,##0.00").format(v); }
    public static String date(java.util.Date d) { return d == null ? "-" : new SimpleDateFormat("dd MMM yyyy").format(d); }
    public static String dateTime(java.util.Date d) { return d == null ? "-" : new SimpleDateFormat("dd MMM yyyy HH:mm").format(d); }
    public static String iso(java.util.Date d) { return d == null ? "" : new SimpleDateFormat("yyyy-MM-dd").format(d); }
    public static String nl2br(String s) { return esc(s).replace("\n", "<br>"); }
    public static String dash(String s) { return (s == null || s.trim().isEmpty()) ? "-" : esc(s); }
    public static String js(String s) { return s == null ? "" : s.replace("\\", "\\\\").replace("'", "\\'").replace("\"", "&quot;").replace("\n", " "); }
    public static String jsonString(String s) {
        if (s == null) return "\"\"";
        StringBuilder sb = new StringBuilder("\"");
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': break;
                case '<': sb.append("\\u003c"); break;
                case '>': sb.append("\\u003e"); break;
                case '&': sb.append("\\u0026"); break;
                default: sb.append(c);
            }
        }
        return sb.append('"').toString();
    }
    public static String badge(String s) {
        if (s == null) return "bg-slate-100 text-slate-600 border-slate-200";
        switch (s) {
            case "Approved": case "Confirmed": case "Paid": case "Verified": case "Completed": case "Available": case "Refunded":
                return "bg-emerald-50 text-emerald-700 border-emerald-200";
            case "Awaiting Payment": case "Pending": case "Unpaid": case "Upcoming": case "Refund Pending":
                return "bg-amber-50 text-amber-700 border-amber-200";
            case "Pending Approval": case "Balance Review": case "Partial": case "Ongoing":
                return "bg-blue-50 text-blue-700 border-blue-200";
            case "Rejected": case "Cancelled": case "Unavailable": case "Closed":
                return "bg-red-50 text-red-700 border-red-200";
            default: return "bg-slate-100 text-slate-600 border-slate-200";
        }
    }
}
