<%--  
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.cleaningService.dao.BookingDAO"%>
<%@ page import="com.cleaningService.model.Booking"%>

<%@ include file="authCheck.jsp"%>

<%
String bookingIdText =
		request.getParameter(
				"bookingId");

Booking booking = null;
String pageError = null;

if (bookingIdText == null
		|| bookingIdText.trim().isEmpty()) {

	pageError =
			"No booking was selected.";

} else {

	try {
		int bookingId =
				Integer.parseInt(
						bookingIdText);

		BookingDAO bookingDAO =
				new BookingDAO();

		booking =
				bookingDAO.retrieveBookingById(
						bookingId);

		if (booking == null) {

			pageError =
					"The selected booking could not be found.";
		}

	} catch (NumberFormatException e) {

		pageError =
				"The booking ID is invalid.";
	}
}

String servletError =
		(String) request.getAttribute(
				"bookingErrorMessage");

if (servletError != null) {

	pageError =
			servletError;

	if (booking == null
			&& bookingIdText != null) {

		try {
			BookingDAO bookingDAO =
					new BookingDAO();

			booking =
					bookingDAO.retrieveBookingById(
							Integer.parseInt(
									bookingIdText));

		} catch (NumberFormatException e) {

			booking = null;
		}
	}
}
%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Update Booking</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminUpdateBooking.css?v=1">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<a
		href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
		class="back-button">

		<span aria-hidden="true">&larr;</span>

		Back to Bookings

	</a>

	<main class="update-booking-content">

		<section class="page-heading">

			<h1>Update Booking</h1>

			<p>
				Update the booking schedule, address, price and status.
			</p>

		</section>

		<%
		if (pageError != null) {
		%>

		<div class="booking-message error-message">
			<%=pageError%>
		</div>

		<%
		}
		%>

		<%
		if (booking != null) {
		%>

		<section class="booking-summary">

			<div class="summary-item">

				<span>Booking ID</span>

				<strong>
					#<%=booking.getId()%>
				</strong>

			</div>

			<div class="summary-item">

				<span>Customer</span>

				<strong>
					<%=booking.getCustomerName()%>
				</strong>

				<small>
					<%=booking.getCustomerEmail()%>
				</small>

			</div>

			<div class="summary-item">

				<span>Service</span>

				<strong>
					<%=booking.getServiceName()%>
				</strong>

				<small>
					<%=booking.getCategoryName()%>
				</small>

			</div>

		</section>

		<section class="form-card">

			<form
				method="post"
				action="<%=request.getContextPath()%>/UpdateBookingServlet"
				class="booking-form">

				<input
					type="hidden"
					name="bookingId"
					value="<%=booking.getId()%>">

				<div class="form-grid">

					<div class="form-group">

						<label for="bookingDate">
							Booking Date
						</label>

						<input
							type="date"
							id="bookingDate"
							name="bookingDate"
							value="<%=booking.getDate()%>"
							required>

					</div>

					<div class="form-group">

						<label for="bookingTime">
							Booking Time
						</label>

						<input
							type="time"
							id="bookingTime"
							name="bookingTime"
							value="<%=booking.getTime() != null
									&& booking.getTime().length() >= 5
									? booking.getTime().substring(0, 5)
									: booking.getTime()%>"
							required>

					</div>

					<div class="form-group">

						<label for="duration">
							Duration in Hours
						</label>

						<input
							type="number"
							id="duration"
							name="duration"
							value="<%=booking.getDuration()%>"
							min="1"
							required>

					</div>

					<div class="form-group">

						<label for="totalPrice">
							Total Price
						</label>

						<input
							type="number"
							id="totalPrice"
							name="totalPrice"
							value="<%=String.format(
									"%.2f",
									booking.getTotalPrice())%>"
							min="0"
							step="0.01"
							required>

					</div>

					<div class="form-group">

						<label for="status">
							Status
						</label>

						<select
							id="status"
							name="status"
							required>

							<option
								value="Pending"
								<%="Pending".equalsIgnoreCase(
										booking.getStatus())
										? "selected"
										: ""%>>

								Pending

							</option>

							<option
								value="Confirmed"
								<%="Confirmed".equalsIgnoreCase(
										booking.getStatus())
										? "selected"
										: ""%>>

								Confirmed

							</option>

							<option
								value="In Progress"
								<%="In Progress".equalsIgnoreCase(
										booking.getStatus())
										? "selected"
										: ""%>>

								In Progress

							</option>

							<option
								value="Completed"
								<%="Completed".equalsIgnoreCase(
										booking.getStatus())
										? "selected"
										: ""%>>

								Completed

							</option>

							<option
								value="Cancelled"
								<%="Cancelled".equalsIgnoreCase(
										booking.getStatus())
										? "selected"
										: ""%>>

								Cancelled

							</option>

						</select>

					</div>

					<div class="form-group">

						<label for="cleanerId">
							Cleaner ID
						</label>

						<input
							type="number"
							id="cleanerId"
							name="cleanerId"
							value="<%=booking.getCleanerId() == null
									? ""
									: booking.getCleanerId()%>"
							min="1"
							placeholder="Optional">

					</div>

					<div class="form-group full-width">

						<label for="serviceAddress">
							Service Address
						</label>

						<textarea
							id="serviceAddress"
							name="serviceAddress"
							rows="3"
							required><%=booking.getServiceAddress()%></textarea>

					</div>

					<div class="form-group full-width">

						<label for="specialRequest">
							Special Request
						</label>

						<textarea
							id="specialRequest"
							name="specialRequest"
							rows="4"
							placeholder="No special request"><%=booking.getSpecialRequest() == null
									? ""
									: booking.getSpecialRequest()%></textarea>

					</div>

				</div>

				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						class="cancel-button">

						Cancel

					</a>

					<button
						type="submit"
						class="submit-button">

						Update Booking

					</button>

				</div>

			</form>

		</section>

		<%
		}
		%>

	</main>

</body>
</html>