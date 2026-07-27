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
<%@ page import="com.cleaningService.dao.CategoryDAO"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Update Category</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminUpdateCategory.css?v=1">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	String categoryIdText =
			request.getParameter("categoryId");

	String errorMessage =
			(String) request.getAttribute("errorMessage");

	Category category = null;

	if (categoryIdText != null
			&& !categoryIdText.trim().isEmpty()) {

		try {
			int categoryId =
					Integer.parseInt(categoryIdText);

			CategoryDAO categoryDAO =
					new CategoryDAO();

			category =
					categoryDAO.retrieveCategoryById(
							categoryId
					);

		} catch (NumberFormatException e) {
			errorMessage =
					"The category ID is invalid.";
		}
	}

	if (categoryIdText == null
			|| categoryIdText.trim().isEmpty()) {

		errorMessage =
				"No category was selected.";
	}

	String previousName =
			request.getAttribute("previousCategoryName") == null
			? category == null
					? ""
					: category.getCategoryName()
			: request.getAttribute(
					"previousCategoryName"
			).toString();

	String previousDescription =
			request.getAttribute("previousDescription") == null
			? category == null
					? ""
					: category.getDescription()
			: request.getAttribute(
					"previousDescription"
			).toString();
	%>

	<main class="update-category-content">

		<section class="page-heading">

			<h1>Update Category</h1>

			<p>
				Edit the category name, description, and image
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

		<%
		if (category != null) {
		%>

		<section class="form-card">

			<form
				method="post"
				action="<%=request.getContextPath()%>/UpdateCategoryServlet"
				enctype="multipart/form-data"
				class="category-form">

				<input
					type="hidden"
					name="categoryId"
					value="<%=category.getId()%>">

				<div class="form-group">

					<label for="categoryName">
						Category Name
					</label>

					<input
						type="text"
						id="categoryName"
						name="categoryName"
						value="<%=previousName%>"
						maxlength="100"
						required>

				</div>

				<div class="form-group">

					<label for="categoryDescription">
						Category Description
					</label>

					<textarea
						id="categoryDescription"
						name="categoryDescription"
						rows="5"
						required><%=previousDescription%></textarea>

				</div>

				<div class="form-group">

					<label>
						Current Image
					</label>

					<%
					String currentImage =
							category.getImage();

					String currentImageUrl =
							currentImage == null
									|| currentImage.trim().isEmpty()
							? request.getContextPath()
									+ "/gallery/default-image.jpg"
							: request.getContextPath()
									+ "/"
									+ currentImage;
					%>

					<img
						src="<%=currentImageUrl%>"
						alt="<%=category.getCategoryName()%>"
						class="current-image">

				</div>

				<div class="form-group">

					<label for="categoryImage">
						Replace Image
					</label>

					<div class="file-upload-area">

						<input
							type="file"
							id="categoryImage"
							name="categoryImage"
							accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp">

					</div>

					<p class="field-help">
						Leave this empty to keep the current image.
					</p>

					<div
						id="imagePreviewContainer"
						class="image-preview-container">

						<img
							id="imagePreview"
							class="image-preview"
							alt="New category image preview">

						<button
							type="button"
							id="removeImageButton"
							class="remove-image-button">

							Remove Selected Image

						</button>

					</div>

				</div>

				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveAllCategories.jsp"
						class="btn-cancel">

						Cancel

					</a>

					<button
						type="submit"
						class="btn-submit">

						Update Category

					</button>

				</div>

			</form>

		</section>

		<%
		}
		%>

	</main>

	<script>
		const imageInput =
			document.getElementById("categoryImage");

		const imagePreview =
			document.getElementById("imagePreview");

		const previewContainer =
			document.getElementById(
				"imagePreviewContainer"
			);

		const removeImageButton =
			document.getElementById(
				"removeImageButton"
			);

		let currentPreviewUrl = null;

		function clearPreview() {
			if (currentPreviewUrl !== null) {
				URL.revokeObjectURL(currentPreviewUrl);
				currentPreviewUrl = null;
			}

			imageInput.value = "";
			imagePreview.removeAttribute("src");
			previewContainer.classList.remove("show");
		}

		if (imageInput) {
			imageInput.addEventListener(
				"change",
				function () {

					const selectedFile =
						imageInput.files[0];

					if (!selectedFile) {
						clearPreview();
						return;
					}

					const allowedTypes = [
						"image/jpeg",
						"image/png",
						"image/webp"
					];

					if (!allowedTypes.includes(
							selectedFile.type)) {

						alert(
							"Please select a JPG, JPEG, PNG or WebP image."
						);

						clearPreview();
						return;
					}

					if (selectedFile.size
							> 5 * 1024 * 1024) {

						alert(
							"The image must be 5 MB or smaller."
						);

						clearPreview();
						return;
					}

					if (currentPreviewUrl !== null) {
						URL.revokeObjectURL(
							currentPreviewUrl
						);
					}

					currentPreviewUrl =
						URL.createObjectURL(
							selectedFile
						);

					imagePreview.src =
						currentPreviewUrl;

					previewContainer.classList.add(
						"show"
					);
				}
			);

			removeImageButton.addEventListener(
				"click",
				clearPreview
			);
		}
	</script>

</body>
</html>