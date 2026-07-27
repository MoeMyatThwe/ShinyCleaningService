/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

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

@WebServlet("/UpdatePhotoServlet")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 5 * 1024 * 1024,
	maxRequestSize = 6 * 1024 * 1024
)
public class UpdatePhotoServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	private static final Set<String> ALLOWED_EXTENSIONS =
			Set.of(
				".jpg",
				".jpeg",
				".png",
				".webp"
			);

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

		String serviceIdText =
				request.getParameter("serviceId");

		Path newImagePath = null;

		try {
			if (serviceIdText == null
					|| serviceIdText.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Service ID is required."
				);
			}

			int serviceId =
					Integer.parseInt(serviceIdText);

			ServiceDAO serviceDAO =
					new ServiceDAO();

			Service existingService =
					serviceDAO.retrieveServiceById(
							serviceId
					);

			if (existingService == null) {
				throw new IllegalArgumentException(
						"The selected service could not be found."
				);
			}

			Part imagePart =
					request.getPart("serviceImage");

			if (imagePart == null
					|| imagePart.getSize() == 0) {

				throw new IllegalArgumentException(
						"Please select a new service image."
				);
			}

			String submittedFileName =
					imagePart.getSubmittedFileName();

			if (submittedFileName == null
					|| submittedFileName.isBlank()) {

				throw new IllegalArgumentException(
						"Please select a new service image."
				);
			}

			String originalFileName =
					Paths.get(submittedFileName)
							.getFileName()
							.toString();

			String extension =
					getFileExtension(
							originalFileName
					);

			if (!ALLOWED_EXTENSIONS.contains(
					extension)) {

				throw new IllegalArgumentException(
						"Only JPG, JPEG, PNG and WebP images are allowed."
				);
			}

			String contentType =
					imagePart.getContentType();

			if (contentType == null
					|| !ALLOWED_CONTENT_TYPES.contains(
							contentType)) {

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

			newImagePath =
					galleryDirectory.resolve(
							generatedFileName
					);

			try (
				InputStream imageStream =
						imagePart.getInputStream()
			) {

				Files.copy(
						imageStream,
						newImagePath,
						StandardCopyOption.REPLACE_EXISTING
				);
			}

			String databaseImagePath =
					"gallery/"
					+ generatedFileName;

			boolean updated =
					serviceDAO.updateServicePhoto(
							serviceId,
							databaseImagePath
					);

			if (!updated) {

				Files.deleteIfExists(
						newImagePath
				);

				throw new ServletException(
						"The service image could not be updated."
				);
			}

			deleteOldImage(
					existingService.getImage(),
					galleryDirectory
			);

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminRetrieveServices.jsp"
			);

		} catch (NumberFormatException e) {

			deleteUploadedImage(newImagePath);

			forwardWithError(
					request,
					response,
					serviceIdText,
					"The service ID is invalid."
			);

		} catch (IllegalArgumentException e) {

			deleteUploadedImage(newImagePath);

			forwardWithError(
					request,
					response,
					serviceIdText,
					e.getMessage()
			);

		} catch (Exception e) {

			deleteUploadedImage(newImagePath);

			e.printStackTrace();

			forwardWithError(
					request,
					response,
					serviceIdText,
					"An error occurred while updating the service image."
			);
		}
	}

	private String getFileExtension(
			String fileName) {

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

	private void deleteOldImage(
			String oldDatabaseImagePath,
			Path galleryDirectory) {

		if (oldDatabaseImagePath == null
				|| oldDatabaseImagePath.trim().isEmpty()) {

			return;
		}

		/*
		 * Do not delete a shared default image.
		 */
		if (oldDatabaseImagePath.contains(
				"default-image")) {

			return;
		}

		String oldFileName =
				Paths.get(oldDatabaseImagePath)
						.getFileName()
						.toString();

		try {
			Files.deleteIfExists(
					galleryDirectory.resolve(
							oldFileName
					)
			);

		} catch (IOException e) {
			e.printStackTrace();
		}
	}

	private void deleteUploadedImage(
			Path imagePath) {

		if (imagePath == null) {
			return;
		}

		try {
			Files.deleteIfExists(imagePath);

		} catch (IOException e) {
			e.printStackTrace();
		}
	}

	private void forwardWithError(
			HttpServletRequest request,
			HttpServletResponse response,
			String serviceIdText,
			String errorMessage)
			throws ServletException, IOException {

		request.setAttribute(
				"errorMessage",
				errorMessage
		);

		String safeServiceId =
				serviceIdText == null
				? ""
				: serviceIdText;

		request
			.getRequestDispatcher(
				"/jsp/adminUpdatePhoto.jsp?serviceId="
				+ safeServiceId
			)
			.forward(
				request,
				response
			);
	}
}