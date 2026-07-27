<%--  
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Create New Category</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminCreateCategory.css?v=1">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	String errorMessage =
			(String) request.getAttribute(
					"errorMessage");

	String previousCategoryName =
			request.getAttribute(
					"previousCategoryName") == null
			? ""
			: request.getAttribute(
					"previousCategoryName")
					.toString();

	String previousDescription =
			request.getAttribute(
					"previousDescription") == null
			? ""
			: request.getAttribute(
					"previousDescription")
					.toString();
	%>

	<main class="create-category-content">

		<section class="page-heading">

			<h1>Create New Category</h1>

			<p>
				Add a category that customers can browse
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
				action="<%=request.getContextPath()%>/CreateCategoryServlet"
				enctype="multipart/form-data"
				class="category-form">

				<div class="form-group">

					<label for="categoryName">
						Category Name
					</label>

					<input
						type="text"
						id="categoryName"
						name="categoryName"
						value="<%=previousCategoryName%>"
						placeholder="Example: Home Cleaning"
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
						placeholder="Describe this cleaning category"
						required><%=previousDescription%></textarea>

				</div>

				<div class="form-group">

					<label for="categoryImage">
						Category Image
					</label>

					<div class="file-upload-area">

						<input
							type="file"
							id="categoryImage"
							name="categoryImage"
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
							alt="Selected category image preview">

						<button
							type="button"
							id="removeImageButton"
							class="remove-image-button">

							Remove Image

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

						Create Category

					</button>

				</div>

			</form>

		</section>

	</main>

	<script>
		const imageInput =
			document.getElementById(
				"categoryImage"
			);

		const imagePreview =
			document.getElementById(
				"imagePreview"
			);

		const previewContainer =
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

			previewContainer.classList.remove(
				"show"
			);
		}

		imageInput.addEventListener(
			"change",
			function () {

				const selectedFile =
					imageInput.files[0];

				if (!selectedFile) {
					clearImagePreview();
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

					clearImagePreview();
					return;
				}

				const maximumSize =
					5 * 1024 * 1024;

				if (selectedFile.size
						> maximumSize) {

					alert(
						"The image must be 5 MB or smaller."
					);

					clearImagePreview();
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
			clearImagePreview
		);
	</script>

</body>
</html>