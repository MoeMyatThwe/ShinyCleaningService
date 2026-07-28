<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>

<%@ include file="header.jsp"%>

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/services.css?v=5">

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/home.css?v=3">

<%
String categoryIdText = request.getParameter("category_id");

List<Map<String, String>> services = new ArrayList<>();

String categoryName = "";
String pageError = null;

if (categoryIdText == null || categoryIdText.trim().isEmpty()) {

	pageError = "No category was selected.";

} else {

	try {
		int categoryId = Integer.parseInt(categoryIdText);

		String categorySql = "SELECT name " + "FROM category " + "WHERE id = ?";

		String serviceSql = "SELECT id, name, description, price, image " + "FROM service " + "WHERE category_id = ? "
		+ "ORDER BY id";

		try (Connection conn = com.cleaningService.util.DBConnection.getConnection()) {

	try (PreparedStatement categoryStmt = conn.prepareStatement(categorySql)) {

		categoryStmt.setInt(1, categoryId);

		try (ResultSet categoryRs = categoryStmt.executeQuery()) {

			if (categoryRs.next()) {

				categoryName = categoryRs.getString("name");

			} else {

				pageError = "The selected category could not be found.";
			}
		}
	}

	if (pageError == null) {

		try (PreparedStatement serviceStmt = conn.prepareStatement(serviceSql)) {

			serviceStmt.setInt(1, categoryId);

			try (ResultSet serviceRs = serviceStmt.executeQuery()) {

				while (serviceRs.next()) {

					Map<String, String> service = new HashMap<>();

					service.put("id", serviceRs.getString("id"));

					service.put("name", serviceRs.getString("name"));

					service.put("description", serviceRs.getString("description"));

					service.put("price", String.format("%.2f", serviceRs.getDouble("price")));

					service.put("image", serviceRs.getString("image"));

					services.add(service);
				}
			}
		}
	}
		}

	} catch (NumberFormatException e) {

		pageError = "The category ID is invalid.";

	} catch (SQLException e) {

		e.printStackTrace();

		pageError = "Unable to retrieve services at the moment.";
	}
}
%>

<main class="services-page">

<nav class="service-breadcrumb" aria-label="Breadcrumb">

    <a href="<%=request.getContextPath()%>/jsp/home.jsp">
        Home
    </a>

    <span>/</span>

    <a href="<%=request.getContextPath()%>/jsp/categories.jsp">
        Categories
    </a>

    <span>/</span>

    <span class="current-page">
        <%=categoryName%>
    </span>

</nav>
	<section class="service-details">

		<div class="title-container">

			<h1>
				<%
				if (categoryName != null && !categoryName.trim().isEmpty()) {
				%>

				<%=categoryName%>
				Services

				<%
				} else {
				%>

				Services

				<%
				}
				%>
			</h1>

			<p>Choose the cleaning service that best suits your needs.</p>

		</div>

		<%
		if (pageError != null) {
		%>

		<div class="service-message error-message">
			<%=pageError%>
		</div>

		<%
		} else if (services.isEmpty()) {
		%>

		<div class="service-message">No services are currently available
			under this category.</div>

		<%
		} else {
		%>

		<div class="services-container">

			<%
			for (Map<String, String> service : services) {

				String imagePath = service.get("image");

				String imageUrl;

				if (imagePath == null || imagePath.trim().isEmpty()) {

					imageUrl = request.getContextPath() + "/gallery/default-image.jpg";

				} else {

					imageUrl = request.getContextPath() + "/" + imagePath;
				}
			%>

			<article class="service-card">

				<img src="<%=imageUrl%>" alt="<%=service.get("name")%>">

				<div class="service-card-content">

					<h2>
						<%=service.get("name")%>
					</h2>

					<p class="service-description">
						<%=service.get("description")%>
					</p>

					<p class="service-price">
						Price: <strong> $<%=service.get("price")%>
						</strong>
					</p>

					<a
						href="<%=request.getContextPath()%>/jsp/bookingDetails.jsp?category_id=<%=categoryIdText%>&service_id=<%=service.get("id")%>"
						class="btn-book-now"> Book Now </a>

				</div>

			</article>

			<%
			}
			%>

		</div>

		<%
		}
		%>

	</section>

</main>

<jsp:include page="../html/footer.html" />