package com.cleaningService.servlet;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;

import com.cleaningService.dao.ServiceDAO;
import com.cleaningService.model.Service;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet("/CreateServiceServlet")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 5 * 1024 * 1024,
	maxRequestSize = 6 * 1024 * 1024
)
public class CreateServiceServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	private static final Set<String> ALLOWED_EXTENSIONS =
			Set.of(".jpg", ".jpeg", ".png", ".webp");

	private static final Set<String> ALLOWED_CONTENT_TYPES =
			Set.of(
				"image/jpeg",
				"image/png",
				"image/webp"
			);

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");

		Path savedImagePath = null;

		try {
			String serviceName =
					request.getParameter("serviceName");

			String description =
					request.getParameter("description");

			String priceText =
					request.getParameter("price");

			String categoryText =
					request.getParameter("category");

			/*
			 * Store previous form values so the JSP can display
			 * them again when validation fails.
			 */
			storePreviousValues(
					request,
					serviceName,
					description,
					priceText,
					categoryText
			);

			validateRequired(
					serviceName,
					"Service name is required."
			);

			validateRequired(
					description,
					"Description is required."
			);

			validateRequired(
					priceText,
					"Price is required."
			);

			validateRequired(
					categoryText,
					"Category is required."
			);

			double price =
					Double.parseDouble(priceText);

			if (price < 0) {
				throw new IllegalArgumentException(
						"Price cannot be negative."
				);
			}

			int categoryId =
					Integer.parseInt(categoryText);

			Part imagePart =
					request.getPart("serviceImage");

			if (imagePart == null
					|| imagePart.getSize() == 0) {

				throw new IllegalArgumentException(
						"Please select a service image."
				);
			}

			String submittedFileName =
					imagePart.getSubmittedFileName();

			if (submittedFileName == null
					|| submittedFileName.isBlank()) {

				throw new IllegalArgumentException(
						"Please select a service image."
				);
			}

			String originalFileName =
					Paths.get(submittedFileName)
							.getFileName()
							.toString();

			String extension =
					getFileExtension(originalFileName);

			if (!ALLOWED_EXTENSIONS.contains(extension)) {
				throw new IllegalArgumentException(
						"Only JPG, JPEG, PNG and WebP images are allowed."
				);
			}

			String contentType =
					imagePart.getContentType();

			if (contentType == null
					|| !ALLOWED_CONTENT_TYPES.contains(contentType)) {

				throw new IllegalArgumentException(
						"The selected file is not a supported image."
				);
			}

			String generatedFileName =
					"service_"
					+ System.currentTimeMillis()
					+ extension;

			String galleryRealPath =
					getServletContext()
							.getRealPath("/gallery");

			if (galleryRealPath == null) {
				throw new ServletException(
						"Unable to locate the gallery folder."
				);
			}

			Path galleryDirectory =
					Paths.get(galleryRealPath);

			Files.createDirectories(
					galleryDirectory
			);

			savedImagePath =
					galleryDirectory.resolve(
							generatedFileName
					);

			try (
				InputStream imageStream =
						imagePart.getInputStream()
			) {
				Files.copy(
						imageStream,
						savedImagePath,
						StandardCopyOption.REPLACE_EXISTING
				);
			}

			/*
			 * This path is stored in the service table.
			 *
			 * Example:
			 * gallery/service_123456789.png
			 */
			String databaseImagePath =
					"gallery/" + generatedFileName;

			Service service =
					new Service(
							serviceName.trim(),
							description.trim(),
							price,
							categoryId,
							databaseImagePath
					);

			ServiceDAO serviceDAO =
					new ServiceDAO();

			boolean created =
					serviceDAO.createService(service);

			if (!created) {
				deleteUploadedImage(
						savedImagePath
				);

				throw new ServletException(
						"Service could not be created."
				);
			}

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminRetrieveServices.jsp"
			);

		} catch (NumberFormatException e) {

			deleteUploadedImage(
					savedImagePath
			);

			forwardWithError(
					request,
					response,
					"Price or category contains an invalid value."
			);

		} catch (IllegalArgumentException e) {

			deleteUploadedImage(
					savedImagePath
			);

			forwardWithError(
					request,
					response,
					e.getMessage()
			);

		} catch (Exception e) {

			deleteUploadedImage(
					savedImagePath
			);

			e.printStackTrace();

			forwardWithError(
					request,
					response,
					"An error occurred while creating the service."
			);
		}
	}

	private void validateRequired(
			String value,
			String errorMessage) {

		if (value == null
				|| value.trim().isEmpty()) {

			throw new IllegalArgumentException(
					errorMessage
			);
		}
	}

	private String getFileExtension(
			String fileName) {

		if (fileName == null
				|| fileName.isBlank()) {

			throw new IllegalArgumentException(
					"Please select a service image."
			);
		}

		int dotIndex =
				fileName.lastIndexOf('.');

		if (dotIndex < 0
				|| dotIndex == fileName.length() - 1) {

			throw new IllegalArgumentException(
					"The image file has an invalid extension."
			);
		}

		return fileName
				.substring(dotIndex)
				.toLowerCase();
	}

	private void storePreviousValues(
			HttpServletRequest request,
			String serviceName,
			String description,
			String priceText,
			String categoryText) {

		request.setAttribute(
				"previousName",
				serviceName == null
						? ""
						: serviceName
		);

		request.setAttribute(
				"previousDescription",
				description == null
						? ""
						: description
		);

		request.setAttribute(
				"previousPrice",
				priceText == null
						? ""
						: priceText
		);

		request.setAttribute(
				"previousCategory",
				categoryText == null
						? ""
						: categoryText
		);
	}

	private void deleteUploadedImage(
			Path imagePath) {

		if (imagePath == null) {
			return;
		}

		try {
			Files.deleteIfExists(
					imagePath
			);

		} catch (IOException e) {
			e.printStackTrace();
		}
	}

	private void forwardWithError(
			HttpServletRequest request,
			HttpServletResponse response,
			String errorMessage)
			throws ServletException, IOException {

		request.setAttribute(
				"errorMessage",
				errorMessage
		);

		request
				.getRequestDispatcher(
						"/jsp/adminCreateService.jsp"
				)
				.forward(
						request,
						response
				);
	}
}