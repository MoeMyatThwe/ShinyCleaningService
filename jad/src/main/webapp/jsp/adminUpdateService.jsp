<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win,Moe Myat Thwe
    Admin No.: P2340739,P2340362
--%>


<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.cleaningService.model.Category"%>
<%@ page import="com.cleaningService.model.Service"%>
<%@ page import="com.cleaningService.dao.ServiceDAO"%>
<%@ page import="com.cleaningService.dao.CategoryDAO"%>
<%@ page import="java.util.List"%>
<%@ include file="authCheck.jsp"%>


<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Update Service</title>
<style>
body {
	font-family: Arial, sans-serif;
	margin: 0;
	padding: 0;
	background-color: #fff8e1;
}

.container {
	width: 100%;
	padding: 120px 30px 30px;
	box-sizing: border-box;
}

h2 {
	text-align: center;
	color: #333;
	font-size: 24px;
	margin-bottom: 20px;
}

form {
	background-color: #fff;
	padding: 30px;
	border-radius: 8px;
	box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
	max-width: 600px;
	margin: 0 auto;
}

label {
	display: block;
	margin-bottom: 8px;
	color: #333;
	font-size: 16px;
}

input[type="text"],
input[type="number"],
textarea,
select {
    width: 100%;
    padding: 10px;
    margin-bottom: 20px;
    border: 1px solid #ddd;
    border-radius: 4px;
    font-size: 16px;
    box-sizing: border-box;
}

input[type="text"]:focus, input[type="number"]:focus, textarea:focus,
	select:focus {
	outline: none;
	border-color: #674636;
}

textarea {
	resize: vertical;
}

input[type="submit"] {
	width: 100%;
	padding: 15px;
	background-color: #674636;
	border: none;
	color: white;
	font-size: 18px;
	cursor: pointer;
	border-radius: 4px;
	transition: background-color 0.3s ease;
}

input[type="submit"]:hover {
	background-color: #835945;
}

.back-to-services-button {
	position: fixed;
	top: 115px;
	left: 25px;
	z-index: 500;

	display: inline-flex;
	align-items: center;
	gap: 8px;

	padding: 10px 16px;

	color: white;
	background-color: #674636;

	border: 1px solid #674636;
	border-radius: 6px;

	font-size: 0.95rem;
	font-weight: bold;
	text-decoration: none;

	box-shadow: 0 3px 8px rgba(0, 0, 0, 0.15);

	transition:
		background-color 0.2s ease,
		transform 0.2s ease,
		box-shadow 0.2s ease;
}

.back-to-services-button:hover {
	color: white;
	background-color: #835945;
	border-color: #835945;

	transform: translateY(-1px);
	box-shadow: 0 5px 10px rgba(0, 0, 0, 0.18);
}

.back-arrow {
	font-size: 1.1rem;
	line-height: 1;
}

@media (max-width: 900px) {
	.back-to-services-button {
		top: 105px;
		left: 18px;
	}
}

@media (max-width: 600px) {
	.back-to-services-button {
		position: static;
		width: fit-content;
		margin: 95px 15px 0;
	}

	.container {
		padding-top: 25px;
	}
}
.error-message {
	max-width: 600px;
	margin: 0 auto;
	padding: 16px;
	color: #9b3030;
	background-color: #fde2e2;
	border: 1px solid #efb8b8;
	border-radius: 6px;
	text-align: center;
}
</style>
</head>
<body>
	<%@ include file="adminNavbar.jsp"%>
		<a
		href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
		class="back-to-services-button">

		<span class="back-arrow">&larr;</span>
		Back to Services

	</a>
	<div class="container">

		<%
		String serviceIdStr = request.getParameter("serviceId");
		Service service = null;
		String pageError = null;

		if (serviceIdStr == null || serviceIdStr.trim().isEmpty()) {

			pageError = "No service was selected.";

		} else {

			try {
				int serviceId = Integer.parseInt(serviceIdStr);

				ServiceDAO serviceDAO = new ServiceDAO();
				service = serviceDAO.retrieveServiceById(serviceId);

				if (service == null) {
			pageError = "The selected service could not be found.";
				}

			} catch (NumberFormatException e) {
				pageError = "The service ID is invalid.";
			}
		}
		%>

		<h2>Update Service</h2>

		<%
		if (pageError != null) {
		%>

		<div class="error-message">
			<%=pageError%>
		</div>

		<%
		} else {
		%>

		<!-- The form to update service details -->
		<form method="post"
			action="<%=request.getContextPath()%>/UpdateServiceServlet">
			<!-- Hidden input to pass the serviceId -->
			<input type="hidden" name="serviceId" value="<%=service.getId()%>">

			<label for="serviceName">Service Name</label> <input type="text"
				id="serviceName" name="serviceName" value="<%=service.getName()%>"
				required> <label for="description">Description</label>
			<textarea id="description" name="description" rows="4" required><%=service.getDescription()%></textarea>

			<label for="price">Price</label> <input type="number" id="price"
				name="price" value="<%=service.getPrice()%>" step="0.01" required>

			<label for="category">Category:</label> <select id="category"
				name="category" required>
				<option value="">-- Select a Category --</option>

				<%
				CategoryDAO categoryDAO = new CategoryDAO();

				List<Category> categories = categoryDAO.getAllCategory();

				if (categories != null) {

					for (Category category : categories) {
				%>

				<option value="<%=category.getId()%>"
					<%=category.getId() == service.getCategory_id() ? "selected" : ""%>>

					<%=category.getCategoryName()%>

				</option>

				<%
				}
				}
				%>

			</select> <input type="submit" value="Update Service">
		</form>
		<%
		}
		%>
	</div>
</body>
</html>
