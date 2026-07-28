<%--
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.cleaningService.model.Category"%>
<%@ page import="com.cleaningService.model.Service"%>
<%@ page import="com.cleaningService.dao.ServiceDAO"%>
<%@ page import="com.cleaningService.dao.CategoryDAO"%>
<%@ page import="java.util.List"%>

<%@ include file="authCheck.jsp"%>

<%
String serviceIdStr =
		request.getParameter("serviceId");

Service service = null;
String pageError = null;

if (serviceIdStr == null
		|| serviceIdStr.trim().isEmpty()) {

	pageError =
			"No service was selected.";

} else {

	try {

		int serviceId =
				Integer.parseInt(serviceIdStr);

		ServiceDAO serviceDAO =
				new ServiceDAO();

		service =
				serviceDAO.retrieveServiceById(
						serviceId);

		if (service == null) {

			pageError =
					"The selected service could not be found.";
		}

	} catch (NumberFormatException e) {

		pageError =
				"The service ID is invalid.";
	}
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Update Service</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminUpdateService.css?v=2">

</head>

<body class="admin-update-service-page">

	<%@ include file="adminNavbar.jsp"%>

	<a
		href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
		class="back-to-services-button">

		<span
			class="back-arrow"
			aria-hidden="true">

			&larr;

		</span>

		Back to Services

	</a>

	<main class="update-service-content">

		<section class="page-heading">

			<h1>
				Update Service
			</h1>

			<p>
				Update the service name, description, price and category.
			</p>

		</section>

		<%
		if (pageError != null) {
		%>

		<div
			class="service-message error-message"
			role="alert">

			<%=pageError%>

		</div>

		<%
		} else {
		%>

		<section class="form-card">

			<form
				method="post"
				action="<%=request.getContextPath()%>/UpdateServiceServlet"
				class="service-form">

				<input
					type="hidden"
					name="serviceId"
					value="<%=service.getId()%>">

				<div class="form-group">

					<label for="serviceName">
						Service Name
					</label>

					<input
						type="text"
						id="serviceName"
						name="serviceName"
						value="<%=service.getName()%>"
						required>

				</div>

				<div class="form-group">

					<label for="description">
						Description
					</label>

					<textarea
						id="description"
						name="description"
						rows="5"
						required><%=service.getDescription()%></textarea>

				</div>

				<div class="form-grid">

					<div class="form-group">

						<label for="price">
							Price
						</label>

						<input
							type="number"
							id="price"
							name="price"
							value="<%=service.getPrice()%>"
							min="0"
							step="0.01"
							required>

					</div>

					<div class="form-group">

						<label for="category">
							Category
						</label>

						<select
							id="category"
							name="category"
							required>

							<option value="">
								Select a category
							</option>

							<%
							CategoryDAO categoryDAO =
									new CategoryDAO();

							List<Category> categories =
									categoryDAO.getAllCategory();

							if (categories != null) {

								for (Category category : categories) {
							%>

							<option
								value="<%=category.getId()%>"
								<%=category.getId()
										== service.getCategory_id()
										? "selected"
										: ""%>>

								<%=category.getCategoryName()%>

							</option>

							<%
								}
							}
							%>

						</select>

					</div>

				</div>

				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
						class="cancel-button">

						Cancel

					</a>

					<button
						type="submit"
						class="submit-button">

						Update Service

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