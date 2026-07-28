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

<%
if ("POST".equalsIgnoreCase(
		request.getMethod())) {

	if (session != null) {
		session.invalidate();
	}

	Cookie[] cookies =
			request.getCookies();

	if (cookies != null) {

		for (Cookie cookie : cookies) {

			if ("userId".equals(
					cookie.getName())) {

				cookie.setValue("");
				cookie.setMaxAge(0);

				cookie.setPath(
						request.getContextPath()
								.isEmpty()
						? "/"
						: request.getContextPath());

				response.addCookie(cookie);
			}
		}
	}

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/home.jsp");

	return;
}

String previousPage =
		request.getHeader("Referer");

if (previousPage == null
		|| previousPage.trim().isEmpty()
		|| previousPage.contains(
				"/logout.jsp")) {

	previousPage =
			request.getContextPath()
			+ "/jsp/home.jsp";
}
%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Logout | Shiny</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/authModal.css?v=2">

	<style>
		html,
		body {
			width: 100%;
			min-height: 100%;
			margin: 0;
		}

		body {
			font-family: Georgia, "Times New Roman", serif;
			background-color: #fff8e1;
		}
	</style>
</head>

<body>

	<div
		class="auth-modal-overlay"
		role="dialog"
		aria-modal="true"
		aria-labelledby="logoutModalTitle">

		<div class="auth-modal">

			<div class="auth-modal-icon warning">
				?
			</div>

			<h2 id="logoutModalTitle">
				Log Out of Shiny?
			</h2>

			<p>
				You will need to enter your login details again
				to access your account.
			</p>

			<div class="auth-modal-actions">

				<a
					href="<%=previousPage%>"
					class="auth-modal-button secondary">

					Cancel

				</a>

				<form method="post">

					<button
						type="submit"
						class="auth-modal-button">

						Logout

					</button>

				</form>

			</div>

		</div>

	</div>

</body>
</html>