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

				categories.add(category);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return categories;
	}

	/*
	 * Retrieve one category.
	 */
	public Category retrieveCategoryById(
			int categoryId) {

		Category category = null;

		String sql =
				"SELECT id, name, description, image " +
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
			e.printStackTrace();
		}

		return category;
	}

	/*
	 * Create category with name, description and image.
	 */
	public boolean createCategory(
			Category category) {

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

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Update category information without changing image.
	 */
	public boolean updateCategory(
			Category category) {

		String sql =
				"UPDATE category " +
				"SET name = ?, description = ? " +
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

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Update category image separately.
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

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Delete category.
	 */
	public boolean deleteCategory(
			int id) {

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
					id);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}
}