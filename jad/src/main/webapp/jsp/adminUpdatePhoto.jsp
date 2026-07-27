<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="com.cleaningService.dao.ServiceDAO"%>
<%@ page import="com.cleaningService.model.Service"%>

<%@ include file="authCheck.jsp"%>

<!DOCTYPE html>
<html lang="en">

<head>
	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Update Service Image</title>

	<link rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminUpdatePhoto.css?v=1">
</head>

<body>

	<%@ include file="adminNavbar.jsp"%>

	<%
	String serviceIdText =
			request.getParameter("serviceId");

	Service service = null;
	String pageError = null;

	if (serviceIdText == null
			|| serviceIdText.trim().isEmpty()) {

		pageError =
				"No service was selected.";

	} else {

		try {
			int serviceId =
					Integer.parseInt(serviceIdText);

			ServiceDAO serviceDAO =
					new ServiceDAO();

			service =
					serviceDAO.retrieveServiceById(
							serviceId
					);

			if (service == null) {
				pageError =
						"The selected service could not be found.";
			}

		} catch (NumberFormatException e) {

			pageError =
					"The service ID is invalid.";
		}
	}

	String errorMessage =
			(String) request.getAttribute(
					"errorMessage");

	if (errorMessage != null
			&& !errorMessage.trim().isEmpty()) {

		pageError = errorMessage;
	}
	%>

	<a
		href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
		class="back-to-services-button">

		<span aria-hidden="true">&larr;</span>

		Back to Services

	</a>

	<main class="update-photo-content">

		<section class="page-heading">

			<h1>Update Service Image</h1>

			<p>
				View the existing image and upload a replacement
			</p>

		</section>

		<%
		if (pageError != null) {
		%>

		<div class="message error-message">
			<%=pageError%>
		</div>

		<%
		}
		%>

		<%
		if (service != null) {

			String currentImagePath =
					service.getImage();

			String currentImageUrl;

			if (currentImagePath == null
					|| currentImagePath.trim().isEmpty()) {

				currentImageUrl =
						request.getContextPath()
						+ "/gallery/default-image.jpg";

			} else {

				currentImageUrl =
						request.getContextPath()
						+ "/"
						+ currentImagePath;
			}
		%>

		<section class="form-card">

			<div class="service-information">

				<h2>
					<%=service.getName()%>
				</h2>

				<p>
					Select a new image below to replace the current one.
				</p>

			</div>

			<div class="image-section">

				<div class="image-panel">

					<h3>Current Image</h3>

					<img
						src="<%=currentImageUrl%>"
						alt="Current image for <%=service.getName()%>"
						class="service-image">

				</div>

				<div
					id="newImagePanel"
					class="image-panel new-image-panel">

					<h3>New Image Preview</h3>

					<div
						id="emptyPreview"
						class="empty-preview">

						No new image selected

					</div>

					<img
						id="newImagePreview"
						class="service-image new-image-preview"
						alt="New service image preview">

				</div>

			</div>

			<form
				id="updatePhotoForm"
				method="post"
				action="<%=request.getContextPath()%>/UpdatePhotoServlet"
				enctype="multipart/form-data"
				class="update-photo-form">

				<input
					type="hidden"
					name="serviceId"
					value="<%=service.getId()%>">

				<div class="form-group">

					<label for="serviceImage">
						Choose New Image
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
						Accepted formats: JPG, JPEG, PNG and WebP.
						Maximum file size: 5 MB.
					</p>

					<p
						id="clientValidationMessage"
						class="client-validation-message"
						aria-live="polite">
					</p>

				</div>

				<div class="form-actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
						class="btn-cancel">

						Cancel

					</a>

					<button
						type="submit"
						class="btn-submit">

						Update Image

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
			document.getElementById("serviceImage");

		const previewImage =
			document.getElementById("newImagePreview");

		const emptyPreview =
			document.getElementById("emptyPreview");

		const validationMessage =
			document.getElementById(
				"clientValidationMessage"
			);

		const updatePhotoForm =
			document.getElementById(
				"updatePhotoForm"
			);

		let previewUrl = null;
		let selectedImageIsValid = false;

		function clearPreview() {

			if (previewUrl !== null) {
				URL.revokeObjectURL(previewUrl);
				previewUrl = null;
			}

			previewImage.removeAttribute("src");
			previewImage.classList.remove("show");
			emptyPreview.classList.remove("hide");

			selectedImageIsValid = false;
		}

		function showValidationMessage(message) {

			validationMessage.textContent = message;
			validationMessage.classList.add("show");
		}

		function clearValidationMessage() {

			validationMessage.textContent = "";
			validationMessage.classList.remove("show");
		}

		if (imageInput) {

			imageInput.addEventListener(
				"change",
				function () {

					clearPreview();
					clearValidationMessage();

					const selectedFile =
						imageInput.files[0];

					if (!selectedFile) {
						return;
					}

					const allowedTypes = [
						"image/jpeg",
						"image/png",
						"image/webp"
					];

					if (!allowedTypes.includes(
							selectedFile.type)) {

						showValidationMessage(
							"Please choose a JPG, JPEG, PNG or WebP image."
						);

						imageInput.value = "";
						return;
					}

					const maximumSize =
						5 * 1024 * 1024;

					if (selectedFile.size > maximumSize) {

						showValidationMessage(
							"The selected image must be 5 MB or smaller."
						);

						imageInput.value = "";
						return;
					}

					previewUrl =
						URL.createObjectURL(
							selectedFile
						);

					previewImage.src = previewUrl;
					previewImage.classList.add("show");
					emptyPreview.classList.add("hide");

					selectedImageIsValid = true;
				}
			);
		}

		if (updatePhotoForm) {

			updatePhotoForm.addEventListener(
				"submit",
				function (event) {

					if (!selectedImageIsValid) {

						event.preventDefault();

						showValidationMessage(
							"Please select a valid new service image."
						);
					}
				}
			);
		}

		window.addEventListener(
			"beforeunload",
			function () {

				if (previewUrl !== null) {
					URL.revokeObjectURL(previewUrl);
				}
			}
		);
	</script>

</body>
</html>