<!--
JAD-CA1
Class-DIT/FT/2A/23
Student Name: Thiri Lae Win, Moe Myat Thwe
Admin No.: P2340739, P2340362
-->

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"
	session="true"%>

<%@ page import="com.cleaningService.dao.UserDAO"%>
<%@ page import="com.cleaningService.model.User"%>

<%
String registrationError = null;

/*
 * Keep previously entered values if registration fails.
 */
String previousName =
		request.getParameter("name") == null
				? ""
				: request.getParameter("name").trim();

String previousEmail =
		request.getParameter("email") == null
				? ""
				: request.getParameter("email").trim();

String previousPhone =
		request.getParameter("phoneNum") == null
				? ""
				: request.getParameter("phoneNum").trim();

String previousPostalCode =
		request.getParameter("postalcode") == null
				? ""
				: request.getParameter("postalcode").trim();

String previousAddress =
		request.getParameter("address") == null
				? ""
				: request.getParameter("address").trim();

/*
 * Process registration.
 */
if ("POST".equalsIgnoreCase(
		request.getMethod())) {

	request.setCharacterEncoding(
			"UTF-8");

	String name =
			request.getParameter(
					"name");

	String email =
			request.getParameter(
					"email");

	String password =
			request.getParameter(
					"password");

	String confirmedPassword =
			request.getParameter(
					"repassword");

	String phoneNumber =
			request.getParameter(
					"phoneNum");

	String postalCodeText =
			request.getParameter(
					"postalcode");

	String address =
			request.getParameter(
					"address");

	try {
		if (name == null
				|| name.trim().isEmpty()
				|| email == null
				|| email.trim().isEmpty()
				|| password == null
				|| password.isEmpty()
				|| confirmedPassword == null
				|| confirmedPassword.isEmpty()
				|| phoneNumber == null
				|| phoneNumber.trim().isEmpty()
				|| postalCodeText == null
				|| postalCodeText.trim().isEmpty()
				|| address == null
				|| address.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Please complete every required field.");
		}

		if (password.length() < 8) {

			throw new IllegalArgumentException(
					"Password must contain at least 8 characters.");
		}

		if (password.length() > 72) {

			throw new IllegalArgumentException(
					"Password must not exceed 72 characters.");
		}

		if (!password.equals(
				confirmedPassword)) {

			throw new IllegalArgumentException(
					"Password and confirmed password do not match.");
		}

		if (!phoneNumber
				.trim()
				.matches("[0-9+\\-\\s]{8,15}")) {

			throw new IllegalArgumentException(
					"Please enter a valid phone number.");
		}

		if (!postalCodeText
				.trim()
				.matches("\\d{6}")) {

			throw new IllegalArgumentException(
					"Postal code must contain exactly 6 numbers.");
		}

		int postalCode =
				Integer.parseInt(
						postalCodeText.trim());

		int customerRoleId = 2;

		User user =
				new User(
						name.trim(),
						email.trim(),
						password,
						phoneNumber.trim(),
						address.trim(),
						postalCode,
						customerRoleId);

		UserDAO userDAO =
				new UserDAO();

		boolean registered =
				userDAO.registerUser(
						user);

		if (!registered) {

			registrationError =
					"Registration failed. The email may already be registered.";

		} else {

			session.setAttribute(
					"registrationSuccess",
					"Your account has been created. You may now log in.");

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/login.jsp");

			return;
		}

	} catch (NumberFormatException e) {

		registrationError =
				"Postal code must contain numbers only.";

	} catch (IllegalArgumentException e) {

		registrationError =
				e.getMessage();
	}
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Register | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/auth.css?v=8">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/authModal.css?v=3">

	<link rel="stylesheet"
		href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

</head>

<body>

	<main class="auth-page">

		<div class="auth-card register-layout">

			<section class="auth-form-section register-form-section">

				<a
					class="auth-logo"
					href="<%=request.getContextPath()%>/jsp/home.jsp">

					<img
						src="<%=request.getContextPath()%>/gallery/ShinyLogo.jpg"
						alt="Shiny Logo">

					<span>
						Shiny
					</span>

				</a>

				<div class="auth-heading">

					<h1>
						Create an Account
					</h1>

					<p>
						Register to book and manage cleaning services.
					</p>

				</div>

				<form
					method="post"
					action="<%=request.getContextPath()%>/jsp/register.jsp"
					class="auth-form">

					<div class="form-grid">

						<div class="form-group">

							<label for="name">
								Name
							</label>

							<input
								type="text"
								id="name"
								name="name"
								value="<%=previousName%>"
								placeholder="Enter your name"
								autocomplete="name"
								maxlength="100"
								required>

						</div>

						<div class="form-group">

							<label for="email">
								Email
							</label>

							<input
								type="email"
								id="email"
								name="email"
								value="<%=previousEmail%>"
								placeholder="Enter your email"
								autocomplete="email"
								maxlength="255"
								required>

						</div>

						<div class="form-group">

							<label for="password">
								Password
							</label>

							<div class="password-container">

								<input
									type="password"
									id="password"
									name="password"
									placeholder="Create a password"
									minlength="8"
									maxlength="72"
									autocomplete="new-password"
									required>

								<button
									type="button"
									class="password-toggle-button"
									data-password-target="password"
									aria-label="Show password"
									aria-pressed="false">

									<i
										class="fa-regular fa-eye-slash"
										aria-hidden="true">
									</i>

								</button>

							</div>

						</div>

						<div class="form-group">

							<label for="repassword">
								Confirm Password
							</label>

							<div class="password-container">

								<input
									type="password"
									id="repassword"
									name="repassword"
									placeholder="Confirm your password"
									minlength="8"
									maxlength="72"
									autocomplete="new-password"
									required>

								<button
									type="button"
									class="password-toggle-button"
									data-password-target="repassword"
									aria-label="Show confirmed password"
									aria-pressed="false">

									<i
										class="fa-regular fa-eye-slash"
										aria-hidden="true">
									</i>

								</button>

							</div>

						</div>

						<div class="form-group">

							<label for="phoneNum">
								Phone Number
							</label>

							<input
								type="tel"
								id="phoneNum"
								name="phoneNum"
								value="<%=previousPhone%>"
								placeholder="Enter your phone number"
								autocomplete="tel"
								inputmode="tel"
								minlength="8"
								maxlength="15"
								pattern="[0-9+\-\s]{8,15}"
								title="Enter 8 to 15 characters using numbers, spaces, + or -."
								required>

						</div>

						<div class="form-group">

							<label for="postalcode">
								Postal Code
							</label>

							<input
								type="text"
								id="postalcode"
								name="postalcode"
								value="<%=previousPostalCode%>"
								inputmode="numeric"
								autocomplete="postal-code"
								placeholder="Enter 6-digit postal code"
								minlength="6"
								maxlength="6"
								pattern="\d{6}"
								title="Postal code must contain exactly 6 numbers."
								required>

						</div>

						<div class="form-group full-width">

							<label for="address">
								Address
							</label>

							<input
								type="text"
								id="address"
								name="address"
								value="<%=previousAddress%>"
								placeholder="Enter your address"
								autocomplete="street-address"
								maxlength="255"
								required>

						</div>

					</div>

					<button
						type="submit"
						class="auth-button">

						Register

					</button>

				</form>

				<p class="auth-switch">

					Already have an account?

					<a
						href="<%=request.getContextPath()%>/jsp/login.jsp">

						Login

					</a>

				</p>

			</section>

			<section class="auth-image-section">

				<div class="image-content">

					<img
						src="<%=request.getContextPath()%>/gallery/Cleaning_Staff_illustration.png"
						alt="Cleaning staff illustration">

					<h2>
						Join Shiny Today
					</h2>

					<p>
						Book reliable cleaning services and manage your
						appointments in one convenient place.
					</p>

				</div>

			</section>

		</div>

	</main>

	<%
	if (registrationError != null) {
	%>

	<div
		id="registrationErrorModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="registrationErrorTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon error">
				!
			</div>

			<h2 id="registrationErrorTitle">
				Unable to Register
			</h2>

			<p>
				<%=registrationError%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="registrationErrorModal">

					Review Details

				</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<script
		src="<%=request.getContextPath()%>/javaScript/authModal.js?v=1">
	</script>

	<script
		src="<%=request.getContextPath()%>/javaScript/passwordToggle.js?v=1">
	</script>

</body>

</html>