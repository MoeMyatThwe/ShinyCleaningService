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
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.Map"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="header.jsp"%>
<%@ include file="check.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Booking Details</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=3">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/bookingDetails.css?v=5">
</head>

<body>

	<%
	String categoryIdText =
			request.getParameter("category_id");

	String serviceIdText =
			request.getParameter("service_id");

	Integer categoryId = null;
	Integer serviceId = null;

	String serviceName = "";
	String serviceDescription = "";
	String serviceImagePath = null;

	double servicePrice = 0.0;

	String pageError = null;

	/*
	 * The user must be logged in before booking.
	 */
	if (userId == null) {

		pageError =
				"You need to log in before booking a service.";

	} else {

		try {
			if (categoryIdText == null
					|| categoryIdText.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Category ID is missing."
				);
			}

			if (serviceIdText == null
					|| serviceIdText.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Service ID is missing."
				);
			}

			categoryId =
					Integer.parseInt(
							categoryIdText
					);

			serviceId =
					Integer.parseInt(
							serviceIdText
					);

			String serviceSql =
					"SELECT id, name, description, price, " +
					"category_id, image " +
					"FROM service " +
					"WHERE id = ? " +
					"AND category_id = ?";

			try (
				Connection connection =
						DBConnection.getConnection();

				PreparedStatement statement =
						connection.prepareStatement(
								serviceSql
						)
			) {

				statement.setInt(
						1,
						serviceId
				);

				statement.setInt(
						2,
						categoryId
				);

				try (
					ResultSet resultSet =
							statement.executeQuery()
				) {

					if (resultSet.next()) {

						serviceName =
								resultSet.getString(
										"name"
								);

						serviceDescription =
								resultSet.getString(
										"description"
								);

						servicePrice =
								resultSet.getDouble(
										"price"
								);

						serviceImagePath =
								resultSet.getString(
										"image"
								);

					} else {

						pageError =
								"The selected service could not be found.";
					}
				}
			}

		} catch (NumberFormatException e) {

			pageError =
					"The category or service ID is invalid.";

		} catch (IllegalArgumentException e) {

			pageError =
					e.getMessage();

		} catch (SQLException e) {

			e.printStackTrace();

			pageError =
					"Unable to retrieve the service at the moment.";
		}
	}

	/*
	 * Process Add to Cart submission.
	 */
	if ("POST".equalsIgnoreCase(request.getMethod())
			&& pageError == null) {

		String bookingDate =
				request.getParameter("date");

		String bookingTime =
				request.getParameter("time");

		String durationText =
				request.getParameter("duration");

		String serviceAddress =
				request.getParameter("serviceAddress");

		String specialRequest =
				request.getParameter("specialRequest");

		try {
			if (bookingDate == null
					|| bookingDate.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Please select a booking date."
				);
			}

			if (bookingTime == null
					|| bookingTime.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Please select a booking time."
				);
			}

			if (durationText == null
					|| durationText.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Please enter the service duration."
				);
			}

			if (serviceAddress == null
					|| serviceAddress.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Please enter the service address."
				);
			}

			int duration =
					Integer.parseInt(
							durationText
					);

			if (duration < 1) {

				throw new IllegalArgumentException(
						"Duration must be at least one hour."
				);
			}

			if (specialRequest == null
					|| specialRequest.trim().isEmpty()) {

				specialRequest = "NA";
			}

			Map<String, Object> booking =
					new HashMap<>();

			/*
			 * These key names must match cart.jsp
			 * and CartCheckoutServlet.java.
			 */
			booking.put(
					"categoryId",
					categoryId
			);

			booking.put(
					"serviceId",
					serviceId
			);

			booking.put(
					"date",
					bookingDate
			);

			booking.put(
					"time",
					bookingTime
			);

			booking.put(
					"duration",
					duration
			);

			booking.put(
					"serviceAddress",
					serviceAddress.trim()
			);

			booking.put(
					"specialRequest",
					specialRequest.trim()
			);

			@SuppressWarnings("unchecked")
			ArrayList<Map<String, Object>> cart =
					(ArrayList<Map<String, Object>>)
					session.getAttribute("cart");

			if (cart == null) {
				cart = new ArrayList<>();
			}

			cart.add(booking);

			session.setAttribute(
					"cart",
					cart
			);

			/*
			 * Store a temporary success message.
			 * It is shown after redirect and removed afterward.
			 */
			session.setAttribute(
					"cartSuccessMessage",
					"Service added to your cart successfully."
			);

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/bookingDetails.jsp"
					+ "?category_id="
					+ categoryId
					+ "&service_id="
					+ serviceId
			);

			return;

		} catch (NumberFormatException e) {

			pageError =
					"Duration must be a valid number.";

		} catch (IllegalArgumentException e) {

			pageError =
					e.getMessage();
		}
	}

	String successMessage =
			(String) session.getAttribute(
					"cartSuccessMessage"
			);

	if (successMessage != null) {

		session.removeAttribute(
				"cartSuccessMessage"
		);
	}

	String imageUrl;

	if (serviceImagePath == null
			|| serviceImagePath.trim().isEmpty()) {

		imageUrl =
				request.getContextPath()
				+ "/gallery/default-image.jpg";

	} else {

		imageUrl =
				request.getContextPath()
				+ "/"
				+ serviceImagePath;
	}
	%>

	<%
	if (successMessage != null) {
	%>

	<div
		id="cartSuccessToast"
		class="cart-success-toast"
		role="status"
		aria-live="polite">

		<div class="cart-success-content">

			<div class="cart-success-icon"
				aria-hidden="true">

				&#10003;

			</div>

			<div class="cart-success-text">

				<strong>
					Added to cart
				</strong>

				<span>
					<%=successMessage%>
				</span>

			</div>

		</div>

		<div class="cart-success-actions">

			<a
				href="<%=request.getContextPath()%>/jsp/cart.jsp"
				class="toast-view-cart-button">

				View Cart

			</a>

			<button
				type="button"
				id="closeCartSuccess"
				class="toast-close-button"
				aria-label="Close notification">

				&times;

			</button>

		</div>

	</div>

	<%
	}
	%>

	<main class="booking-page-content">

		<a
			href="<%=request.getContextPath()%>/jsp/services.jsp?category_id=<%=categoryIdText == null ? "" : categoryIdText%>"
			class="back-to-services-button">

			<span aria-hidden="true">
				&larr;
			</span>

			Back to Services

		</a>

		<div class="booking-container">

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
			if (pageError == null) {
			%>

			<section class="service-summary">

				<h1>
					Booking for:
					<%=serviceName%>
				</h1>

				<p>
					<strong>Description:</strong>

					<%=serviceDescription%>
				</p>

				<p>
					<strong>Price:</strong>

					$<%=String.format("%.2f", servicePrice)%>
				</p>

				<div class="service-image-container">

					<img
						src="<%=imageUrl%>"
						alt="<%=serviceName%>"
						class="service-image">

				</div>

			</section>

<form
	method="post"
	class="booking-form">

	<input
		type="hidden"
		name="category_id"
		value="<%=categoryId%>">

	<input
		type="hidden"
		name="service_id"
		value="<%=serviceId%>">

	<div class="booking-form-grid">

		<div class="form-group">

			<label for="date">
				Select Date
			</label>

			<input
				type="date"
				id="date"
				name="date"
				required>

		</div>

		<div class="form-group">

			<label for="time">
				Select Time
			</label>

			<input
				type="time"
				id="time"
				name="time"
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
				min="1"
				value="1"
				required>

		</div>

		<div class="form-group">

			<label for="serviceAddress">
				Service Address
			</label>

			<input
				type="text"
				id="serviceAddress"
				name="serviceAddress"
				placeholder="Enter your service address"
				required>

		</div>

		<div class="form-group full-width">

			<label for="specialRequest">
				Special Request
			</label>

			<textarea
				id="specialRequest"
				name="specialRequest"
				rows="4"
				placeholder="Optional"></textarea>

		</div>

		<div class="buttons-container full-width">

			<a
				href="<%=request.getContextPath()%>/jsp/services.jsp?category_id=<%=categoryId%>"
				class="btn back-btn">

				Back to Services

			</a>

			<button
				type="submit"
				class="btn add-cart-btn">

				Add to Cart

			</button>

		</div>

	</div>

</form>

			<%
			}
			%>

		</div>

	</main>

	<script>
		const closeCartSuccessButton =
			document.getElementById(
				"closeCartSuccess"
			);

		const cartSuccessToast =
			document.getElementById(
				"cartSuccessToast"
			);

		if (closeCartSuccessButton
				&& cartSuccessToast) {

			closeCartSuccessButton.addEventListener(
				"click",
				function () {

					cartSuccessToast.classList.add(
						"hide"
					);
				}
			);
		}
	</script>

	<jsp:include page="../html/footer.html"/>

</body>
</html>