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

<%@ page import="java.nio.charset.StandardCharsets"%>
<%@ page import="java.util.Base64"%>
<%@ page import="java.util.Calendar"%>

<%
String loginError = null;

/*
 * Registration success message.
 */
String registrationSuccess =
		(String) session.getAttribute(
				"registrationSuccess");

if (registrationSuccess != null) {

	session.removeAttribute(
			"registrationSuccess");
}

/*
 * Password-reset success message.
 */
String passwordResetSuccess =
		(String) session.getAttribute(
				"passwordResetSuccess");

if (passwordResetSuccess != null) {

	session.removeAttribute(
			"passwordResetSuccess");
}

/*
 * Keep the email after an unsuccessful login.
 */
String previousEmail =
		request.getParameter("email") == null
				? ""
				: request.getParameter("email").trim();

/*
 * Process login.
 */
if ("POST".equalsIgnoreCase(
		request.getMethod())) {

	request.setCharacterEncoding(
			"UTF-8");

	String email =
			request.getParameter(
					"email");

	String password =
			request.getParameter(
					"password");

	if (email == null
			|| email.trim().isEmpty()
			|| password == null
			|| password.isEmpty()) {

		loginError =
				"Please enter your email and password.";

	} else {

		String normalisedEmail =
				email.trim();

		UserDAO userDAO =
				new UserDAO();

		User user =
				userDAO.getUserByEmail(
						normalisedEmail,
						password);

		if (user == null) {

			loginError =
					"Login failed. Please check your email and password.";

		} else {

			int roleId =
					user.getRoleId();

			/*
			 * Store logged-in user details.
			 */
			session.setAttribute(
					"userRole",
					roleId);

			session.setAttribute(
					"userId",
					user.getId());

			session.setAttribute(
					"username",
					user.getName());

			/*
			 * header.jsp reads this String role.
			 */
			if (roleId == 1) {

				session.setAttribute(
						"role",
						"admin");

			} else {

				session.setAttribute(
						"role",
						"customer");
			}

			/*
			 * Create the existing 30-minute auth token.
			 */
			Calendar calendar =
					Calendar.getInstance();

			calendar.add(
					Calendar.MINUTE,
					30);

			String tokenContent =
					normalisedEmail
					+ ":"
					+ calendar.getTimeInMillis();

			String token =
					Base64.getEncoder()
						.encodeToString(
							tokenContent.getBytes(
								StandardCharsets.UTF_8));

			session.setAttribute(
					"authToken",
					token);

			/*
			 * Store the user ID in an HTTP-only cookie.
			 */
			Cookie userCookie =
					new Cookie(
							"userId",
							String.valueOf(
									user.getId()));

			userCookie.setMaxAge(
					60 * 60 * 24);

			userCookie.setPath(
					request.getContextPath()
							.isEmpty()
					? "/"
					: request.getContextPath());

			userCookie.setHttpOnly(
					true);

			response.addCookie(
					userCookie);

			/*
			 * Redirect based on role.
			 */
			if (roleId == 1) {

				response.sendRedirect(
						request.getContextPath()
						+ "/jsp/adminDashboard.jsp");

				return;

			} else {

				response.sendRedirect(
						request.getContextPath()
						+ "/jsp/home.jsp");

				return;
			}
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

	<title>Login | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/auth.css?v=7">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/authModal.css?v=2">

	<link rel="stylesheet"
		href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

</head>

<body>

	<main class="auth-page">

		<div class="auth-card login-layout">

			<section class="auth-form-section">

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
						Welcome Back!
					</h1>

					<p>
						Sign in to continue booking your cleaning services.
					</p>

				</div>

				<form
					method="post"
					action="<%=request.getContextPath()%>/jsp/login.jsp"
					class="auth-form">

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
								placeholder="Enter your password"
								autocomplete="current-password"
								maxlength="72"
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

					<div class="forgot-password-row">

						<a
							href="<%=request.getContextPath()%>/jsp/forgotPassword.jsp">

							Forgot Password?

						</a>

					</div>

					<button
						type="submit"
						class="auth-button">

						Login

					</button>

				</form>

				<p class="auth-switch">

					Don't have an account?

					<a
						href="<%=request.getContextPath()%>/jsp/register.jsp">

						Register

					</a>

				</p>

			</section>

			<section class="auth-image-section">

				<div class="image-content">

					<img
						src="<%=request.getContextPath()%>/gallery/Cleaning_Staff_illustration.png"
						alt="Cleaning staff illustration">

					<h2>
						Every Space Deserves to Shine
					</h2>

					<p>
						Whether it is your home, office, or workplace,
						our friendly and professional team is ready to
						deliver reliable, high-quality cleaning services.
					</p>

				</div>

			</section>

		</div>

	</main>

	<%
	if (loginError != null) {
	%>

	<div
		id="loginErrorModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="loginErrorTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon error">
				!
			</div>

			<h2 id="loginErrorTitle">
				Unable to Login
			</h2>

			<p>
				<%=loginError%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="loginErrorModal">

					Try Again

				</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<%
	if (registrationSuccess != null) {
	%>

	<div
		id="registrationSuccessModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="registrationSuccessTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon success">
				&#10003;
			</div>

			<h2 id="registrationSuccessTitle">
				Registration Successful
			</h2>

			<p>
				<%=registrationSuccess%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="registrationSuccessModal">

					Continue to Login

				</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<%
	if (passwordResetSuccess != null) {
	%>

	<div
		id="passwordResetSuccessModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="passwordResetSuccessTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon success">
				&#10003;
			</div>

			<h2 id="passwordResetSuccessTitle">
				Password Reset Successful
			</h2>

			<p>
				<%=passwordResetSuccess%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="passwordResetSuccessModal">

					Continue to Login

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