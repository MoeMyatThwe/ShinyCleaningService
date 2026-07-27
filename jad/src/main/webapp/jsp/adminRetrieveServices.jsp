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
<%@ page import="com.cleaningService.model.Service"%>
<%@ page import="com.cleaningService.dao.ServiceDAO"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>All Services</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminRetrieveServices.css?v=12">

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminModal.css?v=2">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	ServiceDAO serviceDAO =
			new ServiceDAO();

	List<Service> services =
			serviceDAO.retrieveService();
	%>

	<main class="main-content">

		<section class="services-section">

			<div class="section-header">

				<div class="section-title">

					<h2>All Services</h2>

					<p>
						View and manage all available cleaning services.
					</p>

				</div>

				<a
					class="create-btn"
					href="<%=request.getContextPath()%>/jsp/adminCreateService.jsp">

					Create New Service

				</a>

			</div>

			<div class="card-container">

				<%
				if (services != null
						&& !services.isEmpty()) {

					for (Service service : services) {

						String deleteFormId =
								"deleteServiceForm"
								+ service.getId();

						String imagePath =
								service.getImage();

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

				<article class="card">

					<img
						src="<%=imageUrl%>"
						alt="<%=service.getName()%>">

					<h3>
						<%=service.getName()%>
					</h3>

					<p>
						<strong>Price:</strong>
						$<%=String.format("%.2f", service.getPrice())%>
					</p>

					<p>
						<strong>Description:</strong>
						<%=service.getDescription()%>
					</p>

					<div class="card-actions">

						<form
							action="<%=request.getContextPath()%>/jsp/adminUpdateService.jsp"
							method="get">

							<input
								type="hidden"
								name="serviceId"
								value="<%=service.getId()%>">

							<input
								type="hidden"
								name="action"
								value="update">

							<button
								class="btn-update"
								type="submit"
								title="Update service">

								Edit

							</button>

						</form>

						<form
							action="<%=request.getContextPath()%>/jsp/adminUpdatePhoto.jsp"
							method="post">

							<input
								type="hidden"
								name="serviceId"
								value="<%=service.getId()%>">

							<input
								type="hidden"
								name="action"
								value="upload">

							<button
								class="btn-upload"
								type="submit"
								title="Upload a new image">

								Image

							</button>

						</form>

						<form
							id="<%=deleteFormId%>"
							action="<%=request.getContextPath()%>/jsp/adminDeleteService.jsp"
							method="post">

							<input
								type="hidden"
								name="action"
								value="delete">

							<input
								type="hidden"
								name="serviceId"
								value="<%=service.getId()%>">

							<button
								class="btn-delete"
								type="button"
								title="Delete service"
								onclick="openAdminModal(
									'<%=deleteFormId%>',
									'Delete Service',
									'Are you sure you want to delete this service? This action cannot be undone.'
								)">

								Delete

							</button>

						</form>

					</div>

				</article>

				<%
					}

				} else {
				%>

				<p class="empty-message">
					No services available.
				</p>

				<%
				}
				%>

			</div>

		</section>

	</main>

	<%@ include file="adminModal.jsp"%>

	<script
		src="<%=request.getContextPath()%>/javaScript/adminModal.js?v=2">
	</script>

</body>
</html>