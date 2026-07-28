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

<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Cart | Shiny</title>

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=8">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/cart.css?v=5">

</head>

<body class="cart-page-body">

	<%@ include file="header.jsp"%>
	<%@ include file="check.jsp"%>

	<main class="cart-main">

		<nav
			class="cart-breadcrumb"
			aria-label="Breadcrumb">

			<a
				href="<%=request.getContextPath()%>/jsp/home.jsp">

				Home

			</a>

			<span aria-hidden="true">
				/
			</span>

			<a
				href="<%=request.getContextPath()%>/jsp/categories.jsp">

				Services

			</a>

			<span aria-hidden="true">
				/
			</span>

			<span
				class="current-page"
				aria-current="page">

				Cart

			</span>

		</nav>

		<section class="cart-container">

			<div class="cart-heading">

				<div>

					<h1 class="cart-header">
						My Cart
					</h1>

					<p class="service-info">

						Review your selected services before proceeding
						to secure payment.

					</p>

				</div>

				<a
					href="<%=request.getContextPath()%>/jsp/categories.jsp"
					class="continue-shopping-link">

					Continue Browsing

				</a>

			</div>

			<%
			String stripeCheckoutError =
					(String) session.getAttribute(
							"stripeCheckoutError");

			if (stripeCheckoutError != null) {

				session.removeAttribute(
						"stripeCheckoutError");
			%>

			<div
				class="cart-message error-message show"
				role="alert">

				<%=stripeCheckoutError%>

			</div>

			<%
			}
			%>

			<%
			String cartSuccessMessage =
					(String) session.getAttribute(
							"cartSuccessMessage");

			if (cartSuccessMessage != null) {

				session.removeAttribute(
						"cartSuccessMessage");
			%>

			<div
				class="cart-message success-message show"
				role="status">

				<%=cartSuccessMessage%>

			</div>

			<%
			}
			%>

			<%
			String cartErrorMessage =
					(String) session.getAttribute(
							"cartErrorMessage");

			if (cartErrorMessage != null) {

				session.removeAttribute(
						"cartErrorMessage");
			%>

			<div
				class="cart-message error-message show"
				role="alert">

				<%=cartErrorMessage%>

			</div>

			<%
			}
			%>

			<p
				id="selectionMessage"
				class="cart-message error-message client-message"
				aria-live="polite">
			</p>

			<form
				id="cartForm"
				action="<%=request.getContextPath()%>/CreateStripeCheckoutSessionServlet"
				method="post">

				<%
				@SuppressWarnings("unchecked")
				List<Map<String, Object>> cart =
						(List<Map<String, Object>>)
						session.getAttribute("cart");

				if (cart == null
						|| cart.isEmpty()) {
				%>

				<div class="empty-cart-section">

					<div
						class="empty-cart-icon"
						aria-hidden="true">

						<svg
							viewBox="0 0 24 24"
							aria-hidden="true">

							<path
								d="M3 4h2l2.4 10.2a2 2 0 0 0 2 1.5h7.8a2 2 0 0 0 1.9-1.4L21 8H7">
							</path>

							<circle cx="10" cy="20" r="1.5"></circle>
							<circle cx="18" cy="20" r="1.5"></circle>

						</svg>

					</div>

					<h2>
						Your cart is empty
					</h2>

					<p class="empty-cart">

						Explore our cleaning categories and add a service
						to begin your booking.

					</p>

					<a
						href="<%=request.getContextPath()%>/jsp/categories.jsp"
						class="browse-services-btn">

						Browse Services

					</a>

				</div>

				<%
				} else {
				%>

				<div class="cart-selection-toolbar">

					<label class="select-all-label">

						<input
							type="checkbox"
							id="selectAllServices">

						<span>
							Select all services
						</span>

					</label>

					<p class="selected-service-summary">

						<span id="serviceCount">
							0
						</span>

						service(s) selected

					</p>

				</div>

				<div class="cart-items">

					<%
					for (int index = 0;
							index < cart.size();
							index++) {

						Map<String, Object> item =
								cart.get(index);

						Object serviceIdValue =
								item.get("serviceId");

						if (serviceIdValue == null) {
							continue;
						}

						int serviceId;

						try {
							serviceId =
									Integer.parseInt(
											serviceIdValue
												.toString());

						} catch (NumberFormatException e) {

							continue;
						}

						String serviceName =
								"Unknown Service";

						String imagePath = null;

						double hourlyPrice = 0.0;

						String serviceSql =
								"SELECT name, image, price " +
								"FROM service " +
								"WHERE id = ?";

						try (
							Connection connection =
									DBConnection.getConnection();

							PreparedStatement statement =
									connection.prepareStatement(
											serviceSql)
						) {

							statement.setInt(
									1,
									serviceId);

							try (
								ResultSet resultSet =
										statement.executeQuery()
							) {

								if (resultSet.next()) {

									serviceName =
											resultSet.getString(
													"name");

									imagePath =
											resultSet.getString(
													"image");

									hourlyPrice =
											resultSet.getDouble(
													"price");
								}
							}

						} catch (SQLException e) {

							e.printStackTrace();
						}

						String date =
								String.valueOf(
										item.getOrDefault(
												"date",
												"Not specified"));

						String time =
								String.valueOf(
										item.getOrDefault(
												"time",
												"Not specified"));

						String address =
								String.valueOf(
										item.getOrDefault(
												"serviceAddress",
												"Not specified"));

						String specialRequest =
								String.valueOf(
										item.getOrDefault(
												"specialRequest",
												"NA"));

						int duration = 1;

						Object durationValue =
								item.get("duration");

						if (durationValue != null) {

							try {
								duration =
										Integer.parseInt(
												durationValue
													.toString());

							} catch (NumberFormatException e) {

								duration = 1;
							}
						}

						double totalPrice =
								hourlyPrice * duration;

						String imageUrl;

						if (imagePath == null
								|| imagePath.trim().isEmpty()) {

							imageUrl =
									request.getContextPath()
									+ "/gallery/default-image.jpg";

						} else {

							imageUrl =
									request.getContextPath()
									+ "/"
									+ imagePath;
						}
					%>

					<article class="cart-item">

						<div class="cart-item-selection">

							<input
								type="checkbox"
								name="selectedItems"
								value="<%=index%>"
								class="cart-checkbox"
								aria-label="Select <%=serviceName%>">

						</div>

						<div class="cart-item-image">

							<img
								src="<%=imageUrl%>"
								alt="<%=serviceName%>">

						</div>

						<div class="cart-item-details">

							<div class="cart-item-title-row">

								<div>

									<span class="cart-item-label">
										Cleaning Service
									</span>

									<h2>
										<%=serviceName%>
									</h2>

								</div>

								<p
									class="cart-price"
									data-price="<%=String.format(
											java.util.Locale.US,
											"%.2f",
											totalPrice)%>">

									$<%=String.format(
											java.util.Locale.US,
											"%.2f",
											totalPrice)%>

								</p>

							</div>

							<div class="cart-details-grid">

								<div class="cart-detail">

									<span class="detail-label">
										Date
									</span>

									<span class="detail-value">
										<%=date%>
									</span>

								</div>

								<div class="cart-detail">

									<span class="detail-label">
										Time
									</span>

									<span class="detail-value">
										<%=time%>
									</span>

								</div>

								<div class="cart-detail">

									<span class="detail-label">
										Duration
									</span>

									<span class="detail-value">
										<%=duration%> hour(s)
									</span>

								</div>

								<div class="cart-detail">

									<span class="detail-label">
										Hourly Price
									</span>

									<span class="detail-value">

										$<%=String.format(
												java.util.Locale.US,
												"%.2f",
												hourlyPrice)%>

									</span>

								</div>

								<div class="cart-detail full-width">

									<span class="detail-label">
										Service Address
									</span>

									<span class="detail-value">
										<%=address%>
									</span>

								</div>

								<div class="cart-detail full-width">

									<span class="detail-label">
										Special Request
									</span>

									<span class="detail-value">

										<%="NA".equalsIgnoreCase(
												specialRequest)
												? "None"
												: specialRequest%>

									</span>

								</div>

							</div>

						</div>

						<div class="cart-item-actions">

							<button
								type="submit"
								name="remove"
								value="<%=index%>"
								class="remove-btn"
								formaction="<%=request.getContextPath()%>/CartCheckoutServlet"
								formnovalidate>

								Remove

							</button>

						</div>

					</article>

					<%
					}
					%>

				</div>

				<aside class="cart-summary">

					<div class="summary-heading">

						<h2>
							Payment Summary
						</h2>

						<p>
							Only selected services will be sent to Stripe.
						</p>

					</div>

					<div class="summary-row">

						<span>
							Selected services
						</span>

						<strong id="summaryServiceCount">
							0
						</strong>

					</div>

					<div class="summary-row subtotal-row">

						<span>
							Subtotal
						</span>

						<strong id="subtotal">
							$0.00
						</strong>

					</div>

					<p class="payment-note">

						Your booking will only be created after Stripe
						confirms a successful payment.

					</p>

					<button
						type="submit"
						name="checkout"
						value="true"
						class="checkout-btn">

						Proceed to Stripe Payment

					</button>

				</aside>

				<%
				}
				%>

			</form>

		</section>

	</main>

	<div class="cart-page-footer">

		<jsp:include page="../html/footer.html"/>

	</div>

	<script>
		const cartForm =
			document.getElementById(
				"cartForm"
			);

		const cartCheckboxes =
			document.querySelectorAll(
				".cart-checkbox"
			);

		const selectAllServices =
			document.getElementById(
				"selectAllServices"
			);

		const serviceCount =
			document.getElementById(
				"serviceCount"
			);

		const summaryServiceCount =
			document.getElementById(
				"summaryServiceCount"
			);

		const subtotalElement =
			document.getElementById(
				"subtotal"
			);

		const selectionMessage =
			document.getElementById(
				"selectionMessage"
			);

		function updateSummary() {

			let subtotal = 0;
			let selectedCount = 0;

			cartCheckboxes.forEach(
				function (checkbox) {

					if (!checkbox.checked) {
						return;
					}

					const cartItem =
						checkbox.closest(
							".cart-item"
						);

					const priceElement =
						cartItem
							? cartItem.querySelector(
								".cart-price"
							)
							: null;

					const price =
						priceElement
							? Number.parseFloat(
								priceElement.dataset.price
							)
							: 0;

					if (!Number.isNaN(price)) {
						subtotal += price;
					}

					selectedCount++;
				}
			);

			if (serviceCount) {

				serviceCount.textContent =
					String(selectedCount);
			}

			if (summaryServiceCount) {

				summaryServiceCount.textContent =
					String(selectedCount);
			}

			if (subtotalElement) {

				subtotalElement.textContent =
					"$"
					+ subtotal.toFixed(2);
			}

			if (selectAllServices) {

				const allSelected =
					cartCheckboxes.length > 0
					&& selectedCount
						=== cartCheckboxes.length;

				selectAllServices.checked =
					allSelected;

				selectAllServices.indeterminate =
					selectedCount > 0
					&& !allSelected;
			}

			if (selectedCount > 0
					&& selectionMessage) {

				selectionMessage.textContent =
					"";

				selectionMessage.classList.remove(
					"show"
				);
			}
		}

		cartCheckboxes.forEach(
			function (checkbox) {

				checkbox.addEventListener(
					"change",
					updateSummary
				);
			}
		);

		if (selectAllServices) {

			selectAllServices.addEventListener(
				"change",
				function () {

					cartCheckboxes.forEach(
						function (checkbox) {

							checkbox.checked =
								selectAllServices.checked;
						}
					);

					updateSummary();
				}
			);
		}

		if (cartForm) {

			cartForm.addEventListener(
				"submit",
				function (event) {

					const clickedButton =
						event.submitter;

					if (!clickedButton) {
						return;
					}

					if (clickedButton.name === "remove") {
						return;
					}

					if (clickedButton.name === "checkout") {

						const hasSelectedService =
							Array.from(
								cartCheckboxes
							).some(
								function (checkbox) {

									return checkbox.checked;
								}
							);

						if (!hasSelectedService) {

							event.preventDefault();

							if (selectionMessage) {

								selectionMessage.textContent =
									"Please select at least one service before payment.";

								selectionMessage.classList.add(
									"show"
								);

								selectionMessage.scrollIntoView({
									behavior: "smooth",
									block: "center"
								});
							}
						}
					}
				}
			);
		}

		updateSummary();
	</script>

</body>

</html>