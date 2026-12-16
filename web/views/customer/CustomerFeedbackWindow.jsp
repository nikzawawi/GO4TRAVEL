<%-- Feedback is submitted from the "My Bookings" page (FeedbackHandler). --%>
<% response.sendRedirect(request.getContextPath() + "/BookingHandler?action=myBookings"); %>
