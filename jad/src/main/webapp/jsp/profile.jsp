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
<%@ page import="java.sql.Timestamp"%>

<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="com.cleaningService.util.DBConnection"%>

<%!
private String escapeHtml(String value) {

	if (value == null) {
		return "";
	}

	return value
			.replace("&", "&amp;")
			.replace("<", "&lt;")
			.replace(">", "&gt;")
			.replace("\"", "&quot;")
			.replace("'", "&#39;");
}
%>

<%
Integer profileUserId =
		(Integer) session.getAttribute(
				"userId");

if (profileUserId == null) {

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/login.jsp");

	return;
}

String profileName = "";
String profileEmail = "";
String profilePhone = "";
String profileAddress = "";

String profilePostalCode = "";

String avatarUrl =
		"gallery/default_avatar.jpg";

String coverPhotoUrl =
		"gallery/default_cover.jpg";

String memberSince = "Not available";
String lastUpdated = "Not available";

String profileError = null;

String profileSql =
		"SELECT name, email, phone_number, address, " +
		"postal_code, avatar_url, cover_photo_url, " +
		"join_at, updated_at " +
		"FROM users " +
		"WHERE id = ?";

try (
	Connection connection =
			DBConnection.getConnection();

	PreparedStatement statement =
			connection.prepareStatement(
					profileSql)
) {

	statement.setInt(
			1,
			profileUserId);

	try (
		ResultSet resultSet =
				statement.executeQuery()
	) {

		if (resultSet.next()) {

			profileName =
					resultSet.getString(
							"name");

			profileEmail =
					resultSet.getString(
							"email");

			String databasePhone =
					resultSet.getString(
							"phone_number");

			if (databasePhone != null) {

				profilePhone =
						databasePhone;
			}

			String databaseAddress =
					resultSet.getString(
							"address");

			if (databaseAddress != null) {

				profileAddress =
						databaseAddress;
			}

			int postalCode =
					resultSet.getInt(
							"postal_code");

			if (!resultSet.wasNull()) {

				profilePostalCode =
						String.valueOf(
								postalCode);
			}

			String databaseAvatar =
					resultSet.getString(
							"avatar_url");

			if (databaseAvatar != null
					&& !databaseAvatar.trim().isEmpty()) {

				avatarUrl =
						databaseAvatar;
			}

			String databaseCover =
					resultSet.getString(
							"cover_photo_url");

			if (databaseCover != null
					&& !databaseCover.trim().isEmpty()) {

				coverPhotoUrl =
						databaseCover;
			}

			DateTimeFormatter formatter =
					DateTimeFormatter.ofPattern(
							"dd MMM yyyy");

			Timestamp joinTimestamp =
					resultSet.getTimestamp(
							"join_at");

			if (joinTimestamp != null) {

				memberSince =
						joinTimestamp
							.toLocalDateTime()
							.format(formatter);
			}

			Timestamp updatedTimestamp =
					resultSet.getTimestamp(
							"updated_at");

			if (updatedTimestamp != null) {

				lastUpdated =
						updatedTimestamp
							.toLocalDateTime()
							.format(formatter);
			}

		} else {

			profileError =
					"Your profile could not be found.";
		}
	}

} catch (SQLException e) {

	e.printStackTrace();

	profileError =
			"Unable to load your profile at the moment.";
}

String successMessage =
		request.getParameter(
				"message");

String errorMessage =
		request.getParameter(
				"error");

if ((errorMessage == null
		|| errorMessage.trim().isEmpty())
		&& profileError != null) {

	errorMessage =
			profileError;
}

String profileInitial = "U";

if (profileName != null
		&& !profileName.trim().isEmpty()) {

	profileInitial =
			profileName
				.trim()
				.substring(0, 1)
				.toUpperCase();
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>My Profile | Shiny</title>

	<link
		rel="stylesheet"
		href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/home.css?v=9">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/profile.css?v=6">

</head>

<body class="profile-page-body">

	<%@ include file="header.jsp"%>
	<%@ include file="check.jsp"%>

	<main class="profile-page">

		<nav
			class="profile-breadcrumb"
			aria-label="Breadcrumb">

			<a
				href="<%=request.getContextPath()%>/jsp/home.jsp">

				Home

			</a>

			<span aria-hidden="true">
				/
			</span>

			<span
				class="current-page"
				aria-current="page">

				My Profile

			</span>

		</nav>

		<%
		if (successMessage != null
				&& !successMessage.trim().isEmpty()) {
		%>

		<div
			class="profile-alert success-alert"
			role="status">

			<i
				class="fa-solid fa-circle-check"
				aria-hidden="true">
			</i>

			<span>
				<%=escapeHtml(successMessage)%>
			</span>

		</div>

		<%
		}
		%>

		<%
		if (errorMessage != null
				&& !errorMessage.trim().isEmpty()) {
		%>

		<div
			class="profile-alert error-alert"
			role="alert">

			<i
				class="fa-solid fa-circle-exclamation"
				aria-hidden="true">
			</i>

			<span>
				<%=escapeHtml(errorMessage)%>
			</span>

		</div>

		<%
		}
		%>

		<section class="profile-hero">

			<div
				class="profile-cover"
				style="background-image:
					url('<%=request.getContextPath()%>/<%=escapeHtml(coverPhotoUrl)%>');">

				<div class="profile-cover-overlay"></div>

			</div>

			<div class="profile-hero-content">

				<div class="profile-avatar-wrapper">

					<img
						src="<%=request.getContextPath()%>/<%=escapeHtml(avatarUrl)%>"
						alt="<%=escapeHtml(profileName)%> profile avatar"
						class="profile-avatar-image">

					<span
						class="profile-status-indicator"
						title="Active account"
						aria-label="Active account">
					</span>

				</div>

				<div class="profile-hero-text">

					<span class="profile-account-type">
						Customer Account
					</span>

					<h1>
						<%=escapeHtml(profileName)%>
					</h1>

					<p>
						<%=escapeHtml(profileEmail)%>
					</p>

				</div>

				<button
					type="button"
					id="openAvatarPanel"
					class="change-avatar-button"
					aria-controls="avatarPanel"
					aria-expanded="false">

					<i
						class="fa-solid fa-camera"
						aria-hidden="true">
					</i>

					Change Avatar

				</button>

			</div>

		</section>

		<div class="profile-layout">

			<aside class="profile-sidebar">

				<section class="profile-side-card">

					<h2>
						Account Overview
					</h2>

					<div class="account-detail">

						<span class="account-detail-icon">

							<i
								class="fa-solid fa-circle-check"
								aria-hidden="true">
							</i>

						</span>

						<div>

							<span class="account-detail-label">
								Account Status
							</span>

							<strong class="active-account-text">
								Active
							</strong>

						</div>

					</div>

					<div class="account-detail">

						<span class="account-detail-icon">

							<i
								class="fa-regular fa-calendar"
								aria-hidden="true">
							</i>

						</span>

						<div>

							<span class="account-detail-label">
								Member Since
							</span>

							<strong>
								<%=memberSince%>
							</strong>

						</div>

					</div>

					<div class="account-detail">

						<span class="account-detail-icon">

							<i
								class="fa-solid fa-rotate"
								aria-hidden="true">
							</i>

						</span>

						<div>

							<span class="account-detail-label">
								Last Updated
							</span>

							<strong>
								<%=lastUpdated%>
							</strong>

						</div>

					</div>

				</section>

				<section class="profile-side-card">

					<h2>
						Quick Access
					</h2>

					<nav
						class="profile-quick-links"
						aria-label="Profile quick links">

						<a
							href="<%=request.getContextPath()%>/jsp/cart.jsp">

							<i
								class="fa-solid fa-cart-shopping"
								aria-hidden="true">
							</i>

							<span>
								My Cart
							</span>

							<i
								class="fa-solid fa-chevron-right"
								aria-hidden="true">
							</i>

						</a>

						<a
							href="<%=request.getContextPath()%>/jsp/serviceHistory.jsp">

							<i
								class="fa-regular fa-calendar-check"
								aria-hidden="true">
							</i>

							<span>
								Service History
							</span>

							<i
								class="fa-solid fa-chevron-right"
								aria-hidden="true">
							</i>

						</a>

						<a
							href="<%=request.getContextPath()%>/jsp/yourFeedback.jsp">

							<i
								class="fa-regular fa-star"
								aria-hidden="true">
							</i>

							<span>
								My Feedback
							</span>

							<i
								class="fa-solid fa-chevron-right"
								aria-hidden="true">
							</i>

						</a>

						<a
							href="<%=request.getContextPath()%>/jsp/forgotPassword.jsp">

							<i
								class="fa-solid fa-shield-halved"
								aria-hidden="true">
							</i>

							<span>
								Reset Password
							</span>

							<i
								class="fa-solid fa-chevron-right"
								aria-hidden="true">
							</i>

						</a>

					</nav>

				</section>

			</aside>

			<section class="profile-main-card">

				<div class="profile-section-heading">

					<div>

						<span class="profile-section-eyebrow">
							Personal Information
						</span>

						<h2>
							Profile Details
						</h2>

						<p>
							Keep your contact and service address information
							up to date.
						</p>

					</div>

					<span class="required-note">
						<span aria-hidden="true">*</span>
						Required fields
					</span>

				</div>

				<form
					method="post"
					action="<%=request.getContextPath()%>/jsp/updateProfile.jsp"
					class="profile-form">

					<div class="profile-form-grid">

						<div class="profile-form-group">

							<label for="name">

								Full Name
								<span aria-hidden="true">*</span>

							</label>

							<div class="profile-input-wrapper">

								<i
									class="fa-regular fa-user"
									aria-hidden="true">
								</i>

								<input
									type="text"
									id="name"
									name="name"
									value="<%=escapeHtml(profileName)%>"
									placeholder="Enter your full name"
									maxlength="100"
									autocomplete="name"
									required>

							</div>

						</div>

						<div class="profile-form-group">

							<label for="email">

								Email Address
								<span aria-hidden="true">*</span>

							</label>

							<div class="profile-input-wrapper">

								<i
									class="fa-regular fa-envelope"
									aria-hidden="true">
								</i>

								<input
									type="email"
									id="email"
									name="email"
									value="<%=escapeHtml(profileEmail)%>"
									placeholder="Enter your email"
									maxlength="255"
									autocomplete="email"
									required>

							</div>

						</div>

						<div class="profile-form-group compact-field">

							<label for="phone">
								Phone Number
							</label>

							<div class="profile-input-wrapper">

								<i
									class="fa-solid fa-phone"
									aria-hidden="true">
								</i>

								<input
									type="tel"
									id="phone"
									name="phone"
									value="<%=escapeHtml(profilePhone)%>"
									placeholder="Enter phone number"
									maxlength="15"
									autocomplete="tel">

							</div>

						</div>

						<div class="profile-form-group compact-field">

							<label for="postalCode">
								Postal Code
							</label>

							<div class="profile-input-wrapper readonly-wrapper">

								<i
									class="fa-solid fa-location-dot"
									aria-hidden="true">
								</i>

								<input
									type="text"
									id="postalCode"
									value="<%=escapeHtml(profilePostalCode)%>"
									readonly
									aria-describedby="postalCodeHelp">

							</div>

							<small id="postalCodeHelp">
								Contact support to change your registered postal code.
							</small>

						</div>

						<div class="profile-form-group full-width">

							<label for="address">
								Default Service Address
							</label>

							<div class="profile-textarea-wrapper">

								<i
									class="fa-solid fa-house"
									aria-hidden="true">
								</i>

								<textarea
									id="address"
									name="address"
									rows="4"
									maxlength="500"
									placeholder="Enter the address used for cleaning services"
									autocomplete="street-address"><%=escapeHtml(profileAddress)%></textarea>

							</div>

							<small>
								This address can be used as your default booking address.
							</small>

						</div>

					</div>

					<div class="profile-form-actions">

						<a
							href="<%=request.getContextPath()%>/jsp/home.jsp"
							class="profile-secondary-button">

							Cancel

						</a>

						<button
							type="submit"
							class="update-profile-button">

							<i
								class="fa-solid fa-floppy-disk"
								aria-hidden="true">
							</i>

							Save Changes

						</button>

					</div>

				</form>

			</section>

		</div>

		<section
			id="avatarPanel"
			class="avatar-panel"
			hidden>

			<div class="avatar-panel-header">

				<div>

					<span class="profile-section-eyebrow">
						Profile Image
					</span>

					<h2>
						Choose an Avatar
					</h2>

					<p>
						Select an avatar to represent your Shiny account.
					</p>

				</div>

				<button
					type="button"
					id="closeAvatarPanel"
					class="close-avatar-button"
					aria-label="Close avatar selection">

					<i
						class="fa-solid fa-xmark"
						aria-hidden="true">
					</i>

				</button>

			</div>

			<form
				method="post"
				action="<%=request.getContextPath()%>/jsp/updateAvatar.jsp">

				<div class="avatar-options">

					<label class="avatar-option">

						<input
							type="radio"
							name="avatar"
							value="gallery/avatar1.jpg"
							required>

						<span class="avatar-image-frame">

							<img
								src="<%=request.getContextPath()%>/gallery/avatar1.jpg"
								alt="Avatar option 1">

							<span class="avatar-selected-icon">

								<i
									class="fa-solid fa-check"
									aria-hidden="true">
								</i>

							</span>

						</span>

					</label>

					<label class="avatar-option">

						<input
							type="radio"
							name="avatar"
							value="gallery/avatar2.jpg">

						<span class="avatar-image-frame">

							<img
								src="<%=request.getContextPath()%>/gallery/avatar2.jpg"
								alt="Avatar option 2">

							<span class="avatar-selected-icon">

								<i
									class="fa-solid fa-check"
									aria-hidden="true">
								</i>

							</span>

						</span>

					</label>

					<label class="avatar-option">

						<input
							type="radio"
							name="avatar"
							value="gallery/avatar3.jpg">

						<span class="avatar-image-frame">

							<img
								src="<%=request.getContextPath()%>/gallery/avatar3.jpg"
								alt="Avatar option 3">

							<span class="avatar-selected-icon">

								<i
									class="fa-solid fa-check"
									aria-hidden="true">
								</i>

							</span>

						</span>

					</label>

					<label class="avatar-option">

						<input
							type="radio"
							name="avatar"
							value="gallery/avatar4.jpg">

						<span class="avatar-image-frame">

							<img
								src="<%=request.getContextPath()%>/gallery/avatar4.jpg"
								alt="Avatar option 4">

							<span class="avatar-selected-icon">

								<i
									class="fa-solid fa-check"
									aria-hidden="true">
								</i>

							</span>

						</span>

					</label>

					<label class="avatar-option">

						<input
							type="radio"
							name="avatar"
							value="gallery/avatar5.jpg">

						<span class="avatar-image-frame">

							<img
								src="<%=request.getContextPath()%>/gallery/avatar5.jpg"
								alt="Avatar option 5">

							<span class="avatar-selected-icon">

								<i
									class="fa-solid fa-check"
									aria-hidden="true">
								</i>

							</span>

						</span>

					</label>

				</div>

				<div class="avatar-panel-actions">

					<button
						type="button"
						id="cancelAvatarSelection"
						class="profile-secondary-button">

						Cancel

					</button>

					<button
						type="submit"
						class="save-avatar-button">

						<i
							class="fa-solid fa-check"
							aria-hidden="true">
						</i>

						Save Avatar

					</button>

				</div>

			</form>

		</section>

	</main>

	<jsp:include page="../html/footer.html"/>

	<script>
		const openAvatarPanel =
			document.getElementById(
				"openAvatarPanel"
			);

		const avatarPanel =
			document.getElementById(
				"avatarPanel"
			);

		const closeAvatarPanel =
			document.getElementById(
				"closeAvatarPanel"
			);

		const cancelAvatarSelection =
			document.getElementById(
				"cancelAvatarSelection"
			);

		function showAvatarPanel() {

			if (!avatarPanel
					|| !openAvatarPanel) {

				return;
			}

			avatarPanel.hidden = false;

			openAvatarPanel.setAttribute(
				"aria-expanded",
				"true"
			);

			avatarPanel.scrollIntoView({
				behavior: "smooth",
				block: "start"
			});
		}

		function hideAvatarPanel() {

			if (!avatarPanel
					|| !openAvatarPanel) {

				return;
			}

			avatarPanel.hidden = true;

			openAvatarPanel.setAttribute(
				"aria-expanded",
				"false"
			);

			openAvatarPanel.focus();
		}

		if (openAvatarPanel) {

			openAvatarPanel.addEventListener(
				"click",
				showAvatarPanel
			);
		}

		if (closeAvatarPanel) {

			closeAvatarPanel.addEventListener(
				"click",
				hideAvatarPanel
			);
		}

		if (cancelAvatarSelection) {

			cancelAvatarSelection.addEventListener(
				"click",
				hideAvatarPanel
			);
		}
	</script>

</body>

</html>