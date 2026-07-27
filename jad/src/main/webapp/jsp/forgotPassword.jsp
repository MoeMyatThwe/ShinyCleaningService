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

<%
String errorMessage =
		(String) request.getAttribute(
				"forgotPasswordError");

String successMessage =
		(String) session.getAttribute(
				"forgotPasswordSuccess");

if (successMessage != null) {

	session.removeAttribute(
			"forgotPasswordSuccess");
}

String previousEmail =
		request.getParameter("email") == null
				? ""
				: request.getParameter("email");
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Forgot Password | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/auth.css?v=3">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/authModal.css?v=2">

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

					<span>Shiny</span>

				</a>

				<div class="auth-heading">

					<h1>Forgot Password?</h1>

					<p>
						Enter your registered email address and
						we will send you a secure password reset link.
					</p>

				</div>

				<form
					method="post"
					action="<%=request.getContextPath()%>/ForgotPasswordServlet"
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
							placeholder="Enter your registered email"
							autocomplete="email"
							required>

					</div>

					<button
						type="submit"
						class="auth-button">

						Send Reset Link

					</button>

				</form>

				<p class="auth-switch">

					Remembered your password?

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
						Secure Account Recovery
					</h2>

					<p>
						For your security, the reset link can only
						be used once and expires after 30 minutes.
					</p>

				</div>

			</section>

		</div>

	</main>

	<%
	if (errorMessage != null) {
	%>

	<div
		id="forgotPasswordErrorModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="forgotPasswordErrorTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon error">
				!
			</div>

			<h2 id="forgotPasswordErrorTitle">
				Unable to Send Link
			</h2>

			<p>
				<%=errorMessage%>
			</p>

			<div class="auth-modal-actions">

				<button
					type="button"
					class="auth-modal-button"
					data-close-auth-modal="forgotPasswordErrorModal">

					Try Again

				</button>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<%
	if (successMessage != null) {
	%>

	<div
		id="forgotPasswordSuccessModal"
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="forgotPasswordSuccessTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon success">
				&#10003;
			</div>

			<h2 id="forgotPasswordSuccessTitle">
				Check Your Email
			</h2>

			<p>
				<%=successMessage%>
			</p>

			<div class="auth-modal-actions">

				<a
					href="<%=request.getContextPath()%>/jsp/login.jsp"
					class="auth-modal-button">

					Return to Login

				</a>

			</div>

		</div>

	</div>

	<%
	}
	%>

	<script
		src="<%=request.getContextPath()%>/javaScript/authModal.js?v=1">
	</script>

</body>
</html>