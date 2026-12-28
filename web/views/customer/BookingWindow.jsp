
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>

<%@page import="com.go4travel.util.Html"%>
<%
    com.go4travel.domain.TravelPackage tp = (com.go4travel.domain.TravelPackage) request.getAttribute("pkg");
    com.go4travel.domain.Customer cu = (com.go4travel.domain.Customer) request.getAttribute("customer");
    java.util.List<com.go4travel.domain.Traveler> savedList = (java.util.List<com.go4travel.domain.Traveler>) request.getAttribute("savedTravelers");
    if (savedList == null) savedList = new java.util.ArrayList<com.go4travel.domain.Traveler>();
    java.util.List<String> errors = (java.util.List<String>) request.getAttribute("errors");
    String savedJson = (String) request.getAttribute("savedJson");
    String prefillJson = (String) request.getAttribute("prefillJson");
    int packageID = tp.getPackageID();
    String destination = Html.esc(tp.getDestination());
    String duration = Html.esc(tp.getDuration());
    String travelPic = Html.esc(tp.getImageUrl());
    double price = tp.getPrice();
    double depositAmount = tp.getDepositAmount();
    int availableSlots = tp.getAvailableSlots();
    boolean fullOnly = Boolean.TRUE.equals(request.getAttribute("fullOnly"));
    String profileJson = "{" + "\"fullName\":" + Html.jsonString(cu.getName()) + ",\"email\":" + Html.jsonString(cu.getEmail())
        + ",\"phoneNo\":" + Html.jsonString(cu.getPhoneNo()) + ",\"dateOfBirth\":" + Html.jsonString(Html.iso(cu.getDateOfBirth()))
        + ",\"nationality\":" + Html.jsonString(cu.getNationality()) + ",\"passportNo\":" + Html.jsonString(cu.getPassportNo())
        + ",\"passportIssueDate\":" + Html.jsonString(Html.iso(cu.getPassportIssueDate()))
        + ",\"passportExpiryDate\":" + Html.jsonString(Html.iso(cu.getPassportExpiryDate())) + "}";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Book Package | Go4Travel</title>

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

        <a href="${pageContext.request.contextPath}/TravelPackageHandler?action=detail&id=<%= packageID %>"
           class="text-sm text-slate-600 hover:text-[#0B2D4D] flex items-center gap-1.5">

            <i data-lucide="arrow-left" class="w-4 h-4"></i>
            Back

        </a>

    </div>

</header>


<main class="max-w-[900px] mx-auto px-6 py-8">

    <!-- PACKAGE INFORMATION -->
    <div class="rounded-2xl bg-white border border-slate-200 shadow-sm overflow-hidden mb-6">

        <div class="flex items-center gap-4 p-5">

            <img src="<%= travelPic %>"
                 class="w-20 h-20 rounded-xl object-cover"
                 alt="Package">

            <div>

                <h1 class="text-xl font-bold text-[#0B2D4D]">
                    <%= destination %>
                </h1>

                <p class="text-sm text-slate-500">
                    <%= Html.days(tp.getDuration()) %> ·
                    MYR <%= String.format("%,.2f", price) %>/pax ·
                    Deposit MYR <%= String.format("%,.2f", depositAmount) %>/pax
                </p>

                <p class="text-xs text-emerald-600 mt-1">
                    <%= availableSlots %> slots available
                </p>

            </div>

        </div>

    </div>


    <% if (errors != null && !errors.isEmpty()) { %>
    <div class="mb-5 rounded-lg bg-red-50 border border-red-200 px-4 py-3 text-sm text-red-700">
        <p class="mb-1 font-semibold">&quot;Invalid or Incomplete Information&quot;</p>
        <ul class="list-disc list-inside space-y-1"><% for (String _e : errors) { %><li><%= Html.esc(_e) %></li><% } %></ul>
    </div>
    <% } %>

    <!-- BOOKING FORM -->
<form method="post"
      action="${pageContext.request.contextPath}/BookingHandler"
      id="bookingForm" novalidate
      class="space-y-6">

        <input type="hidden" name="packageID" value="<%= packageID %>">

        <input type="hidden" name="action" value="review">


        <!-- WHO IS TRAVELLING -->
        <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5">

            <h3 class="font-semibold text-[#0B2D4D] mb-1">
                Who is travelling?
            </h3>

            <p class="text-sm text-slate-500 mb-4">
                Select whether you are travelling or booking for someone else.
            </p>

            <div class="grid sm:grid-cols-2 gap-4">

                <label class="cursor-pointer rounded-xl border-2 border-slate-200 p-4 has-[:checked]:border-[#0B2D4D] has-[:checked]:bg-[#0B2D4D]/[0.03]">

                    <input type="radio"
                           name="accountHolderTravelling"
                           value="1"
                           checked
                           class="accent-[#0B2D4D]"
                           onchange="toggleSelfTraveller()">

                    <span class="ml-2 font-medium text-[#0B2D4D]">
                        Yes, I'm travelling
                    </span>

                    <p class="text-xs text-slate-500 mt-1">
                        Traveler 1 will be pre-filled from your profile.
                    </p>

                </label>


                <label class="cursor-pointer rounded-xl border-2 border-slate-200 p-4 has-[:checked]:border-[#0B2D4D] has-[:checked]:bg-[#0B2D4D]/[0.03]">

                    <input type="radio"
                           name="accountHolderTravelling"
                           value="0"
                           class="accent-[#0B2D4D]"
                           onchange="toggleSelfTraveller()">

                    <span class="ml-2 font-medium text-[#0B2D4D]">
                        No, booking for others
                    </span>

                    <p class="text-xs text-slate-500 mt-1">
                        Booking for your family or friends.
                    </p>

                </label>

            </div>

        </div>


        <!-- SAVED TRAVELERS -->
        <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5">

            <h3 class="font-semibold text-[#0B2D4D] mb-1">
                Pull from saved travelers
            </h3>

            <p class="text-sm text-slate-500 mb-4">
                Select previously saved traveler details.
            </p>

            <div class="flex flex-wrap gap-2">
                <% if (savedList.isEmpty()) { %><p class="text-sm text-slate-400">No saved travelers yet. They are saved automatically after your first booking.</p><% } %>
                <% for (int _i = 0; _i < savedList.size(); _i++) { %>
                <span class="saved-chip inline-flex items-center rounded-lg border border-slate-200 text-sm hover:border-[#C9962C]" data-idx="<%= _i %>">
                    <button type="button" onclick="addFromSaved(<%= _i %>)"
                            class="inline-flex items-center gap-1.5 px-3 py-2">
                        <i data-lucide="user-plus" class="w-4 h-4"></i>
                        <%= Html.esc(savedList.get(_i).getFullName()) %>
                    </button>
                    <button type="button" onclick="removeSaved(<%= _i %>)" title="Remove this traveler from the booking"
                            class="saved-x hidden pr-2.5 pl-1 py-2 text-emerald-700 hover:text-red-600 font-bold">&times;</button>
                </span>
                <% } %>
            </div>
            <p id="savedMsg" class="hidden mt-3 flex items-center gap-1.5 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2 text-sm font-medium text-emerald-700"></p>

        </div>


        <!-- TRAVELERS CONTAINER -->
        <div id="travelers" class="space-y-4"></div>


        <!-- ADD TRAVELER -->
        <button type="button"
                onclick="addTraveler()"
                class="inline-flex items-center gap-2 rounded-lg border border-dashed border-slate-300 px-4 py-2.5 text-sm font-medium text-slate-600 hover:border-[#C9962C] hover:text-[#C9962C]">

            <i data-lucide="plus" class="w-4 h-4"></i>
            Add another traveler

        </button>


        <!-- PAYMENT OPTION -->
        <div class="rounded-2xl bg-white border border-slate-200 shadow-sm p-5">

            <h3 class="font-semibold text-[#0B2D4D] mb-4">
                Payment Option
            </h3>

            <div class="grid sm:grid-cols-2 gap-4">

                <label class="cursor-pointer rounded-xl border-2 border-slate-200 p-4 has-[:checked]:border-[#0B2D4D] has-[:checked]:bg-[#0B2D4D]/[0.03]">

                    <input type="radio"
                           name="paymentCategory"
                           value="Deposit"
                           <%= fullOnly ? "disabled" : "checked" %>
                           class="accent-[#0B2D4D]">

                    <span class="ml-2 font-medium text-[#0B2D4D]">
                        Pay Deposit
                    </span>

                    <p class="text-xs text-slate-500 mt-1">
                        <% if (fullOnly) { %>Not available for late bookings (full payment required).<% } else { %>MYR <%= String.format("%,.2f", depositAmount) %>
                        per traveler, balance later.<% } %>
                    </p>

                </label>


                <label class="cursor-pointer rounded-xl border-2 border-slate-200 p-4 has-[:checked]:border-[#0B2D4D] has-[:checked]:bg-[#0B2D4D]/[0.03]">

                    <input type="radio"
                           name="paymentCategory"
                           value="Full"
                           <%= fullOnly ? "checked" : "" %>
                           class="accent-[#0B2D4D]">

                    <span class="ml-2 font-medium text-[#0B2D4D]">
                        Pay in Full
                    </span>

                    <p class="text-xs text-slate-500 mt-1">
                        MYR <%= String.format("%,.2f", price) %>
                        per traveler.
                    </p>

                </label>

            </div>

        </div>


        <!-- SAVE TRAVELERS -->
        <label class="flex items-start gap-2 text-sm text-slate-600">

            <input type="checkbox"
                   name="saveTravelers"
                   value="1"
                   checked
                   class="mt-0.5 accent-[#0B2D4D]">

            Save these travelers to my address book.

        </label>


        <!-- SUBMIT -->
        <button type="submit"
                class="w-full py-3 bg-[#0B2D4D] text-white rounded-lg text-sm font-semibold hover:bg-[#0d3660] transition-colors shadow-sm">

            Review Booking

            <i data-lucide="arrow-right" class="inline w-4 h-4"></i>

        </button>

    </form>

</main>


<!-- TRAVELER TEMPLATE -->
<template id="tpl-traveler">

    <div class="traveler rounded-2xl bg-white border border-slate-200 shadow-sm p-5">

        <div class="flex items-center justify-between mb-4">

            <h3 class="font-semibold text-[#0B2D4D] flex items-center gap-2">

                <i data-lucide="user" class="w-4 h-4 text-[#C9962C]"></i>

                <span class="tv-title">Traveler</span>

            </h3>

            <button type="button"
                    onclick="removeCard(this.closest('.traveler'))"
                    class="remove-btn text-slate-400 hover:text-red-500">

                <i data-lucide="trash-2" class="w-4 h-4"></i>

            </button>

        </div>


        <div class="grid sm:grid-cols-2 gap-4" id="travelerFields">

        </div>


        <!-- NEXT OF KIN -->
        <div class="mt-5 pt-4 border-t border-slate-100">

            <p class="text-sm font-semibold text-[#0B2D4D] mb-3 flex items-center gap-2">

                <i data-lucide="users" class="w-4 h-4 text-[#C9962C]"></i>

                Next of Kin

            </p>

            <div class="grid sm:grid-cols-2 gap-4" id="kinFields">

            </div>

        </div>


        <!-- DOCUMENTS -->
        <div class="mt-5 pt-4 border-t border-slate-100">

            <p class="text-sm font-semibold text-[#0B2D4D] mb-3 flex items-center gap-2">

                <i data-lucide="image" class="w-4 h-4 text-[#C9962C]"></i>

                Documents (JPG or PNG, max 5MB each) - you can check them on the next page

            </p>

            <div class="grid sm:grid-cols-3 gap-4">

                <div>

                    <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                        IC Image
                    </label>

                    <img class="ic-preview hidden mb-2 h-24 w-32 object-cover rounded-lg border"
                         alt="IC preview">

                    <input type="file"
                           accept=".jpg,.jpeg,.png"
                           onchange="previewDoc(this,'ic-preview')"
                           class="w-full text-xs text-slate-600 file:mr-3 file:rounded-lg file:border-0 file:bg-slate-800 file:px-3 file:py-1.5 file:text-white file:text-xs">

                    <input type="hidden" name="t_icImage[]" value="">

                </div>


                <div>

                    <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                        Passport Image
                    </label>

                    <img class="passport-preview hidden mb-2 h-24 w-32 object-cover rounded-lg border"
                         alt="Passport preview">

                    <input type="file"
                           accept=".jpg,.jpeg,.png"
                           onchange="previewDoc(this,'passport-preview')"
                           class="w-full text-xs text-slate-600 file:mr-3 file:rounded-lg file:border-0 file:bg-slate-800 file:px-3 file:py-1.5 file:text-white file:text-xs">

                    <input type="hidden" name="t_passportImage[]" value="">

                </div>


                <div>

                    <label class="block text-sm font-medium text-[#0B2D4D] mb-1.5">
                        Passport-size Photo
                    </label>

                    <img class="photo-preview hidden mb-2 h-24 w-20 object-cover rounded-lg border"
                         alt="Photo preview">

                    <input type="file"
                           accept=".jpg,.jpeg,.png"
                           onchange="previewDoc(this,'photo-preview')"
                           class="w-full text-xs text-slate-600 file:mr-3 file:rounded-lg file:border-0 file:bg-slate-800 file:px-3 file:py-1.5 file:text-white file:text-xs">

                    <input type="hidden" name="t_photoImage[]" value="">

                </div>

            </div>

        </div>

    </div>

</template>


<script>

lucide.createIcons();

const saved = <%= savedJson %>;

const profile = <%= profileJson %>;

const prefill = <%= prefillJson %>;

const NATIONALITIES = <%= com.go4travel.util.Formats.json(com.go4travel.util.Formats.NATIONALITIES) %>;

// Input formats (same rules as the server)
const FORMATS = {
    ic:       { pattern: '^\\d{12}$', title: 'IC no.: 12 digits, e.g. 900101145678', placeholder: '900101145678', maxLength: 12 },
    passport: { pattern: '^[A-Za-z]{1,2}\\d{7,8}$', title: 'Passport no.: 1-2 letters then 7-8 digits, e.g. A12345678', placeholder: 'A12345678', maxLength: 10 },
    phone:    { pattern: '^01\\d{8,9}$', title: 'Mobile no.: e.g. 0123456789', placeholder: '0123456789', maxLength: 11 }
};

const fields = [
    ['fullName','Full Name','text'],
    ['fatherName',"Father's Name",'text'],
    ['motherName',"Mother's Name",'text'],
    ['grandfatherName','Grandfather Name','text'],
    ['familyName','Family Name','text'],
    ['nationality','Nationality','nationality'],
    ['icNo','IC No.','ic'],
    ['passportNo','Passport No.','passport'],
    ['passportIssueDate','Passport Issue Date','date'],
    ['passportExpiryDate','Passport Expiry Date','date'],
    ['dateOfBirth','Date of Birth','date'],
    ['gender','Gender','gender'],
    ['religion','Religion','religion'],
    ['maritalStatus','Marital Status','marital'],
    ['placeOfBirth','Place of Birth','text'],
    ['occupation','Occupation','text'],
    ['phoneNo','Mobile No.','phone'],
    ['email','Email','email'],
    ['address','Address','textarea']
];

const kinFields = [
    ['kinName','Next-of-kin Name','text'],
    ['kinRelationship','Relationship','relationship'],
    ['kinIcNo','Next-of-kin IC No.','ic'],
    ['kinPhoneNo','Next-of-kin Phone','phone'],
    ['kinAddress','Next-of-kin Address','textarea']
];

const PLACEHOLDERS = {
    fullName: 'As shown in passport', fatherName: "Father's full name", motherName: "Mother's full name",
    grandfatherName: "Grandfather's full name", familyName: 'e.g. Abdullah', religion: 'e.g. Islam',
    placeOfBirth: 'e.g. Kuala Lumpur', occupation: 'e.g. Engineer', email: 'name@example.com',
    address: 'House no., street, postcode, city, state',
    kinName: "Next of kin's full name", kinAddress: "Next of kin's full address"
};

// message shown under a field when its format is wrong
const FORMAT_MSG = {
    ic: 'Wrong IC format. Use 12 digits, e.g. 900101145678.',
    passport: 'Wrong passport format. Use 1-2 letters then 7-8 digits, e.g. A12345678.',
    phone: 'Wrong phone format. Use a Malaysian mobile number, e.g. 0123456789.'
};

const RELIGIONS = ['Islam','Christianity','Buddhism','Hinduism','Sikhism','Taoism / Chinese folk'];

// Keeps the religion drop-down in step with the text value (used when a card is filled or cleared)
function syncReligion(input) {
    const sel = input._sel;
    if(!sel) return;
    const v = (input.value || '').trim();
    const hit = RELIGIONS.filter(function (r) { return r.toLowerCase() === v.toLowerCase(); })[0];
    if(!v) { sel.value = ''; input.classList.add('hidden'); }
    else if(hit) { sel.value = hit; input.value = hit; input.classList.add('hidden'); }
    else { sel.value = 'Other'; input.classList.remove('hidden'); }
}

const baseClass = 'w-full px-4 py-2.5 border border-slate-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-[#0B2D4D]/20';

function icDateOk(v) {
    const d = v.replace(/[^0-9]/g, '');
    const m = parseInt(d.substr(2, 2), 10), day = parseInt(d.substr(4, 2), 10);
    return m >= 1 && m <= 12 && day >= 1 && day <= 31;
}

// Validates one field, shows the message under it, returns true when OK
function checkField(input) {
    const type = input.dataset.ftype;
    // IC and phone are kept as digits only (a hyphen typed by the customer is removed)
    if(type === 'ic') input.value = input.value.replace(/[^0-9]/g, '');
    if(type === 'passport') input.value = input.value.replace(/\s/g, '').toUpperCase();
    if(type === 'phone') { var pd = input.value.replace(/[^0-9]/g, ''); input.value = pd.indexOf('60') === 0 ? '0' + pd.substr(2) : pd; }
    const val = (input.value || '').trim();
    let msg = '';

    if(!val) {
        msg = 'Please fill out this field';
    } else if(FORMATS[type] && !new RegExp(FORMATS[type].pattern).test(val)) {
        msg = FORMAT_MSG[type];
    } else if(type === 'ic' && !icDateOk(val)) {
        msg = 'The first 6 digits of the IC must be a valid birth date (YYMMDD), e.g. 900101145678.';
    } else if(type === 'email' && !/^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(val)) {
        msg = 'Wrong email format, e.g. name@example.com.';
    } else if(input.dataset.fname === 'dateOfBirth' && val > new Date().toISOString().slice(0, 10)) {
        msg = 'Date of birth cannot be in the future.';
    } else if(input.dataset.fname === 'passportIssueDate' && val > new Date().toISOString().slice(0, 10)) {
        msg = 'Passport issue date cannot be in the future.';
    } else if(input.dataset.fname === 'passportExpiryDate' && val <= new Date().toISOString().slice(0, 10)) {
        msg = 'Passport has expired. Expiry date must be in the future.';
    } else if(input.dataset.fname === 'passportExpiryDate') {
        const card = input.closest('.traveler');
        const issue = card ? card.querySelector('[name="t_passportIssueDate[]"]') : null;
        if(issue && issue.value && val <= issue.value) msg = 'Expiry date must be after the issue date.';
    }

    const err = input.parentElement.querySelector('.field-error');
    if(err) {
        err.textContent = msg;
        err.classList.toggle('hidden', !msg);
    }
    input.style.borderColor = msg ? '#ef4444' : '';
    return !msg;
}

function createField(field) {

    const [name,label,type] = field;

    const wrapper = document.createElement('div');

    if(type === 'textarea') {
        wrapper.className = 'sm:col-span-2';
    }

    const labelElement = document.createElement('label');

    labelElement.className = 'block text-sm font-medium text-[#0B2D4D] mb-1.5';
    labelElement.textContent = label + ' *';

    let input;
    let religionSel = null;

    if(type === 'religion') {

        input = document.createElement('input');
        input.type = 'text';
        input.placeholder = 'Type your religion';

        religionSel = document.createElement('select');
        religionSel.required = true;
        religionSel.className = baseClass;
        [['', '- Select -']].concat(RELIGIONS.map(function (r) { return [r, r]; })).concat([['Other', 'Other (type your own)']]).forEach(function (o) {
            const opt = document.createElement('option');
            opt.value = o[0];
            opt.textContent = o[1];
            religionSel.appendChild(opt);
        });
        input._sel = religionSel;
        religionSel.addEventListener('change', function () {
            if(religionSel.value === 'Other') {
                input.value = '';
                input.classList.remove('hidden');
                input.focus();
            } else {
                input.value = religionSel.value;
                input.classList.add('hidden');
            }
            input.dataset.touched = '1';
            checkField(input);
        });

    } else if(type === 'textarea') {

        input = document.createElement('textarea');
        input.rows = 2;

    } else if(type === 'gender' || type === 'marital' || type === 'relationship' || type === 'nationality') {

        input = document.createElement('select');

        let options = [];

        if(type === 'gender') {
            options = ['Male','Female'];
        }

        if(type === 'marital') {
            options = ['Single','Married','Divorced','Widowed'];
        }

        if(type === 'relationship') {
            options = ['Spouse','Father','Mother','Son','Daughter','Sibling','Relative','Friend','Guardian','Other'];
        }

        if(type === 'nationality') {
            options = NATIONALITIES;
        }

        const empty = document.createElement('option');
        empty.value = '';
        empty.textContent = '- Select -';
        input.appendChild(empty);

        options.forEach(option => {
            const opt = document.createElement('option');
            opt.value = option;
            opt.textContent = option;
            input.appendChild(opt);
        });

    } else if(FORMATS[type]) {

        input = document.createElement('input');
        input.type = 'text';
        input.pattern = FORMATS[type].pattern;
        input.title = FORMATS[type].title;
        input.placeholder = FORMATS[type].placeholder;
        input.maxLength = FORMATS[type].maxLength;
        if(type === 'ic') input.addEventListener('blur', function () { this.value = this.value.replace(/[^0-9]/g, ''); });
        if(type === 'passport') {
            input.style.textTransform = 'uppercase';
            input.addEventListener('input', function () {
                var s = this.selectionStart, e = this.selectionEnd;
                this.value = this.value.toUpperCase();
                try { this.setSelectionRange(s, e); } catch (x) { }
            });
        }
        if(type === 'phone') input.addEventListener('blur', function () {
            var d = this.value.replace(/[^0-9]/g, '');
            if(d.indexOf('60') === 0) d = '0' + d.substr(2);
            this.value = d;
        });

    } else {

        input = document.createElement('input');
        input.type = type;

    }

    input.name = 't_' + name + '[]';
    if(UPPER_FIELDS.indexOf(input.name) >= 0) input.style.textTransform = 'uppercase';
    input.required = true;
    input.className = baseClass;
    input.dataset.ftype = type;
    input.dataset.fname = name;
    if(!input.placeholder && PLACEHOLDERS[name]) input.placeholder = PLACEHOLDERS[name];
    if(type === 'date') {
        const todayStr = new Date().toISOString().slice(0, 10);
        if(name === 'dateOfBirth' || name === 'passportIssueDate') input.max = todayStr;
        if(name === 'passportExpiryDate') { const t = new Date(); t.setDate(t.getDate() + 1); input.min = t.toISOString().slice(0, 10); }
    }

    const errorElement = document.createElement('p');
    errorElement.className = 'field-error mt-1 hidden text-xs text-red-600';

    ['blur', 'change'].forEach(function (ev) { input.addEventListener(ev, function () { input.dataset.touched = '1'; checkField(input); }); });
    input.addEventListener('input', function () { if(input.dataset.touched) checkField(input); });

    if(religionSel) input.classList.add('hidden');

    wrapper.appendChild(labelElement);
    if(religionSel) wrapper.appendChild(religionSel);
    wrapper.appendChild(input);
    wrapper.appendChild(errorElement);

    return wrapper;
}


function makeCard() {

    const template = document.getElementById('tpl-traveler');
    const card = template.content.cloneNode(true);

    const fieldsContainer = card.querySelector('#travelerFields');
    const kinContainer = card.querySelector('#kinFields');

    fields.forEach(field => {
        fieldsContainer.appendChild(createField(field));
    });

    kinFields.forEach(field => {
        kinContainer.appendChild(createField(field));
    });

    document.getElementById('travelers').appendChild(card);

    renumber();
    lucide.createIcons();

    return document.querySelector('#travelers .traveler:last-child');
}


function fillCard(card,data) {

    Object.keys(data).forEach(key => {

        const input = card.querySelector('[name="t_'+key+'[]"]');

        if(input) {
            let val = data[key] || '';
            if(input.tagName === 'SELECT' && val) {
                // match the saved value ignoring capital letters so no duplicate option is added
                const same = Array.from(input.options).filter(o => o.value.toLowerCase() === String(val).toLowerCase())[0];
                if(same) {
                    val = same.value;
                } else {
                    const extra = document.createElement('option');
                    extra.value = val;
                    extra.textContent = val;
                    input.appendChild(extra);
                }
            }
            if(UPPER_FIELDS.indexOf('t_' + key + '[]') >= 0) val = String(val).toUpperCase();
            input.value = val;
            if(input._sel) syncReligion(input);
        }

    });

    // Show the pictures that were already uploaded (coming back from the review page)
    [['icImage','ic-preview'],['passportImage','passport-preview'],['photoImage','photo-preview']].forEach(function (d) {
        const v = data[d[0]];
        const img = card.querySelector('.' + d[1]);
        if (v && img && v.indexOf('data:image') === 0) {
            img.src = v;
            img.classList.remove('hidden');
        }
    });

}


function addTraveler() {
    makeCard();
}


function setChip(index, on) {
    const chip = document.querySelector('.saved-chip[data-idx="' + index + '"]');
    if(!chip) return;
    chip.style.borderColor = on ? '#10b981' : '';
    chip.style.background = on ? '#ecfdf5' : '';
    chip.querySelector('.saved-x').classList.toggle('hidden', !on);
}

// Removes a traveler card and turns its "saved traveler" chip back to normal
function removeCard(card) {
    if(card.dataset.savedIdx !== undefined) setChip(card.dataset.savedIdx, false);
    card.remove();
    renumber();
    const msg = document.getElementById('savedMsg');
    if(msg) msg.classList.add('hidden');
}

function removeSaved(index) {
    const card = document.querySelector('#travelers .traveler[data-saved-idx="' + index + '"]');
    if(card) removeCard(card); else setChip(index, false);
}

function addFromSaved(index) {

    const existing = document.querySelector('#travelers .traveler[data-saved-idx="' + index + '"]');
    if(existing) {
        existing.scrollIntoView({ behavior: 'smooth', block: 'start' });
        return;
    }

    const card = makeCard();
    card.dataset.savedIdx = index;

    fillCard(card,saved[index]);

    const n = document.querySelectorAll('#travelers .traveler').length;
    const msg = document.getElementById('savedMsg');
    msg.textContent = '\u2713 ' + (saved[index].fullName || 'Traveler') + ' has been added as Traveler ' + n + ' below. Scroll down to check the details.';
    msg.classList.remove('hidden');

    setChip(index, true);

    card.scrollIntoView({ behavior: 'smooth', block: 'start' });
    card.style.transition = 'box-shadow .3s';
    card.style.boxShadow = '0 0 0 3px #10b981';
    setTimeout(function () { card.style.boxShadow = ''; }, 2000);

}


function isSelf() {

    const selected = document.querySelector(
        'input[name="accountHolderTravelling"]:checked'
    );

    return selected && selected.value === '1';

}


// Empties every field and picture of one traveler card (used when the customer switches to "booking for others")
function clearCard(card) {

    card.querySelectorAll('[name^="t_"]').forEach(input => {
        if(input.type === 'file') {
            input.value = '';
        } else if(input.tagName === 'SELECT') {
            input.selectedIndex = 0;
        } else {
            input.value = '';
        }
    });

    card.querySelectorAll('[name="t_religion[]"]').forEach(syncReligion);

    card.querySelectorAll('img[class*="-preview"]').forEach(img => {
        img.removeAttribute('src');
        img.classList.add('hidden');
    });

    card.querySelectorAll('.field-error').forEach(e => { e.textContent = ''; e.classList.add('hidden'); });

}


function toggleSelfTraveller() {

    const first = document.querySelector('#travelers .traveler');

    if(first) {
        if(isSelf()) {
            fillCard(first,profile);
        } else {
            clearCard(first);
        }
    }

    renumber();

}


function renumber() {

    document.querySelectorAll('#travelers .traveler').forEach((card,index) => {

        const title = card.querySelector('.tv-title');

        title.textContent =
            'Traveler ' + (index + 1) +
            (index === 0 && isSelf() ? ' (You)' : '');

        const removeButton = card.querySelector('.remove-btn');

        removeButton.style.display =
            index === 0 && isSelf() ? 'none' : '';

    });

}


function previewDoc(input,previewClass) {

    const card = input.closest('.traveler');

    const preview = card.querySelector('.' + previewClass);

    const file = input.files[0];

    if(!file) return;

    if(file.size > 5 * 1024 * 1024) {

        alert('File must not exceed 5MB.');

        input.value = '';
        preview.classList.add('hidden');

        return;

    }

    const extension = file.name.split('.').pop().toLowerCase();

    if(!['jpg','jpeg','png'].includes(extension)) {

        alert('Please upload a JPG or PNG picture.');
        input.value = '';

        return;

    }

    const hidden = card.querySelector('[name="t_' +
        (previewClass === 'ic-preview' ? 'icImage' :
        previewClass === 'passport-preview' ? 'passportImage' : 'photoImage') +
        '[]"]');

    if(extension === 'pdf') {

        hidden.value = 'PDF:' + file.name;

        preview.src = 'data:image/svg+xml,' + encodeURIComponent(
            '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="96"><rect width="100%" height="100%" fill="#f1f5f9"/><text x="50%" y="50%" font-size="16" fill="#0B2D4D" text-anchor="middle" dominant-baseline="middle">PDF</text></svg>'
        );

        preview.classList.remove('hidden');

    } else {

        // Shrink the picture (max 800px, JPEG) so it can be sent to the review page with the form
        const reader = new FileReader();

        reader.onload = function(event) {

            const img = new Image();

            img.onload = function() {

                const scale = Math.min(1, 800 / Math.max(img.width, img.height));
                const canvas = document.createElement('canvas');
                canvas.width = Math.round(img.width * scale);
                canvas.height = Math.round(img.height * scale);
                canvas.getContext('2d').drawImage(img, 0, 0, canvas.width, canvas.height);

                const small = canvas.toDataURL('image/jpeg', 0.65);

                hidden.value = small;
                preview.src = small;
                preview.classList.remove('hidden');

            };

            img.src = event.target.result;

        };

        reader.readAsDataURL(file);

    }

}


// Names, passport, place of birth, occupation and addresses become capital letters while the customer types.
// Email, drop-downs, dates and digits are left as they are. Works for every traveler card, also the ones added later.
var UPPER_FIELDS = ['t_fullName[]','t_fatherName[]','t_motherName[]','t_grandfatherName[]','t_familyName[]','t_passportNo[]','t_placeOfBirth[]','t_occupation[]','t_address[]','t_kinName[]','t_kinAddress[]'];
document.addEventListener('input', function (ev) {
    var t = ev.target;
    if(t && UPPER_FIELDS.indexOf(t.name) >= 0) {
        var s = t.selectionStart, e = t.selectionEnd;
        t.value = t.value.toUpperCase();
        try { t.setSelectionRange(s, e); } catch (x) { }
    }
}, true);

// ==========================================
// FORM VALIDATION
// ==========================================

document.getElementById('bookingForm').addEventListener('submit',function(event) {

    const travelers = document.querySelectorAll('#travelers .traveler');

    if(travelers.length < 1) {

        event.preventDefault();
        alert('At least one traveler is required.');

        return;

    }

    if(travelers.length > <%= availableSlots %>) {

        event.preventDefault();
        alert('Not enough available slots.');

        return;

    }

    let firstBad = null;

    travelers.forEach(card => {

        card.querySelectorAll('[data-ftype]').forEach(input => {

            input.dataset.touched = '1';

            if(!checkField(input) && !firstBad) {
                firstBad = input;
            }

        });

    });

    if(firstBad) {

        event.preventDefault();

        const target = (firstBad._sel && firstBad.classList.contains('hidden')) ? firstBad._sel : firstBad;
        target.scrollIntoView({ behavior: 'smooth', block: 'center' });
        target.focus();

        alert('Invalid or Incomplete Information');

    }

});


// INITIAL TRAVELERS (re-show what was typed if the server sent the form back, otherwise pre-fill from the profile)
if (prefill.length > 0) {
    prefill.forEach(function (t) { var c = makeCard(); fillCard(c, t); });
} else {
    addTraveler();
    fillCard(document.querySelector('#travelers .traveler'), profile);
}

renumber();

</script>

</body>
</html>
