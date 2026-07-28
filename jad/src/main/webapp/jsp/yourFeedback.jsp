<%--  
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" session="true"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="header.jsp"%>

<%
Integer loggedInUserId = (Integer) session.getAttribute("userId");

String successMessage = (String) session.getAttribute("feedbackSuccessMessage");

String errorMessage = (String) session.getAttribute("feedbackErrorMessage");

if (successMessage != null) {

	session.removeAttribute("feedbackSuccessMessage");
}

if (errorMessage != null) {

	session.removeAttribute("feedbackErrorMessage");
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Your Feedback | Shiny</title>

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/home.css?v=3">

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/yourFeedback.css?v=7">

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/authModal.css?v=3">

</head>

<body>

	<main class="feedback-page">

		<section class="feedback-header">

			<div class="feedback-heading-content">

				<p class="feedback-page-label">Customer Feedback</p>

				<h1>Your Feedback</h1>

				<p class="feedback-page-description">View, update, or remove
					feedback you submitted for completed cleaning services.</p>

			</div>

			<a href="<%=request.getContextPath()%>/jsp/serviceHistory.jsp"
				class="create-feedback-btn"> <span class="button-icon"
				aria-hidden="true"> &#9733; </span> Give Feedback

			</a>

		</section>

		<%
		if (loggedInUserId == null) {
		%>

		<section class="feedback-state-card">

			<div class="state-icon">!</div>

			<h2>Login Required</h2>

			<p>Please log in before viewing your submitted feedback.</p>

			<a href="<%=request.getContextPath()%>/jsp/login.jsp"
				class="feedback-primary-button"> Login </a>

		</section>

		<%
		} else {

		String sql = "SELECT " + "f.id AS feedback_id, " + "f.comment AS feedback_comment, " + "f.rating, "
				+ "f.bookingid AS booking_id, " + "f.created AS feedback_created, " + "s.name AS service_name, "
				+ "s.image AS service_image, " + "b.booking_date, " + "b.booking_time " + "FROM feedback f "
				+ "JOIN bookings b " + "ON f.bookingid = b.id " + "JOIN service s " + "ON f.serviceid = s.id "
				+ "WHERE f.userid = ? " + "ORDER BY f.created DESC";

		boolean hasFeedback = false;
		boolean queryFailed = false;
		%>

		<section class="feedback-list">

			<%
			try (Connection connection = DBConnection.getConnection();

					PreparedStatement statement = connection.prepareStatement(sql)) {

				statement.setInt(1, loggedInUserId);

				try (ResultSet resultSet = statement.executeQuery()) {

					while (resultSet.next()) {

				hasFeedback = true;

				int feedbackId = resultSet.getInt("feedback_id");

				int bookingId = resultSet.getInt("booking_id");

				String serviceName = resultSet.getString("service_name");

				String serviceImage = resultSet.getString("service_image");

				String bookingDate = resultSet.getString("booking_date");

				String bookingTime = resultSet.getString("booking_time");

				String feedbackDate = resultSet.getString("feedback_created");

				String comments = resultSet.getString("feedback_comment");

				int rating = resultSet.getInt("rating");

				String imageUrl;

				if (serviceImage == null || serviceImage.trim().isEmpty()) {

					imageUrl = request.getContextPath() + "/gallery/default-image.jpg";

				} else {

					imageUrl = request.getContextPath() + "/" + serviceImage;
				}

				String displayedTime = bookingTime;

				if (bookingTime != null && bookingTime.length() >= 5) {

					displayedTime = bookingTime.substring(0, 5);
				}

				String displayedSubmittedDate = feedbackDate;

				if (feedbackDate != null && feedbackDate.length() >= 16) {

					displayedSubmittedDate = feedbackDate.substring(0, 16);
				}
			%>

			<article class="feedback-card">

				<div class="feedback-image-container">

					<img src="<%=imageUrl%>" alt="<%=serviceName%>"
						class="feedback-service-image">

					<div class="feedback-rating-overlay">

						<span aria-hidden="true"> &#9733; </span>

						<%=rating%>/5

					</div>

				</div>

				<div class="feedback-card-content">

					<div class="feedback-card-top">

						<p class="feedback-reference">
							Booking #<%=bookingId%>
						</p>

						<p class="feedback-submitted-date">
							Submitted
							<%=displayedSubmittedDate%>
						</p>

					</div>

					<h2>
						<%=serviceName%>
					</h2>

					<div class="feedback-meta">

						<div class="feedback-meta-item">

							<span class="meta-label"> Service Date </span> <strong>
								<%=bookingDate%>
							</strong>

						</div>

						<div class="feedback-meta-item">

							<span class="meta-label"> Time </span> <strong> <%=displayedTime%>
							</strong>

						</div>

					</div>

					<div class="rating-stars" aria-label="<%=rating%> out of 5 stars">

						<%
						for (int star = 1; star <= 5; star++) {
						%>

						<span
							class="<%=star <= rating ? "filled-star" : "empty-star"%>">

							&#9733; </span>

						<%
						}
						%>

						<span class="rating-number"> <%=rating%> out of 5
						</span>

					</div>

					<div class="feedback-comments">

						<span class="feedback-label"> Your Comments </span>

						<p>
							<%=comments == null || comments.trim().isEmpty() ? "No comments provided." : comments.trim()%>
						</p>

					</div>

					<div class="feedback-actions">

						<form
							action="<%=request.getContextPath()%>/jsp/updateFeedback.jsp"
							method="get">

							<input type="hidden" name="feedbackId" value="<%=feedbackId%>">

							<button type="submit" class="update-btn">

								<span aria-hidden="true"> &#9998; </span> Update

							</button>

						</form>

						<button type="button" class="delete-btn"
							data-feedback-id="<%=feedbackId%>"
							data-service-name="<%=serviceName%>">

							<span aria-hidden="true"> &times; </span> Delete

						</button>

					</div>

				</div>

			</article>

			<%
			}
			}

			} catch (SQLException e) {

			e.printStackTrace();
			queryFailed = true;
			}

			if (queryFailed) {
			%>

			<section class="feedback-state-card error-state">

				<div class="state-icon error-icon">!</div>

				<h2>Unable to Load Feedback</h2>

				<p>Your feedback could not be retrieved at the moment. Please
					try again later.</p>

				<a href="<%=request.getContextPath()%>/jsp/yourFeedback.jsp"
					class="feedback-primary-button"> Try Again </a>

			</section>

			<%
			} else if (!hasFeedback) {
			%>

			<section class="feedback-state-card">

				<div class="state-icon">&#9733;</div>

				<h2>No Feedback Yet</h2>

				<p>You have not submitted feedback for any completed service.
					Open your service history and choose a completed booking to rate
					the service.</p>

				<a href="<%=request.getContextPath()%>/jsp/serviceHistory.jsp"
					class="feedback-primary-button"> View Completed Services </a>

			</section>

			<%
			}
			%>

		</section>

		<%
		}
		%>

	</main>

	<%
	if (successMessage != null) {
	%>

	<div id="feedbackSuccessModal" class="auth-modal-overlay" role="dialog"
		aria-modal="true" aria-labelledby="feedbackSuccessTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon success">&#10003;</div>

			<h2 id="feedbackSuccessTitle">Success</h2>

			<p>
				<%=successMessage%>
			</p>

			<div class="auth-modal-actions">

				<button type="button" class="auth-modal-button"
					data-close-auth-modal="feedbackSuccessModal">Continue</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<%
	if (errorMessage != null) {
	%>

	<div id="feedbackErrorModal" class="auth-modal-overlay" role="dialog"
		aria-modal="true" aria-labelledby="feedbackErrorTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon error">!</div>

			<h2 id="feedbackErrorTitle">Unable to Complete Action</h2>

			<p>
				<%=errorMessage%>
			</p>

			<div class="auth-modal-actions">

				<button type="button" class="auth-modal-button"
					data-close-auth-modal="feedbackErrorModal">Close</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<div id="deleteFeedbackModal" class="auth-modal-overlay is-hidden"
		role="dialog" aria-modal="true" aria-labelledby="deleteFeedbackTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon warning">?</div>

			<h2 id="deleteFeedbackTitle">Delete Feedback?</h2>

			<p id="deleteFeedbackMessage">Are you sure you want to delete
				this feedback?</p>

			<div class="auth-modal-actions">

				<button type="button" id="cancelDeleteFeedback"
					class="auth-modal-button secondary">Cancel</button>

				<form method="post"
					action="<%=request.getContextPath()%>/jsp/deleteFeedback.jsp">

					<input type="hidden" id="deleteFeedbackId" name="feedbackId">

					<button type="submit" class="auth-modal-button danger-button">

						Delete</button>

				</form>

			</div>

		</div>

	</div>

	<script src="<%=request.getContextPath()%>/javaScript/authModal.js?v=1">
		
	</script>

	<script>
		const deleteFeedbackModal = document
				.getElementById("deleteFeedbackModal");

		const deleteFeedbackIdInput = document
				.getElementById("deleteFeedbackId");

		const deleteFeedbackMessage = document
				.getElementById("deleteFeedbackMessage");

		const cancelDeleteFeedback = document
				.getElementById("cancelDeleteFeedback");

		document
				.querySelectorAll(".delete-btn")
				.forEach(
						function(button) {

							button
									.addEventListener(
											"click",
											function() {

												const feedbackId = button
														.getAttribute("data-feedback-id");

												const serviceName = button
														.getAttribute("data-service-name");

												deleteFeedbackIdInput.value = feedbackId;

												deleteFeedbackMessage.textContent = "Are you sure you want to delete your feedback for "
														+ serviceName
														+ "? This action cannot be undone.";

												deleteFeedbackModal.classList
														.remove("is-hidden");
											});
						});

		cancelDeleteFeedback.addEventListener("click", function() {

			deleteFeedbackModal.classList.add("is-hidden");

			deleteFeedbackIdInput.value = "";
		});

		deleteFeedbackModal.addEventListener("click", function(event) {

			if (event.target === deleteFeedbackModal) {

				deleteFeedbackModal.classList.add("is-hidden");

				deleteFeedbackIdInput.value = "";
			}
		});

		document.addEventListener("keydown", function(event) {

			if (event.key === "Escape"
					&& !deleteFeedbackModal.classList.contains("is-hidden")) {

				deleteFeedbackModal.classList.add("is-hidden");

				deleteFeedbackIdInput.value = "";
			}
		});
	</script>

	<jsp:include page="../html/footer.html" />

</body>
</html>