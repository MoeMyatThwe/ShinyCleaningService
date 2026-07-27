<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.cleaningService.model.User"%>
<%@ page import="com.cleaningService.dao.UserDAO"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Update User</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminUpdateMember.css?v=1">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	String userIdText =
			request.getParameter("userId");

	User user = null;
	String pageError = null;

	if (userIdText == null
			|| userIdText.trim().isEmpty()) {

		pageError = "No user was selected.";

	} else {

		try {
			int userId =
					Integer.parseInt(userIdText);

			UserDAO userDAO =
					new UserDAO();

			user =
					userDAO.retrieveUserById(userId);

			if (user == null) {
				pageError =
						"The selected user could not be found.";
			}

		} catch (NumberFormatException e) {

			pageError =
					"The user ID is invalid.";
		}
	}

	String errorMessage =
			(String) request.getAttribute(
					"errorMessage");

	if (errorMessage != null) {
		pageError = errorMessage;
	}
	%>

	<a
		href="<%=request.getContextPath()%>/jsp/adminRetrieveMember.jsp"
		class="back-button">

		<span aria-hidden="true">&larr;</span>
		Back to Users

	</a>

	<main class="update-user-content">

		<section class="page-heading">

			<h1>Update User</h1>

			<p>
				Edit the selected user's account information
			</p>

		</section>

		<%
		if (pageError != null) {
		%>

		<div class="message error-message">
			<%=pageError%>
		</div>

		<%
		}
		%>

		<%
		if (user != null) {
		%>

		<section class="form-card">

			<form
				method="post"
				action="<%=request.getContextPath()%>/UpdateMemberServlet"
				class="update-user-form">

				<input
					type="hidden"
					name="userId"
					value="<%=user.getId()%>">

				<div class="form-group">

					<label for="name">
						Name
					</label>

					<input
						type="text"
						id="name"
						name="name"
						value="<%=user.getName()%>"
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
						value="<%=user.getEmail()%>"
						maxlength="255"
						required>

				</div>

				<div class="form-group">

					<label for="phoneNumber">
						Phone Number
					</label>

					<input
						type="text"
						id="phoneNumber"
						name="phoneNumber"
						value="<%=user.getPhoneNum() == null
								? ""
								: user.getPhoneNum()%>"
						maxlength="15">

				</div>

				<div class="form-group">

					<label for="address">
						Address
					</label>

					<textarea
						id="address"
						name="address"
						rows="4"><%=user.getAddress() == null
								? ""
								: user.getAddress()%></textarea>

				</div>

				<div class="form-group">

					<label for="postalCode">
						Postal Code
					</label>

					<input
						type="number"
						id="postalCode"
						name="postalCode"
						value="<%=user.getPostalCode()%>"
						min="0"
						required>

				</div>

				<div class="form-group">

					<label for="roleId">
						Role
					</label>

					<select
						id="roleId"
						name="roleId"
						required>

						<option
							value="1"
							<%=user.getRoleId() == 1
									? "selected"
									: ""%>>

							Admin

						</option>

						<option
							value="2"
							<%=user.getRoleId() == 2
									? "selected"
									: ""%>>

							Customer

						</option>

					</select>

				</div>

				<p class="password-note">
					The password is not changed on this page.
				</p>

				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveMember.jsp"
						class="btn-cancel">

						Cancel

					</a>

					<button
						type="submit"
						class="btn-submit">

						Update User

					</button>

				</div>

			</form>

		</section>

		<%
		}
		%>

	</main>

</body>
</html>