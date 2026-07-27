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

<%@ include file="header.jsp"%>
<%@ include file="check.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Cart | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=2">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/cart.css?v=4">

</head>

<body>

	<main class="cart-container">

		<h1 class="cart-header">
			My Cart
		</h1>

		<p class="service-info">

			You have selected

			<span id="serviceCount">
				0
			</span>

			service(s) for payment.

		</p>

		<%
		String stripeCheckoutError =
				(String) session.getAttribute(
						"stripeCheckoutError");

		if (stripeCheckoutError != null) {

			session.removeAttribute(
					"stripeCheckoutError");
		%>

		<div class="cart-message error-message show">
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

		<div class="cart-message success-message show">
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

		<div class="cart-message error-message show">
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

				<p class="empty-cart">
					Your cart is empty.
				</p>

				<a
					href="<%=request.getContextPath()%>/jsp/categories.jsp"
					class="browse-services-btn">

					Browse Services

				</a>

			</div>

			<%
			} else {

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
										serviceIdValue.toString());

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
											durationValue.toString());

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

				<div class="cart-item-left">

					<input
						type="checkbox"
						name="selectedItems"
						value="<%=index%>"
						class="cart-checkbox">

					<div class="cart-item-image">

						<img
							src="<%=imageUrl%>"
							alt="<%=serviceName%>">

					</div>

				</div>

				<div class="cart-item-details">

					<h2>
						<%=serviceName%>
					</h2>

					<p class="cart-price">
						$<%=String.format(
								"%.2f",
								totalPrice)%>
					</p>

					<p>
						<strong>Hourly Price:</strong>

						$<%=String.format(
								"%.2f",
								hourlyPrice)%>
					</p>

					<p>
						<strong>Date:</strong>
						<%=date%>
					</p>

					<p>
						<strong>Time:</strong>
						<%=time%>
					</p>

					<p>
						<strong>Duration:</strong>
						<%=duration%> hour(s)
					</p>

					<p>
						<strong>Address:</strong>
						<%=address%>
					</p>

					<p>
						<strong>Special Request:</strong>

						<%="NA".equalsIgnoreCase(
								specialRequest)
								? "None"
								: specialRequest%>
					</p>

				</div>

				<div class="cart-item-right">

					<button
						type="submit"
						name="remove"
						value="<%=index%>"
						class="remove-btn"
						formaction="<%=request.getContextPath()%>/CartCheckoutServlet"
						formnovalidate>

						Remove from Cart

					</button>

				</div>

			</article>

			<%
				}
			%>

			<div class="cart-summary">

				<p class="total-price">

					Subtotal:

					<strong id="subtotal">
						$0.00
					</strong>

				</p>

				<button
					type="submit"
					name="checkout"
					value="true"
					class="checkout-btn">

					Pay with Stripe

				</button>

			</div>

			<%
			}
			%>

		</form>

	</main>

	<script>
		const cartForm =
			document.getElementById("cartForm");

		const cartCheckboxes =
			document.querySelectorAll(
				".cart-checkbox"
			);

		const cartPrices =
			document.querySelectorAll(
				".cart-price"
			);

		const serviceCount =
			document.getElementById(
				"serviceCount"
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
				function (checkbox, index) {

					if (checkbox.checked) {

						const priceText =
							cartPrices[index]
								? cartPrices[index]
										.textContent
								: "$0.00";

						const price =
							Number.parseFloat(
								priceText.replace(
									"$",
									""
								)
							);

						if (!Number.isNaN(price)) {
							subtotal += price;
						}

						selectedCount++;
					}
				}
			);

			if (serviceCount) {

				serviceCount.textContent =
					String(selectedCount);
			}

			if (subtotalElement) {

				subtotalElement.textContent =
					"$"
					+ subtotal.toFixed(2);
			}

			if (selectedCount > 0
					&& selectionMessage) {

				selectionMessage.textContent = "";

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

		if (cartForm) {

			cartForm.addEventListener(
				"submit",
				function (event) {

					const clickedButton =
						event.submitter;

					if (!clickedButton) {
						return;
					}

					/*
					 * Do not require checkbox selection
					 * when using Remove from Cart.
					 */
					if (clickedButton.name === "remove") {
						return;
					}

					if (clickedButton.name === "checkout") {

						const hasSelectedService =
							Array
								.from(cartCheckboxes)
								.some(
									function (checkbox) {

										return checkbox.checked;
									}
								);

						if (!hasSelectedService) {

							event.preventDefault();

							selectionMessage.textContent =
								"Please select at least one service before payment.";

							selectionMessage.classList.add(
								"show"
							);
						}
					}
				}
			);
		}

		updateSummary();
	</script>

	<div class="cart-page-footer">
		<jsp:include page="../html/footer.html"/>
	</div>

</body>
</html>