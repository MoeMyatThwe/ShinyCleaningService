package com.cleaningService.servlet;

import java.io.IOException;
import java.io.InputStream;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

import java.util.Set;

import com.cleaningService.dao.CategoryDAO;
import com.cleaningService.model.Category;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet("/CreateCategoryServlet")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 5 * 1024 * 1024,
	maxRequestSize = 6 * 1024 * 1024
)
public class CreateCategoryServlet
		extends HttpServlet {

	private static final long serialVersionUID = 1L;

	private static final Set<String>
			ALLOWED_EXTENSIONS =
			Set.of(
				".jpg",
				".jpeg",
				".png",
				".webp"
			);

	private static final Set<String>
			ALLOWED_CONTENT_TYPES =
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
			String categoryName =
					request.getParameter(
							"categoryName");

			String description =
					request.getParameter(
							"categoryDescription");

			storePreviousValues(
					request,
					categoryName,
					description
			);

			validateRequired(
					categoryName,
					"Category name is required."
			);

			validateRequired(
					description,
					"Category description is required."
			);

			Part imagePart =
					request.getPart(
							"categoryImage");

			if (imagePart == null
					|| imagePart.getSize() == 0) {

				throw new IllegalArgumentException(
						"Please select a category image."
				);
			}

			String submittedFileName =
					imagePart.getSubmittedFileName();

			if (submittedFileName == null
					|| submittedFileName.isBlank()) {

				throw new IllegalArgumentException(
						"Please select a category image."
				);
			}

			String originalFileName =
					Paths.get(submittedFileName)
							.getFileName()
							.toString();

			String extension =
					getFileExtension(
							originalFileName);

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
					"category_"
					+ System.currentTimeMillis()
					+ extension;

			String galleryRealPath =
					getServletContext()
							.getRealPath(
									"/gallery");

			if (galleryRealPath == null) {

				throw new ServletException(
						"Unable to locate the gallery folder."
				);
			}

			Path galleryDirectory =
					Paths.get(galleryRealPath);

			Files.createDirectories(
					galleryDirectory);

			savedImagePath =
					galleryDirectory.resolve(
							generatedFileName);

			try (
				InputStream imageStream =
						imagePart.getInputStream()
			) {

				Files.copy(
						imageStream,
						savedImagePath,
						StandardCopyOption
								.REPLACE_EXISTING
				);
			}

			String databaseImagePath =
					"gallery/"
					+ generatedFileName;

			Category category =
					new Category(
							categoryName.trim(),
							description.trim(),
							databaseImagePath
					);

			CategoryDAO categoryDAO =
					new CategoryDAO();

			boolean created =
					categoryDAO.createCategory(
							category);

			if (!created) {

				deleteUploadedImage(
						savedImagePath);

				throw new ServletException(
						"Category could not be created."
				);
			}

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminRetrieveAllCategories.jsp"
			);

		} catch (IllegalArgumentException e) {

			deleteUploadedImage(
					savedImagePath);

			forwardWithError(
					request,
					response,
					e.getMessage()
			);

		} catch (Exception e) {

			deleteUploadedImage(
					savedImagePath);

			e.printStackTrace();

			forwardWithError(
					request,
					response,
					"An error occurred while creating the category."
			);
		}
	}

	private void validateRequired(
			String value,
			String errorMessage) {

		if (value == null
				|| value.trim().isEmpty()) {

			throw new IllegalArgumentException(
					errorMessage);
		}
	}

	private String getFileExtension(
			String fileName) {

		int dotIndex =
				fileName.lastIndexOf('.');

		if (dotIndex < 0
				|| dotIndex
					== fileName.length() - 1) {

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
			String categoryName,
			String description) {

		request.setAttribute(
				"previousCategoryName",
				categoryName == null
						? ""
						: categoryName
		);

		request.setAttribute(
				"previousDescription",
				description == null
						? ""
						: description
		);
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
			String errorMessage)
			throws ServletException, IOException {

		request.setAttribute(
				"errorMessage",
				errorMessage
		);

		request
				.getRequestDispatcher(
						"/jsp/adminCreateCategory.jsp"
				)
				.forward(
						request,
						response
				);
	}
}