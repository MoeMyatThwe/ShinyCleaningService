<%--  
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"
	session="true"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>

<%@ page import="com.cleaningService.dao.FeedbackDAO"%>
<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="header.jsp"%>

<%
Integer loggedInUserId =
		(Integer) session.getAttribute("userId");

String bookingIdText =
		request.getParameter("bookingId");

String serviceIdText =
		request.getParameter("serviceId");

Integer bookingId = null;
Integer serviceId = null;

String serviceName = "";
String serviceImage = "";
String pageError = null;

String previousFeedback =
		request.getParameter("feedback") == null
				? ""
				: request.getParameter("feedback");

String previousRating =
		request.getParameter("rating") == null
				? ""
				: request.getParameter("rating");

if (loggedInUserId == null) {

	pageError =
			"Please log in to give feedback.";

} else if (bookingIdText == null
		|| bookingIdText.trim().isEmpty()
		|| serviceIdText == null
		|| serviceIdText.trim().isEmpty()) {

	pageError =
			"The booking information is missing.";

} else {

	try {
		bookingId =
				Integer.parseInt(
						bookingIdText.trim());

		serviceId =
				Integer.parseInt(
						serviceIdText.trim());

		String sql =
				"SELECT " +
				"s.name AS service_name, " +
				"s.image AS service_image, " +
				"b.status " +
				"FROM bookings b " +
				"JOIN service s " +
				"ON b.serviceid = s.id " +
				"WHERE b.id = ? " +
				"AND b.serviceid = ? " +
				"AND b.userid = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(1, bookingId);
			statement.setInt(2, serviceId);
			statement.setInt(3, loggedInUserId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (!resultSet.next()) {

					pageError =
							"The selected booking could not be found.";

				} else {

					serviceName =
							resultSet.getString(
									"service_name");

					serviceImage =
							resultSet.getString(
									"service_image");

					String status =
							resultSet.getString(
									"status");

					if (!"Completed".equalsIgnoreCase(
							status)) {

						pageError =
								"Feedback can only be submitted after the service is completed.";
					}
				}
			}
		}

	} catch (NumberFormatException e) {

		pageError =
				"The booking information is invalid.";

	} catch (SQLException e) {

		e.printStackTrace();

		pageError =
				"Unable to retrieve the booking at the moment.";
	}
}

if ("POST".equalsIgnoreCase(
		request.getMethod())
		&& pageError == null) {

	String ratingText =
			request.getParameter("rating");

	String comments =
			request.getParameter("feedback");

	try {
		if (ratingText == null
				|| ratingText.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Please select a rating.");
		}

		if (comments == null
				|| comments.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Please enter your feedback.");
		}

		int rating =
				Integer.parseInt(
						ratingText);

		if (rating < 1 || rating > 5) {

			throw new IllegalArgumentException(
					"Rating must be between one and five stars.");
		}

		FeedbackDAO feedbackDAO =
				new FeedbackDAO();

		if (feedbackDAO.feedbackExists(
				loggedInUserId,
				bookingId)) {

			throw new IllegalArgumentException(
					"You have already submitted feedback for this booking.");
		}

		boolean saved =
				feedbackDAO.addFeedback(
						loggedInUserId,
						bookingId,
						serviceId,
						comments.trim(),
						rating);

		if (saved) {

			session.setAttribute(
					"feedbackSuccessMessage",
					"Thank you. Your feedback was submitted successfully.");

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/yourFeedback.jsp");

			return;

		} else {

			pageError =
					"Your feedback could not be saved. Please try again.";
		}

	} catch (NumberFormatException e) {

		pageError =
				"The selected rating is invalid.";

	} catch (IllegalArgumentException e) {

		pageError =
				e.getMessage();
	}
}

String imageUrl;

if (serviceImage == null
		|| serviceImage.trim().isEmpty()) {

	imageUrl =
			request.getContextPath()
			+ "/gallery/default-image.jpg";

} else {

	imageUrl =
			request.getContextPath()
			+ "/"
			+ serviceImage;
}
%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Give Feedback | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=2">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/feedback.css?v=5">
</head>

<body>

	<main class="feedback-page">

		<a
			href="<%=request.getContextPath()%>/jsp/serviceHistory.jsp"
			class="feedback-back-button">

			<span aria-hidden="true">&larr;</span>

			Back to Service History

		</a>

		<section class="feedback-container">

			<div class="feedback-heading">

				<h1>Give Feedback</h1>

				<p>
					Share your experience with this cleaning service.
				</p>

			</div>

			<%
			if (pageError != null) {
			%>

			<div class="feedback-message error-message">
				<%=pageError%>
			</div>

			<%
			}
			%>

			<%
			if (pageError == null) {
			%>

			<div class="feedback-service-summary">

				<div class="feedback-image-container">

					<img
						src="<%=imageUrl%>"
						alt="<%=serviceName%>"
						class="feedback-service-image">

				</div>

				<div class="feedback-service-details">

					<span>Service</span>

					<h2>
						<%=serviceName%>
					</h2>

					<p>
						Booking #<%=bookingId%>
					</p>

				</div>

			</div>

			<form
				method="post"
				class="feedback-form">

				<input
					type="hidden"
					name="bookingId"
					value="<%=bookingId%>">

				<input
					type="hidden"
					name="serviceId"
					value="<%=serviceId%>">

				<fieldset class="rating-fieldset">

					<legend>
						Rate the Service
					</legend>

					<div class="star-rating">

						<input
							type="radio"
							id="star5"
							name="rating"
							value="5"
							<%= "5".equals(previousRating)
									? "checked"
									: "" %>>

						<label for="star5">
							&#9733;
						</label>

						<input
							type="radio"
							id="star4"
							name="rating"
							value="4"
							<%= "4".equals(previousRating)
									? "checked"
									: "" %>>

						<label for="star4">
							&#9733;
						</label>

						<input
							type="radio"
							id="star3"
							name="rating"
							value="3"
							<%= "3".equals(previousRating)
									? "checked"
									: "" %>>

						<label for="star3">
							&#9733;
						</label>

						<input
							type="radio"
							id="star2"
							name="rating"
							value="2"
							<%= "2".equals(previousRating)
									? "checked"
									: "" %>>

						<label for="star2">
							&#9733;
						</label>

						<input
							type="radio"
							id="star1"
							name="rating"
							value="1"
							<%= "1".equals(previousRating)
									? "checked"
									: "" %>
							required>

						<label for="star1">
							&#9733;
						</label>

					</div>

				</fieldset>

				<div class="feedback-form-group">

					<label for="feedback">
						Your Feedback
					</label>

					<textarea
						id="feedback"
						name="feedback"
						rows="5"
						maxlength="1000"
						placeholder="Tell us what went well or what could be improved"
						required><%=previousFeedback%></textarea>

					<p class="feedback-help-text">
						Maximum 1,000 characters.
					</p>

				</div>

				<button
					type="submit"
					class="submit-btn">

					Submit Feedback

				</button>

			</form>

			<%
			}
			%>

		</section>

	</main>

	<jsp:include page="../html/footer.html"/>

</body>
</html>