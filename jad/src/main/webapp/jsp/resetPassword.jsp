<%--
JAD-CA1
Class-DIT/FT/2A/23
Student Name: Thiri Lae Win, Moe Myat Thwe
Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"
	session="true"%>

<%@ page import="com.cleaningService.dao.UserDAO"%>
<%@ page import="com.cleaningService.model.User"%>
<%@ page import="com.cleaningService.util.PasswordResetTokenUtil"%>

<%
String rawToken =
		(String) request.getAttribute(
				"resetToken");

if (rawToken == null
		|| rawToken.trim().isEmpty()) {

	rawToken =
			request.getParameter(
					"token");
}

String pageError =
		(String) request.getAttribute(
				"resetPasswordError");

boolean validToken = false;

/*
 * Validate the reset token before displaying
 * the new-password form.
 */
if (rawToken == null
		|| rawToken.trim().isEmpty()) {

	if (pageError == null) {

		pageError =
				"The password reset token is missing.";
	}

} else {

	try {
		String tokenHash =
				PasswordResetTokenUtil
					.hashToken(
							rawToken);

		UserDAO userDAO =
				new UserDAO();

		User user =
				userDAO
					.retrieveUserByValidResetToken(
							tokenHash);

		validToken =
				user != null;

		if (!validToken
				&& pageError == null) {

			pageError =
					"This password reset link is invalid or has expired.";
		}

	} catch (IllegalArgumentException e) {

		pageError =
				"The password reset token is invalid.";
	}
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Reset Password | Shiny</title>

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
						Create New Password
					</h1>

					<p>
						Choose a secure password containing at least
						8 characters.
					</p>

				</div>

				<%
				if (validToken) {
				%>

				<form
					method="post"
					action="<%=request.getContextPath()%>/ResetPasswordServlet"
					class="auth-form">

					<input
						type="hidden"
						name="token"
						value="<%=rawToken%>">

					<div class="form-group">

						<label for="newPassword">
							New Password
						</label>

						<div class="password-container">

							<input
								type="password"
								id="newPassword"
								name="newPassword"
								placeholder="Enter your new password"
								minlength="8"
								maxlength="72"
								autocomplete="new-password"
								required>

							<button
								type="button"
								class="password-toggle-button"
								data-password-target="newPassword"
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

						<label for="confirmPassword">
							Confirm New Password
						</label>

						<div class="password-container">

							<input
								type="password"
								id="confirmPassword"
								name="confirmPassword"
								placeholder="Confirm your new password"
								minlength="8"
								maxlength="72"
								autocomplete="new-password"
								required>

							<button
								type="button"
								class="password-toggle-button"
								data-password-target="confirmPassword"
								aria-label="Show confirmed password"
								aria-pressed="false">

								<i
									class="fa-regular fa-eye-slash"
									aria-hidden="true">
								</i>

							</button>

						</div>

					</div>

					<button
						type="submit"
						class="auth-button">

						Reset Password

					</button>

				</form>

				<%
				} else {
				%>

				<div class="auth-inline-message error-message">

					<p>
						<%=pageError%>
					</p>

				</div>

				<a
					href="<%=request.getContextPath()%>/jsp/forgotPassword.jsp"
					class="auth-button auth-button-link">

					Request Another Link

				</a>

				<%
				}
				%>

				<p class="auth-switch">

					<a
						href="<%=request.getContextPath()%>/jsp/login.jsp">

						Back to Login

					</a>

				</p>

			</section>

			<section class="auth-image-section">

				<div class="image-content">

					<img
						src="<%=request.getContextPath()%>/gallery/Cleaning_Staff_illustration.png"
						alt="Cleaning staff illustration">

					<h2>
						Keep Your Account Secure
					</h2>

					<p>
						Use a password that is different from passwords
						used on your other accounts.
					</p>

				</div>

			</section>

		</div>

	</main>

	<%
	if (pageError != null
			&& validToken) {
	%>

	<div
		id="resetPasswordErrorModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="resetPasswordErrorTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon error">
				!
			</div>

			<h2 id="resetPasswordErrorTitle">
				Unable to Reset Password
			</h2>

			<p>
				<%=pageError%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="resetPasswordErrorModal">

					Try Again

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