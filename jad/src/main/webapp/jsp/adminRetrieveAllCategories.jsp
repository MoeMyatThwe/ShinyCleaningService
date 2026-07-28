<%--
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="java.util.List"%>
<%@ page import="com.cleaningService.model.Category"%>
<%@ page import="com.cleaningService.dao.CategoryDAO"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>All Categories | Shiny Admin</title>

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminRetrieveAllCategories.css?v=5">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminModal.css?v=1">

</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	CategoryDAO categoryDAO =
			new CategoryDAO();

	List<Category> categories =
			categoryDAO.getAllCategory();
	%>

	<main class="main-content">

		<section class="categories-section">

			<div class="section-header">

				<div class="section-title">

					<h1>
						All Categories
					</h1>

					<p>
						View each category, its available services,
						and the number of customer bookings received.
					</p>

				</div>

				<a
					class="create-btn"
					href="<%=request.getContextPath()%>/jsp/adminCreateCategory.jsp">

					Create New Category

				</a>

			</div>

			<div class="table-container">

				<table>

					<colgroup>
						<col class="category-column">
						<col class="service-column">
						<col class="booking-column">
						<col class="action-column">
					</colgroup>

					<thead>

						<tr>

							<th scope="col">
								Category Name
							</th>

							<th scope="col">
								Services
							</th>

							<th scope="col">
								Bookings
							</th>

							<th scope="col">
								Actions
							</th>

						</tr>

					</thead>

					<tbody>

						<%
						if (categories != null
								&& !categories.isEmpty()) {

							for (Category category : categories) {

								String deleteFormId =
										"deleteCategoryForm"
										+ category.getId();
						%>

						<tr>

							<td class="category-name-cell">

								<strong>
									<%=category.getCategoryName()%>
								</strong>

								<%
								if (category.getDescription() != null
										&& !category.getDescription()
												.trim()
												.isEmpty()) {
								%>

								<span class="category-description">

									<%=category.getDescription()%>

								</span>

								<%
								}
								%>

							</td>

							<td class="summary-cell">

								<span
									class="summary-badge service-count-badge">

									<%=category.getServiceCount()%>

									<%=category.getServiceCount() == 1
											? "Service"
											: "Services"%>

								</span>

							</td>

							<td class="summary-cell">

								<span
									class="summary-badge booking-count-badge">

									<%=category.getBookingCount()%>

									<%=category.getBookingCount() == 1
											? "Booking"
											: "Bookings"%>

								</span>

							</td>

							<td class="action-cell">

								<div class="action-buttons">

									<a
										class="btn-update"
										href="<%=request.getContextPath()%>/jsp/adminUpdateCategory.jsp?categoryId=<%=category.getId()%>">

										Update

									</a>

									<form
										id="<%=deleteFormId%>"
										class="delete-category-form"
										method="post"
										action="<%=request.getContextPath()%>/jsp/adminDeleteCategory.jsp">

										<input
											type="hidden"
											name="categoryId"
											value="<%=category.getId()%>">

										<button
											type="button"
											class="btn-delete"
											onclick="openAdminModal(
												'<%=deleteFormId%>',
												'Delete Category',
												'Are you sure you want to delete this category?'
											)">

											Delete

										</button>

									</form>

								</div>

							</td>

						</tr>

						<%
							}

						} else {
						%>

						<tr>

							<td
								colspan="4"
								class="empty-message">

								No categories found.

							</td>

						</tr>

						<%
						}
						%>

					</tbody>

				</table>

			</div>

		</section>

	</main>

	<%@ include file="adminModal.jsp"%>

	<script
		src="<%=request.getContextPath()%>/javaScript/adminModal.js?v=1">
	</script>

</body>

</html>