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
<%@ page import="com.cleaningService.dao.CategoryDAO"%>
<%@ page import="com.cleaningService.model.Category"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Create New Service</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminCreateService.css?v=3">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	CategoryDAO categoryDAO = new CategoryDAO();

	List<Category> categories =
			categoryDAO.getAllCategory();

	String errorMessage =
			(String) request.getAttribute("errorMessage");

	String previousName =
			request.getAttribute("previousName") == null
			? ""
			: request.getAttribute("previousName").toString();

	String previousDescription =
			request.getAttribute("previousDescription") == null
			? ""
			: request.getAttribute("previousDescription").toString();

	String previousPrice =
			request.getAttribute("previousPrice") == null
			? ""
			: request.getAttribute("previousPrice").toString();

	String previousCategory =
			request.getAttribute("previousCategory") == null
			? ""
			: request.getAttribute("previousCategory").toString();

	boolean hasCategories =
			categories != null
			&& !categories.isEmpty();
	%>

	<main class="create-service-content">

		<section class="page-heading">

			<h1>Create New Service</h1>

			<p>
				Add a cleaning service and assign it to an existing category
			</p>

		</section>

		<%
		if (errorMessage != null
				&& !errorMessage.trim().isEmpty()) {
		%>

		<div class="message error-message">
			<%=errorMessage%>
		</div>

		<%
		}
		%>

		<section class="form-card">

			<form
				method="post"
				action="<%=request.getContextPath()%>/CreateServiceServlet"
				enctype="multipart/form-data"
				class="service-form"
				id="createServiceForm">

				<!-- Service name -->
				<div class="form-group">

					<label for="serviceName">
						Service Name
					</label>

					<input
						type="text"
						id="serviceName"
						name="serviceName"
						value="<%=previousName%>"
						placeholder="Example: Kitchen Cleaning"
						maxlength="100"
						required>

				</div>

				<!-- Description -->
				<div class="form-group">

					<label for="description">
						Description
					</label>

					<textarea
						id="description"
						name="description"
						rows="5"
						placeholder="Describe what is included in this service"
						required><%=previousDescription%></textarea>

				</div>

				<!-- Price -->
				<div class="form-group">

					<label for="price">
						Price
					</label>

					<div class="price-input-container">

						<span class="price-symbol">
							$
						</span>

						<input
							type="number"
							id="price"
							name="price"
							value="<%=previousPrice%>"
							min="0"
							step="0.01"
							placeholder="0.00"
							required>

					</div>

				</div>

				<!-- Category -->
				<div class="form-group">

					<label for="category">
						Category
					</label>

					<select
						id="category"
						name="category"
						required>

						<option value="">
							-- Select a Category --
						</option>

						<%
						if (hasCategories) {

							for (Category category : categories) {

								String categoryId =
										String.valueOf(
												category.getId()
										);

								boolean selected =
										categoryId.equals(
												previousCategory
										);
						%>

						<option
							value="<%=category.getId()%>"
							<%=selected ? "selected" : ""%>>

							<%=category.getCategoryName()%>

						</option>

						<%
							}

						} else {
						%>

						<option value="" disabled>
							No categories available
						</option>

						<%
						}
						%>

					</select>

					<%
					if (!hasCategories) {
					%>

					<p class="field-warning">
						Create a category before adding a service.
					</p>

					<%
					}
					%>

				</div>

				<!-- Image upload -->
				<div class="form-group">

					<label for="serviceImage">
						Service Image
					</label>

					<div class="file-upload-area">

						<input
							type="file"
							id="serviceImage"
							name="serviceImage"
							accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
							required>

					</div>

					<p class="field-help">
						Upload a JPG, JPEG, PNG or WebP image.
						Maximum file size: 5 MB.
					</p>

					<div
						id="imagePreviewContainer"
						class="image-preview-container">

						<img
							id="imagePreview"
							class="image-preview"
							alt="Selected service image preview">

						<button
							type="button"
							id="removeImageButton"
							class="remove-image-button">

							Remove Image

						</button>

					</div>

				</div>

				<!-- Form actions -->
				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
						class="btn-cancel">

						Cancel

					</a>

					<button
						type="submit"
						class="btn-submit"
						<%=hasCategories ? "" : "disabled"%>>

						Add Service

					</button>

				</div>

			</form>

		</section>

	</main>

	<script>
		const imageInput =
			document.getElementById("serviceImage");

		const imagePreview =
			document.getElementById("imagePreview");

		const imagePreviewContainer =
			document.getElementById(
				"imagePreviewContainer"
			);

		const removeImageButton =
			document.getElementById(
				"removeImageButton"
			);

		let currentPreviewUrl = null;

		function clearImagePreview() {

			if (currentPreviewUrl !== null) {
				URL.revokeObjectURL(
					currentPreviewUrl
				);

				currentPreviewUrl = null;
			}

			imageInput.value = "";

			imagePreview.removeAttribute(
				"src"
			);

			imagePreviewContainer.classList.remove(
				"show"
			);
		}

		imageInput.addEventListener(
			"change",
			function () {

				const selectedFile =
					imageInput.files[0];

				if (currentPreviewUrl !== null) {
					URL.revokeObjectURL(
						currentPreviewUrl
					);

					currentPreviewUrl = null;
				}

				if (!selectedFile) {
					clearImagePreview();
					return;
				}

				const allowedTypes = [
					"image/jpeg",
					"image/png",
					"image/webp"
				];

				if (
					!allowedTypes.includes(
						selectedFile.type
					)
				) {
					alert(
						"Please select a JPG, JPEG, PNG or WebP image."
					);

					clearImagePreview();
					return;
				}

				const maximumFileSize =
					5 * 1024 * 1024;

				if (
					selectedFile.size
					> maximumFileSize
				) {
					alert(
						"The image must be 5 MB or smaller."
					);

					clearImagePreview();
					return;
				}

				currentPreviewUrl =
					URL.createObjectURL(
						selectedFile
					);

				imagePreview.src =
					currentPreviewUrl;

				imagePreviewContainer.classList.add(
					"show"
				);
			}
		);

		removeImageButton.addEventListener(
			"click",
			clearImagePreview
		);

		window.addEventListener(
			"beforeunload",
			function () {

				if (currentPreviewUrl !== null) {
					URL.revokeObjectURL(
						currentPreviewUrl
					);
				}
			}
		);
	</script>

</body>
</html>