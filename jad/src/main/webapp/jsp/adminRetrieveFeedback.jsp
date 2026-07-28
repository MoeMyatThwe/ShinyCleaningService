<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name:  Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" session="true"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Customer Feedback | Shiny Admin</title>

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/adminRetrieveFeedback.css?v=2">
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<main class="admin-feedback-page">

		<section class="page-heading">

			<div class="heading-content">

				<p class="page-label">Customer Experience</p>

				<h1>Customer Feedback</h1>

				<p class="page-description">View ratings and comments submitted
					by customers for completed cleaning services.</p>

			</div>

			<div class="feedback-count-card">

				<span id="totalFeedbackCount"> 0 </span>

				<p>Total Feedback</p>

			</div>

		</section>

		<section class="feedback-tools">

			<div class="search-container">

				<span class="search-icon"> <i
					class="fa-solid fa-magnifying-glass"></i>
				</span> <input type="search" id="feedbackSearch"
					placeholder="Search customer, email, service or comment..."
					autocomplete="off">

			</div>

			<div class="filter-container">

				<label for="ratingFilter" class="filter-label"> Rating </label> <select
					id="ratingFilter" class="rating-filter">

					<option value="">All Ratings</option>

					<option value="5">5 Stars</option>

					<option value="4">4 Stars</option>

					<option value="3">3 Stars</option>

					<option value="2">2 Stars</option>

					<option value="1">1 Star</option>

					<option value="0">0 Stars</option>

				</select>

			</div>

			<button type="button" id="resetFeedbackFilters"
				class="reset-filter-button">Reset</button>

		</section>

		<section class="feedback-grid" id="feedbackGrid">

			<%
			String sql = "SELECT " + "f.id AS feedback_id, " + "f.comment AS feedback_comment, " + "f.rating, "
					+ "f.bookingid AS booking_id, " + "f.created AS feedback_created, " + "u.name AS customer_name, "
					+ "u.email AS customer_email, " + "s.name AS service_name, " + "s.image AS service_image " + "FROM feedback f "
					+ "JOIN users u " + "ON f.userid = u.id " + "JOIN service s " + "ON f.serviceid = s.id "
					+ "ORDER BY f.created DESC";

			boolean hasFeedback = false;
			boolean queryFailed = false;
			int totalFeedback = 0;

			try (Connection connection = DBConnection.getConnection();

					PreparedStatement statement = connection.prepareStatement(sql);

					ResultSet resultSet = statement.executeQuery()) {

				while (resultSet.next()) {

					hasFeedback = true;
					totalFeedback++;

					int feedbackId = resultSet.getInt("feedback_id");

					int bookingId = resultSet.getInt("booking_id");

					int rating = resultSet.getInt("rating");

					String comment = resultSet.getString("feedback_comment");

					String feedbackCreated = resultSet.getString("feedback_created");

					String customerName = resultSet.getString("customer_name");

					String customerEmail = resultSet.getString("customer_email");

					String serviceName = resultSet.getString("service_name");

					String serviceImage = resultSet.getString("service_image");

					String imageUrl;

					if (serviceImage == null || serviceImage.trim().isEmpty()) {

				imageUrl = request.getContextPath() + "/gallery/default-image.jpg";

					} else {

				imageUrl = request.getContextPath() + "/" + serviceImage;
					}

					String displayedDate = feedbackCreated;

					if (feedbackCreated != null && feedbackCreated.length() >= 16) {

				displayedDate = feedbackCreated.substring(0, 16);
					}

					String displayedComment;

					if (comment == null || comment.trim().isEmpty()) {

				displayedComment = "No comment was provided.";

					} else {

				displayedComment = comment.trim();
					}

					String searchableText = (customerName == null ? "" : customerName) + " "
					+ (customerEmail == null ? "" : customerEmail) + " " + (serviceName == null ? "" : serviceName) + " "
					+ displayedComment;
			%>

			<article class="feedback-card" data-rating="<%=rating%>"
				data-search="<%=searchableText.toLowerCase().replace("\"", "&quot;")%>">

				<div class="feedback-image-container">

					<img src="<%=imageUrl%>" alt="<%=serviceName%>"
						class="feedback-service-image">

					<div class="rating-badge">

						<span aria-hidden="true"> &#9733; </span>

						<%=rating%>/5

					</div>

				</div>

				<div class="feedback-card-content">

					<div class="feedback-card-header">

						<div>

							<p class="booking-reference">
								Booking #<%=bookingId%>
							</p>

							<h2>
								<%=serviceName%>
							</h2>

						</div>

						<p class="feedback-date">
							<%=displayedDate%>
						</p>

					</div>

					<div class="customer-details">

						<div class="customer-avatar">

							<%
							if (customerName != null && !customerName.trim().isEmpty()) {
							%>

							<%=customerName.trim().substring(0, 1).toUpperCase()%>

							<%
							} else {
							%>

							?

							<%
							}
							%>

						</div>

						<div class="customer-information">

							<strong> <%=customerName%>
							</strong> <a href="mailto:<%=customerEmail%>"> <%=customerEmail%>
							</a>

						</div>

					</div>

					<div class="feedback-stars" aria-label="<%=rating%> out of 5 stars">

						<%
						for (int star = 1; star <= 5; star++) {
						%>

						<span class="<%=star <= rating ? "filled-star" : "empty-star"%>">

							&#9733; </span>

						<%
						}
						%>

						<span class="rating-text"> <%=rating%> out of 5
						</span>

					</div>

					<div class="feedback-comment">

						<span class="comment-label"> Customer Comment </span>

						<p>
							<%=displayedComment%>
						</p>

					</div>

					<div class="feedback-card-footer">

						<span> Feedback ID: <strong>#<%=feedbackId%></strong>
						</span>

					</div>

				</div>

			</article>

			<%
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

				<p>Customer feedback could not be retrieved at the moment.
					Please try again later.</p>

				<a
					href="<%=request.getContextPath()%>/jsp/adminRetrieveFeedback.jsp"
					class="primary-button"> Try Again </a>

			</section>

			<%
			} else if (!hasFeedback) {
			%>

			<section class="feedback-state-card">

				<div class="state-icon">&#9733;</div>

				<h2>No Customer Feedback Yet</h2>

				<p>Customers have not submitted any feedback yet. Feedback will
					appear here after a customer rates a completed cleaning service.</p>

			</section>

			<%
			}
			%>

		</section>

		<div id="noSearchResults"
			class="feedback-state-card search-empty-state">

			<div class="state-icon">&#128269;</div>

			<h2>No Matching Feedback</h2>

			<p>No feedback matches your current search or rating filter.</p>

			<button type="button" id="clearSearchButton" class="primary-button">

				Clear Filters</button>

		</div>

	</main>

	<script>
		const feedbackSearch = document.getElementById("feedbackSearch");

		const ratingFilter = document.getElementById("ratingFilter");

		const resetFeedbackFilters = document
				.getElementById("resetFeedbackFilters");

		const clearSearchButton = document.getElementById("clearSearchButton");

		const feedbackCards = Array.from(document
				.querySelectorAll(".feedback-card"));

		const totalFeedbackCount = document
				.getElementById("totalFeedbackCount");

		const noSearchResults = document.getElementById("noSearchResults");

		totalFeedbackCount.textContent = String(feedbackCards.length);

		function filterFeedback() {

			const searchText = feedbackSearch.value.trim().toLowerCase();

			const selectedRating = ratingFilter.value;

			let visibleCount = 0;

			feedbackCards.forEach(function(card) {

				const searchableText = card.getAttribute("data-search") || "";

				const cardRating = card.getAttribute("data-rating") || "";

				const matchesSearch = searchableText.includes(searchText);

				const matchesRating = selectedRating === ""
						|| cardRating === selectedRating;

				const shouldShow = matchesSearch && matchesRating;

				card.style.display = shouldShow ? "" : "none";

				if (shouldShow) {
					visibleCount++;
				}
			});

			if (feedbackCards.length > 0 && visibleCount === 0) {

				noSearchResults.classList.add("show");

			} else {

				noSearchResults.classList.remove("show");
			}
		}

		function clearFilters() {

			feedbackSearch.value = "";
			ratingFilter.value = "";

			filterFeedback();

			feedbackSearch.focus();
		}

		feedbackSearch.addEventListener("input", filterFeedback);

		ratingFilter.addEventListener("change", filterFeedback);

		resetFeedbackFilters.addEventListener("click", clearFilters);

		clearSearchButton.addEventListener("click", clearFilters);
	</script>

</body>
</html>