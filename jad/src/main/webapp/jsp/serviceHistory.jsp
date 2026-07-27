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

<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="header.jsp"%>
<%@ include file="check.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Service History | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=2">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/history.css?v=5">
</head>

<body class="service-history-page">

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

				&#10003;

			</span>

			<div class="success-toast-text">

				<strong>Booking confirmed</strong>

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

			&times;

		</button>

	</div>

	<%
	}
	%>

	<main class="service-history-content">

		<section class="history-heading">

			<h1>My Service History</h1>

			<p>
				View your cleaning appointments and booking details.
			</p>

		</section>

		<%
		if (userId == null) {
		%>

		<section class="history-state-card">

			<div class="state-icon">
				<i class="fa-solid fa-user-lock"></i>
			</div>

			<h2>Login Required</h2>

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
		} else if ("admin".equalsIgnoreCase(role)) {
		%>

		<section class="history-state-card">

			<h2>Customer Feature</h2>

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

			String sql =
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

			boolean hasBookings = false;
			boolean queryFailed = false;
		%>

		<section class="history-list">

			<%
			try (
				Connection connection =
						DBConnection.getConnection();

				PreparedStatement statement =
						connection.prepareStatement(sql)
			) {

				statement.setInt(
						1,
						userId);

				try (
					ResultSet resultSet =
							statement.executeQuery()
				) {

					while (resultSet.next()) {

						hasBookings = true;

						int bookingId =
								resultSet.getInt(
										"booking_id");

						int serviceId =
								resultSet.getInt(
										"service_id");

						String serviceName =
								resultSet.getString(
										"service_name");

						String serviceImage =
								resultSet.getString(
										"service_image");

						String bookingDate =
								resultSet.getString(
										"booking_date");

						String bookingTime =
								resultSet.getString(
										"booking_time");

						int duration =
								resultSet.getInt(
										"duration");

						String serviceAddress =
								resultSet.getString(
										"service_address");

						String specialRequest =
								resultSet.getString(
										"special_request");

						String status =
								resultSet.getString(
										"status");

						double totalPrice =
								resultSet.getDouble(
										"total_price");

						boolean noSpecialRequest =
								specialRequest == null
								|| specialRequest.trim().isEmpty()
								|| "NA".equalsIgnoreCase(
										specialRequest)
								|| "NIL".equalsIgnoreCase(
										specialRequest);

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

						String statusClass =
								"status-default";

						if ("Completed".equalsIgnoreCase(
								status)) {

							statusClass =
									"status-completed";

						} else if ("In Progress".equalsIgnoreCase(
								status)) {

							statusClass =
									"status-progress";

						} else if ("Not Completed".equalsIgnoreCase(
								status)) {

							statusClass =
									"status-pending";

						} else if ("Cancelled".equalsIgnoreCase(
								status)) {

							statusClass =
									"status-cancelled";
						}

						String displayedTime =
								bookingTime;

						if (bookingTime != null
								&& bookingTime.length() >= 5) {

							displayedTime =
									bookingTime.substring(
											0,
											5);
						}
			%>

			<article class="history-card">

				<div class="history-image-container">

					<img
						src="<%=imageUrl%>"
						alt="<%=serviceName%>"
						class="history-service-image">

				</div>

				<div class="history-card-content">

					<div class="history-card-header">

						<div>

							<p class="booking-reference">
								Booking #<%=bookingId%>
							</p>

							<h2>
								<%=serviceName%>
							</h2>

						</div>

						<span class="history-status <%=statusClass%>">

							<%=status == null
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
								<%=bookingDate%>
							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Time
							</span>

							<span class="detail-value">
								<%=displayedTime%>
							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Duration
							</span>

							<span class="detail-value">
								<%=duration%>
								hour<%=duration == 1 ? "" : "s"%>
							</span>

						</div>

						<div class="history-detail">

							<span class="detail-label">
								Total
							</span>

							<span class="detail-value history-price">
								$<%=String.format(
										"%.2f",
										totalPrice)%>
							</span>

						</div>

					</div>

					<div class="history-address">

						<span class="detail-label">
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
							Special Request
						</span>

						<p>
							<%=specialRequest%>
						</p>

					</div>

					<%
					}
					%>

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
				}

			} catch (SQLException e) {

				e.printStackTrace();
				queryFailed = true;
			}

			if (queryFailed) {
			%>

			<section class="history-state-card error-state">

				<h2>Unable to Load Bookings</h2>

				<p>
					Your service history could not be retrieved at the moment.
					Please try again later.
				</p>

			</section>

			<%
			} else if (!hasBookings) {
			%>

			<section class="history-state-card">

				<h2>No Bookings Yet</h2>

				<p>
					Your completed and upcoming cleaning services
					will appear here.
				</p>

				<a
					href="<%=request.getContextPath()%>/jsp/categories.jsp"
					class="history-primary-button">

					Browse Services

				</a>

			</section>

			<%
			}
			%>

		</section>

		<%
		}
		%>

	</main>

	<script>
		const historyToast =
			document.getElementById(
				"historySuccessToast"
			);

		const closeHistoryToast =
			document.getElementById(
				"closeHistoryToast"
			);

		if (historyToast
				&& closeHistoryToast) {

			closeHistoryToast.addEventListener(
				"click",
				function () {

					historyToast.classList.add(
						"hide"
					);
				}
			);
		}
	</script>

	<jsp:include page="../html/footer.html"/>

</body>
</html>