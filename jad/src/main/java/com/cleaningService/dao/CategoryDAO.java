package com.cleaningService.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import com.cleaningService.model.Category;
import com.cleaningService.util.DBConnection;

public class CategoryDAO {

	/*
	 * Retrieve all categories together with:
	 *
	 * 1. Number of services under each category.
	 * 2. Number of bookings made for those services.
	 */
	public List<Category> getAllCategory() {

		List<Category> categories =
				new ArrayList<>();

		String sql =
				"SELECT " +
				"c.id, " +
				"c.name, " +
				"c.description, " +
				"c.image, " +
				"COUNT(DISTINCT s.id) AS service_count, " +
				"COUNT(DISTINCT b.id) AS booking_count " +
				"FROM category c " +
				"LEFT JOIN service s " +
				"ON s.category_id = c.id " +
				"LEFT JOIN bookings b " +
				"ON b.serviceid = s.id " +
				"GROUP BY " +
				"c.id, " +
				"c.name, " +
				"c.description, " +
				"c.image " +
				"ORDER BY c.id";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql);

			ResultSet resultSet =
					statement.executeQuery()
		) {

			while (resultSet.next()) {

				Category category =
						new Category();

				category.setId(
						resultSet.getInt(
								"id"));

				category.setCategoryName(
						resultSet.getString(
								"name"));

				category.setDescription(
						resultSet.getString(
								"description"));

				category.setImage(
						resultSet.getString(
								"image"));

				category.setServiceCount(
						resultSet.getInt(
								"service_count"));

				category.setBookingCount(
						resultSet.getInt(
								"booking_count"));

				categories.add(
						category);
			}

		} catch (SQLException e) {

			System.err.println(
					"Unable to retrieve categories: "
					+ e.getMessage());

			e.printStackTrace();
		}

		return categories;
	}

	/*
	 * Retrieve one category by ID.
	 */
	public Category retrieveCategoryById(
			int categoryId) {

		Category category = null;

		String sql =
				"SELECT " +
				"id, " +
				"name, " +
				"description, " +
				"image " +
				"FROM category " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					category =
							new Category();

					category.setId(
							resultSet.getInt(
									"id"));

					category.setCategoryName(
							resultSet.getString(
									"name"));

					category.setDescription(
							resultSet.getString(
									"description"));

					category.setImage(
							resultSet.getString(
									"image"));
				}
			}

		} catch (SQLException e) {

			System.err.println(
					"Unable to retrieve category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();
		}

		return category;
	}

	/*
	 * Check whether a category exists.
	 */
	public boolean categoryExists(
			int categoryId) {

		String sql =
				"SELECT 1 " +
				"FROM category " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				return resultSet.next();
			}

		} catch (SQLException e) {

			System.err.println(
					"Unable to check category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();

			return false;
		}
	}

	/*
	 * Create a category.
	 */
	public boolean createCategory(
			Category category) {

		if (category == null) {

			return false;
		}

		String sql =
				"INSERT INTO category " +
				"(name, description, image) " +
				"VALUES (?, ?, ?)";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					category.getCategoryName());

			statement.setString(
					2,
					category.getDescription());

			statement.setString(
					3,
					category.getImage());

			int rowsInserted =
					statement.executeUpdate();

			return rowsInserted > 0;

		} catch (SQLException e) {

			System.err.println(
					"Unable to create category: "
					+ e.getMessage());

			e.printStackTrace();

			return false;
		}
	}

	/*
	 * Update category information without changing its image.
	 */
	public boolean updateCategory(
			Category category) {

		if (category == null) {

			return false;
		}

		String sql =
				"UPDATE category " +
				"SET name = ?, " +
				"description = ? " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					category.getCategoryName());

			statement.setString(
					2,
					category.getDescription());

			statement.setInt(
					3,
					category.getId());

			int rowsUpdated =
					statement.executeUpdate();

			return rowsUpdated > 0;

		} catch (SQLException e) {

			System.err.println(
					"Unable to update category ID "
					+ category.getId()
					+ ": "
					+ e.getMessage());

			e.printStackTrace();

			return false;
		}
	}

	/*
	 * Update a category image separately.
	 */
	public boolean updateCategoryImage(
			int categoryId,
			String image) {

		String sql =
				"UPDATE category " +
				"SET image = ? " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					image);

			statement.setInt(
					2,
					categoryId);

			int rowsUpdated =
					statement.executeUpdate();

			return rowsUpdated > 0;

		} catch (SQLException e) {

			System.err.println(
					"Unable to update image for category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();

			return false;
		}
	}

	/*
	 * Count how many services belong to a category.
	 *
	 * A category should not be deleted while services
	 * still reference it.
	 */
	public int countServicesByCategory(
			int categoryId) {

		String sql =
				"SELECT COUNT(*) AS service_count " +
				"FROM service " +
				"WHERE category_id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					return resultSet.getInt(
							"service_count");
				}
			}

		} catch (SQLException e) {

			System.err.println(
					"Unable to count services for category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();
		}

		return 0;
	}

	/*
	 * Count how many bookings are connected to services
	 * under a category.
	 */
	public int countBookingsByCategory(
			int categoryId) {

		String sql =
				"SELECT COUNT(DISTINCT b.id) AS booking_count " +
				"FROM service s " +
				"INNER JOIN bookings b " +
				"ON b.serviceid = s.id " +
				"WHERE s.category_id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					return resultSet.getInt(
							"booking_count");
				}
			}

		} catch (SQLException e) {

			System.err.println(
					"Unable to count bookings for category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();
		}

		return 0;
	}
	

	/*
	 * Delete a category.
	 *
	 * The method checks for connected services before
	 * attempting the delete. This prevents foreign-key errors.
	 */
	public boolean deleteCategory(
			int categoryId) {

		if (!categoryExists(
				categoryId)) {

			return false;
		}

		int serviceCount =
				countServicesByCategory(
						categoryId);

		if (serviceCount > 0) {

			System.err.println(
					"Category ID "
					+ categoryId
					+ " cannot be deleted because it contains "
					+ serviceCount
					+ " service(s).");

			return false;
		}

		String sql =
				"DELETE FROM category " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId);

			int rowsDeleted =
					statement.executeUpdate();

			return rowsDeleted > 0;

		} catch (SQLException e) {

			System.err.println(
					"Unable to delete category ID "
					+ categoryId
					+ ": "
					+ e.getMessage());

			e.printStackTrace();

			return false;
		}
	}
}