package com.go4travel.util;

/** Input formats (IC, passport, phone, bank account) and the drop-down lists (banks, nationalities) used by the profile and booking forms. */
public final class Formats {
    private Formats() { }

    public static final String IC_HINT = "IC no. must be 12 digits, e.g. 900101145678.";
    public static final String PASSPORT_HINT = "Passport no. must be 1-2 capital letters followed by 7-8 digits, e.g. A12345678.";
    public static final String PHONE_HINT = "Phone no. must be a Malaysian mobile number (10-11 digits), e.g. 0123456789.";
    public static final String ACCOUNT_HINT = "Account no. must be 8-16 digits (numbers only).";

    public static final String[] BANKS = {"Maybank", "CIMB", "Public Bank", "RHB Bank", "Hong Leong Bank", "AmBank", "Bank Islam", "Bank Rakyat",
        "BSN", "Affin Bank", "Alliance Bank", "Bank Muamalat", "MBSB Bank", "Agrobank", "OCBC Bank", "HSBC Bank", "Standard Chartered", "UOB"};

    public static final String[] NATIONALITIES = {"Malaysian", "Singaporean", "Indonesian", "Bruneian", "Thai", "Filipino", "Vietnamese", "Cambodian",
        "Laotian", "Burmese", "Indian", "Pakistani", "Bangladeshi", "Sri Lankan", "Nepalese", "Chinese", "Japanese", "South Korean", "Taiwanese",
        "Saudi Arabian", "Emirati", "Qatari", "Kuwaiti", "Omani", "Bahraini", "Jordanian", "Egyptian", "Turkish", "Iranian", "Iraqi", "Moroccan",
        "Nigerian", "South African", "Australian", "New Zealander", "British", "Irish", "French", "German", "Italian", "Spanish", "Dutch",
        "Swiss", "Swedish", "Russian", "American", "Canadian", "Brazilian", "Other"};

    private static String digits(String s) { return s == null ? "" : s.replaceAll("[^0-9]", ""); }

    /** 900101-14-5678 or 900101145678 -> 900101145678 (hyphens and spaces are removed). */
    public static String normIc(String s) {
        if (s == null) return "";
        String t = s.trim();
        if (t.matches("^[0-9 -]+$")) return digits(t);
        return t;
    }
    public static boolean validIc(String s) {
        if (s == null || !s.matches("^\\d{12}$")) return false;
        int month = Integer.parseInt(s.substring(2, 4)), day = Integer.parseInt(s.substring(4, 6));
        return month >= 1 && month <= 12 && day >= 1 && day <= 31;
    }

    public static String normPassport(String s) { return s == null ? "" : s.trim().toUpperCase().replace(" ", ""); }
    public static boolean validPassport(String s) { return s != null && s.matches("^[A-Z]{1,2}\\d{7,8}$"); }

    /** 012-3456789 / +60123456789 -> 0123456789 (digits only). */
    public static String normPhone(String s) {
        if (s == null) return "";
        String t = s.trim();
        if (!t.matches("^[0-9 +-]+$")) return t;
        String d = digits(t);
        if (d.startsWith("60")) d = "0" + d.substring(2);
        return d;
    }
    public static boolean validPhone(String s) { return s != null && s.matches("^01\\d{8,9}$"); }

    public static boolean validAccount(String s) { return s != null && s.matches("^\\d{8,16}$"); }

    /** <option> list for a drop-down; a saved value that is not in the list is kept as an extra selected option. */
    public static String options(String[] list, String selected) {
        StringBuilder sb = new StringBuilder("<option value=\"\">- Select -</option>");
        boolean found = false;
        String sel = selected == null ? "" : selected.trim();
        for (String o : list) {
            boolean on = o.equalsIgnoreCase(sel);
            if (on) found = true;
            sb.append("<option value=\"").append(Html.esc(o)).append('"').append(on ? " selected" : "").append('>').append(Html.esc(o)).append("</option>");
        }
        if (!sel.isEmpty() && !found) sb.append("<option value=\"").append(Html.esc(sel)).append("\" selected>").append(Html.esc(sel)).append("</option>");
        return sb.toString();
    }
    /** JSON array of a list (for the booking form built in JavaScript). */
    public static String json(String[] list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.length; i++) { if (i > 0) sb.append(','); sb.append(Html.jsonString(list[i])); }
        return sb.append(']').toString();
    }
}
