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

@WebServlet("/UpdateCategoryServlet")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 5 * 1024 * 1024,
	maxRequestSize = 6 * 1024 * 1024
)
public class UpdateCategoryServlet
		extends HttpServlet {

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

		Path newImagePath = null;

		try {
			String categoryIdText =
					request.getParameter("categoryId");

			String categoryName =
					request.getParameter("categoryName");

			String description =
					request.getParameter(
							"categoryDescription");

			request.setAttribute(
					"previousCategoryName",
					categoryName
			);

			request.setAttribute(
					"previousDescription",
					description
			);

			if (categoryIdText == null
					|| categoryIdText.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Category ID is required."
				);
			}

			if (categoryName == null
					|| categoryName.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Category name is required."
				);
			}

			if (description == null
					|| description.trim().isEmpty()) {

				throw new IllegalArgumentException(
						"Category description is required."
				);
			}

			int categoryId =
					Integer.parseInt(categoryIdText);

			CategoryDAO categoryDAO =
					new CategoryDAO();

			Category existingCategory =
					categoryDAO.retrieveCategoryById(
							categoryId
					);

			if (existingCategory == null) {
				throw new IllegalArgumentException(
						"Category could not be found."
				);
			}

			Category updatedCategory =
					new Category();

			updatedCategory.setId(categoryId);
			updatedCategory.setCategoryName(
					categoryName.trim()
			);

			updatedCategory.setDescription(
					description.trim()
			);

			boolean categoryUpdated =
					categoryDAO.updateCategory(
							updatedCategory
					);

			if (!categoryUpdated) {
				throw new ServletException(
						"Category information could not be updated."
				);
			}

			Part imagePart =
					request.getPart("categoryImage");

			if (imagePart != null
					&& imagePart.getSize() > 0) {

				String originalFileName =
						Paths.get(
							imagePart.getSubmittedFileName()
						)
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

				if (!ALLOWED_CONTENT_TYPES.contains(
						imagePart.getContentType())) {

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
										"/gallery"
								);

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
					InputStream stream =
							imagePart.getInputStream()
				) {
					Files.copy(
							stream,
							newImagePath,
							StandardCopyOption
									.REPLACE_EXISTING
					);
				}

				String databaseImagePath =
						"gallery/"
						+ generatedFileName;

				boolean imageUpdated =
						categoryDAO.updateCategoryImage(
								categoryId,
								databaseImagePath
						);

				if (!imageUpdated) {
					Files.deleteIfExists(
							newImagePath
					);

					throw new ServletException(
							"Category image could not be updated."
					);
				}

				deleteOldImage(
						existingCategory.getImage(),
						galleryDirectory
				);
			}

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminRetrieveAllCategories.jsp"
			);

		} catch (Exception e) {

			if (newImagePath != null) {
				Files.deleteIfExists(
						newImagePath
				);
			}

			e.printStackTrace();

			request.setAttribute(
					"errorMessage",
					e.getMessage()
			);

			request.getRequestDispatcher(
					"/jsp/adminUpdateCategory.jsp"
			).forward(request, response);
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
			String oldDatabasePath,
			Path galleryDirectory) {

		if (oldDatabasePath == null
				|| oldDatabasePath.trim().isEmpty()) {

			return;
		}

		String fileName =
				Paths.get(oldDatabasePath)
						.getFileName()
						.toString();

		try {
			Files.deleteIfExists(
					galleryDirectory.resolve(
							fileName
					)
			);

		} catch (IOException e) {
			e.printStackTrace();
		}
	}
}