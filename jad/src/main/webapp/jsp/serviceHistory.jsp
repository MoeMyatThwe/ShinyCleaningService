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

<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Locale"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Service History | Shiny</title>

	<link
		rel="stylesheet"
		href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=8">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/history.css?v=6">

</head>

<body class="service-history-page">

	<%@ include file="header.jsp"%>
	<%@ include file="check.jsp"%>

	<%
	String checkoutSuccessMessage =
			(String) session.getAttribute(
					"checkoutSuccessMessage");

	if (checkoutSuccessMessage != null) {

		session.removeAttribute(
				"checkoutSuccessMessage");
	}
	%>

	<%
	if (checkoutSuccessMessage != null) {
	%>

	<div
		id="historySuccessToast"
		class="history-success-toast"
		role="status"
		aria-live="polite">

		<div class="success-toast-content">

			<span
				class="success-toast-icon"
				aria-hidden="true">

				<i class="fa-solid fa-check"></i>

			</span>

			<div class="success-toast-text">

				<strong>
					Booking Confirmed
				</strong>

				<span>
					<%=checkoutSuccessMessage%>
				</span>

			</div>

		</div>

		<button
			type="button"
			id="closeHistoryToast"
			class="success-toast-close"
			aria-label="Close notification">

			<i
				class="fa-solid fa-xmark"
				aria-hidden="true">
			</i>

		</button>

	</div>

	<%
	}
	%>

	<main class="service-history-content">

		<nav
			class="history-breadcrumb"
			aria-label="Breadcrumb">

			<a
				href="<%=request.getContextPath()%>/jsp/home.jsp">

				Home

			</a>

			<span aria-hidden="true">
				/
			</span>

			<span
				class="current-page"
				aria-current="page">

				Service History

			</span>

		</nav>

		<section class="history-page-header">

			<div class="history-heading">

				<span class="history-eyebrow">
					My Bookings
				</span>

				<h1>
					Service History
				</h1>

				<p>
					View your upcoming and completed cleaning appointments,
					booking details and service status.
				</p>

			</div>

			<a
				href="<%=request.getContextPath()%>/jsp/categories.jsp"
				class="history-browse-button">

				<i
					class="fa-solid fa-plus"
					aria-hidden="true">
				</i>

				Book Another Service

			</a>

		</section>

		<%
		if (userId == null) {
		%>

		<section class="history-state-card">

			<div
				class="history-state-icon"
				aria-hidden="true">

				<i class="fa-solid fa-user-lock"></i>

			</div>

			<h2>
				Login Required
			</h2>

			<p>
				Please log in to view your service history.
			</p>

			<a
				href="<%=request.getContextPath()%>/jsp/login.jsp"
				class="history-primary-button">

				Login

			</a>

		</section>

		<%
		} else if ("admin".equalsIgnoreCase(
				role)) {
		%>

		<section class="history-state-card">

			<div
				class="history-state-icon"
				aria-hidden="true">

				<i class="fa-solid fa-user-shield"></i>

			</div>

			<h2>
				Customer Feature
			</h2>

			<p>
				Service history is available only for customer accounts.
			</p>

			<a
				href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp"
				class="history-primary-button">

				Return to Admin Dashboard

			</a>

		</section>

		<%
		} else {

			String bookingSql =
					"SELECT " +
					"b.id AS booking_id, " +
					"s.id AS service_id, " +
					"s.name AS service_name, " +
					"s.image AS service_image, " +
					"b.booking_date, " +
					"b.booking_time, " +
					"b.duration, " +
					"b.service_address, " +
					"b.special_request, " +
					"b.status, " +
					"b.total_price " +
					"FROM bookings b " +
					"JOIN service s " +
					"ON b.serviceid = s.id " +
					"WHERE b.userid = ? " +
					"ORDER BY b.booking_date DESC, " +
					"b.booking_time DESC";

			List<Integer> bookingIds =
					new ArrayList<>();

			List<Integer> serviceIds =
					new ArrayList<>();

			List<String> serviceNames =
					new ArrayList<>();

			List<String> imageUrls =
					new ArrayList<>();

			List<String> bookingDates =
					new ArrayList<>();

			List<String> bookingTimes =
					new ArrayList<>();

			List<Integer> durations =
					new ArrayList<>();

			List<String> serviceAddresses =
					new ArrayList<>();

			List<String> specialRequests =
					new ArrayList<>();

			List<String> statuses =
					new ArrayList<>();

			List<Double> totalPrices =
					new ArrayList<>();

			boolean queryFailed = false;

			try (
				Connection connection =
						DBConnection.getConnection();

				PreparedStatement statement =
						connection.prepareStatement(
								bookingSql)
			) {

				statement.setInt(
						1,
						userId);

				try (
					ResultSet resultSet =
							statement.executeQuery()
				) {

					while (resultSet.next()) {

						bookingIds.add(
								resultSet.getInt(
										"booking_id"));

						serviceIds.add(
								resultSet.getInt(
										"service_id"));

						serviceNames.add(
								resultSet.getString(
										"service_name"));

						String serviceImage =
								resultSet.getString(
										"service_image");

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

						imageUrls.add(
								imageUrl);

						bookingDates.add(
								resultSet.getString(
										"booking_date"));

						String bookingTime =
								resultSet.getString(
										"booking_time");

						if (bookingTime != null
								&& bookingTime.length() >= 5) {

							bookingTime =
									bookingTime.substring(
											0,
											5);
						}

						bookingTimes.add(
								bookingTime);

						durations.add(
								resultSet.getInt(
										"duration"));

						serviceAddresses.add(
								resultSet.getString(
										"service_address"));

						specialRequests.add(
								resultSet.getString(
										"special_request"));

						statuses.add(
								resultSet.getString(
										"status"));

						totalPrices.add(
								resultSet.getDouble(
										"total_price"));
					}
				}

			} catch (SQLException e) {

				e.printStackTrace();

				queryFailed = true;
			}

			int totalBookings =
					bookingIds.size();

			int completedBookings = 0;
			int upcomingBookings = 0;
			int cancelledBookings = 0;

			for (String bookingStatus : statuses) {

				if ("Completed".equalsIgnoreCase(
						bookingStatus)) {

					completedBookings++;

				} else if ("Cancelled".equalsIgnoreCase(
						bookingStatus)) {

					cancelledBookings++;

				} else {

					upcomingBookings++;
				}
			}
		%>

		<%
		if (queryFailed) {
		%>

		<section class="history-state-card error-state">

			<div
				class="history-state-icon"
				aria-hidden="true">

				<i class="fa-solid fa-triangle-exclamation"></i>

			</div>

			<h2>
				Unable to Load Bookings
			</h2>

			<p>
				Your service history could not be retrieved at the moment.
				Please try again later.
			</p>

			<button
				type="button"
				class="history-primary-button"
				onclick="window.location.reload()">

				Try Again

			</button>

		</section>

		<%
		} else if (bookingIds.isEmpty()) {
		%>

		<section class="history-state-card">

			<div
				class="history-state-icon"
				aria-hidden="true">

				<i class="fa-regular fa-calendar"></i>

			</div>

			<h2>
				No Bookings Yet
			</h2>

			<p>
				Your upcoming and completed cleaning services
				will appear here after you make a booking.
			</p>

			<a
				href="<%=request.getContextPath()%>/jsp/categories.jsp"
				class="history-primary-button">

				Browse Services

			</a>

		</section>

		<%
		} else {
		%>

		<section
			class="history-summary"
			aria-label="Booking summary">

			<div class="history-summary-card">

				<span
					class="summary-icon"
					aria-hidden="true">

					<i class="fa-solid fa-receipt"></i>

				</span>

				<div>

					<span class="summary-label">
						Total Bookings
					</span>

					<strong>
						<%=totalBookings%>
					</strong>

				</div>

			</div>

			<div class="history-summary-card">

				<span
					class="summary-icon"
					aria-hidden="true">

					<i class="fa-solid fa-clock"></i>

				</span>

				<div>

					<span class="summary-label">
						Upcoming
					</span>

					<strong>
						<%=upcomingBookings%>
					</strong>

				</div>

			</div>

			<div class="history-summary-card">

				<span
					class="summary-icon"
					aria-hidden="true">

					<i class="fa-solid fa-check"></i>

				</span>

				<div>

					<span class="summary-label">
						Completed
					</span>

					<strong>
						<%=completedBookings%>
					</strong>

				</div>

			</div>

			<div class="history-summary-card">

				<span
					class="summary-icon"
					aria-hidden="true">

					<i class="fa-solid fa-ban"></i>

				</span>

				<div>

					<span class="summary-label">
						Cancelled
					</span>

					<strong>
						<%=cancelledBookings%>
					</strong>

				</div>

			</div>

		</section>

		<section class="history-list">

			<%
			for (int bookingIndex = 0;
					bookingIndex < bookingIds.size();
					bookingIndex++) {

				int bookingId =
						bookingIds.get(
								bookingIndex);

				int serviceId =
						serviceIds.get(
								bookingIndex);

				String serviceName =
						serviceNames.get(
								bookingIndex);

				String imageUrl =
						imageUrls.get(
								bookingIndex);

				String bookingDate =
						bookingDates.get(
								bookingIndex);

				String displayedTime =
						bookingTimes.get(
								bookingIndex);

				int duration =
						durations.get(
								bookingIndex);

				String serviceAddress =
						serviceAddresses.get(
								bookingIndex);

				String specialRequest =
						specialRequests.get(
								bookingIndex);

				String status =
						statuses.get(
								bookingIndex);

				double totalPrice =
						totalPrices.get(
								bookingIndex);

				boolean noSpecialRequest =
						specialRequest == null
						|| specialRequest.trim().isEmpty()
						|| "NA".equalsIgnoreCase(
								specialRequest)
						|| "NIL".equalsIgnoreCase(
								specialRequest);

				String statusClass =
						"status-default";

				String statusIcon =
						"fa-circle-info";

				if ("Completed".equalsIgnoreCase(
						status)) {

					statusClass =
							"status-completed";

					statusIcon =
							"fa-circle-check";

				} else if ("In Progress".equalsIgnoreCase(
						status)) {

					statusClass =
							"status-progress";

					statusIcon =
							"fa-spinner";

				} else if ("Not Completed".equalsIgnoreCase(
						status)
						|| "Pending".equalsIgnoreCase(
								status)) {

					statusClass =
							"status-pending";

					statusIcon =
							"fa-clock";

				} else if ("Cancelled".equalsIgnoreCase(
						status)) {

					statusClass =
							"status-cancelled";

					statusIcon =
							"fa-circle-xmark";
				}
			%>

			<article class="history-card">

				<div class="history-image-container">

					<img
						src="<%=imageUrl%>"
						alt="<%=serviceName%>"
						class="history-service-image">

					<span class="history-booking-number">

						Booking #<%=bookingId%>

					</span>

				</div>

				<div class="history-card-content">

					<div class="history-card-header">

						<div>

							<span class="history-service-label">
								Cleaning Service
							</span>

							<h2>
								<%=serviceName%>
							</h2>

						</div>

						<span
							class="history-status <%=statusClass%>">

							<i
								class="fa-solid <%=statusIcon%>"
								aria-hidden="true">
							</i>

							<%=status == null
									|| status.trim().isEmpty()
										? "Unknown"
										: status%>

						</span>

					</div>

					<div class="history-details-grid">

						<div class="history-detail">

							<span class="detail-label">
								Date
							</span>

							<span class="detail-value">

								<i
									class="fa-regular fa-calendar"
									aria-hidden="true">
								</i>

								<%=bookingDate == null
										? "Not specified"
										: bookingDate%>

							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Time
							</span>

							<span class="detail-value">

								<i
									class="fa-regular fa-clock"
									aria-hidden="true">
								</i>

								<%=displayedTime == null
										? "Not specified"
										: displayedTime%>

							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Duration
							</span>

							<span class="detail-value">

								<i
									class="fa-solid fa-hourglass-half"
									aria-hidden="true">
								</i>

								<%=duration%>
								hour<%=duration == 1 ? "" : "s"%>

							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Total Paid
							</span>

							<span class="detail-value history-price">

								$<%=String.format(
										Locale.US,
										"%.2f",
										totalPrice)%>

							</span>

						</div>

					</div>

					<div class="history-information-section">

						<div class="history-address">

							<span class="detail-label">

								<i
									class="fa-solid fa-location-dot"
									aria-hidden="true">
								</i>

								Service Address

							</span>

							<p>

								<%=serviceAddress == null
										|| serviceAddress.trim().isEmpty()
											? "No address provided"
											: serviceAddress%>

							</p>

						</div>

						<%
						if (!noSpecialRequest) {
						%>

						<div class="history-request">

							<span class="detail-label">

								<i
									class="fa-regular fa-note-sticky"
									aria-hidden="true">
								</i>

								Special Request

							</span>

							<p>
								<%=specialRequest%>
							</p>

						</div>

						<%
						}
						%>

					</div>

					<%
					if ("Completed".equalsIgnoreCase(
							status)) {
					%>

					<div class="history-card-actions">

						<form
							method="get"
							action="<%=request.getContextPath()%>/jsp/feedback.jsp">

							<input
								type="hidden"
								name="bookingId"
								value="<%=bookingId%>">

							<input
								type="hidden"
								name="serviceId"
								value="<%=serviceId%>">

							<button
								type="submit"
								class="history-feedback-button">

								<i
									class="fa-regular fa-star"
									aria-hidden="true">
								</i>

								Give Feedback

							</button>

						</form>

					</div>

					<%
					}
					%>

				</div>

			</article>

			<%
			}
			%>

		</section>

		<%
		}
		%>

		<%
		}
		%>

	</main>

	<div class="history-page-footer">

		<jsp:include page="../html/footer.html"/>

	</div>

	<script>
		const historyToast =
			document.getElementById(
				"historySuccessToast"
			);

		const closeHistoryToast =
			document.getElementById(
				"closeHistoryToast"
			);

		function hideHistoryToast() {

			if (!historyToast) {
				return;
			}

			historyToast.classList.add(
				"hide"
			);
		}

		if (historyToast
				&& closeHistoryToast) {

			closeHistoryToast.addEventListener(
				"click",
				hideHistoryToast
			);

			window.setTimeout(
				hideHistoryToast,
				7000
			);
		}
	</script>

</body>

</html>