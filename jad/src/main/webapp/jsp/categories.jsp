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

<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>

<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="header.jsp"%>

<link
	rel="stylesheet"
	href="<%=request.getContextPath()%>/css/home.css?v=8">

<link
	rel="stylesheet"
	href="<%=request.getContextPath()%>/css/services.css?v=5">

<%
String categorySql =
		"SELECT id, name, description, image " +
		"FROM category " +
		"ORDER BY id";

List<Map<String, String>> categories =
		new ArrayList<>();

String pageError = null;

try (
	Connection connection =
			DBConnection.getConnection();

	PreparedStatement statement =
			connection.prepareStatement(
					categorySql);

	ResultSet resultSet =
			statement.executeQuery()
) {

	while (resultSet.next()) {

		Map<String, String> category =
				new HashMap<>();

		category.put(
				"id",
				resultSet.getString(
						"id"));

		category.put(
				"name",
				resultSet.getString(
						"name"));

		category.put(
				"description",
				resultSet.getString(
						"description"));

		category.put(
				"image",
				resultSet.getString(
						"image"));

		categories.add(
				category);
	}

} catch (SQLException e) {

	e.printStackTrace();

	pageError =
			"Unable to retrieve categories at the moment.";
}
%>

<main class="services-page">

	<nav
		class="service-breadcrumb"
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

			Service Categories

		</span>

	</nav>

	<section class="services">

		<div class="title-container">

			<h1>
				Service Categories
			</h1>

			<p>
				Choose a cleaning category to view its available services.
			</p>

		</div>

		<%
		if (pageError != null) {
		%>

		<div
			class="service-message error-message"
			role="alert">

			<%=pageError%>

		</div>

		<%
		} else if (categories.isEmpty()) {
		%>

		<div class="service-message">

			No service categories are currently available.

		</div>

		<%
		} else {
		%>

		<div class="services-container">

			<%
			for (Map<String, String> category
					: categories) {

				String imagePath =
						category.get(
								"image");

				String imageUrl;

				if (imagePath == null
						|| imagePath.trim().isEmpty()) {

					imageUrl =
							request.getContextPath()
							+ "/gallery/default-image.jpg";

				} else {

					imageUrl =
							request.getContextPath()
							+ "/"
							+ imagePath;
				}
			%>

			<article class="service-card">

				<img
					src="<%=imageUrl%>"
					alt="<%=category.get("name")%> category">

				<div class="service-card-content">

					<h2>
						<%=category.get("name")%>
					</h2>

					<p class="service-description">

						<%=category.get("description")%>

					</p>

					<a
						href="<%=request.getContextPath()%>/jsp/services.jsp?category_id=<%=category.get("id")%>"
						class="btn-book-now"
						aria-label="View services in <%=category.get("name")%>">

						View Services

					</a>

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

<jsp:include page="../html/footer.html"/>