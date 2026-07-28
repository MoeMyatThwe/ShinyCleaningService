/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import com.cleaningService.model.Service;
import com.cleaningService.util.DBConnection;

public class ServiceDAO {

	/*
	 * Retrieve all services.
	 */
	public List<Service> retrieveService() {

		List<Service> services =
				new ArrayList<>();

		String sql =
				"SELECT id, name, description, price, " +
				"category_id, image " +
				"FROM service " +
				"ORDER BY id";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql);

			ResultSet resultSet =
					statement.executeQuery()
		) {

			while (resultSet.next()) {

				Service service =
						new Service();

				service.setId(
						resultSet.getInt("id")
				);

				service.setName(
						resultSet.getString("name")
				);

				service.setDescription(
						resultSet.getString(
								"description")
				);

				service.setPrice(
						resultSet.getDouble("price")
				);

				service.setCategory_id(
						resultSet.getInt(
								"category_id")
				);

				service.setImage(
						resultSet.getString("image")
				);

				services.add(service);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return services;
	}

	/*
	 * Retrieve one service by ID.
	 */
	public Service retrieveServiceById(int id) {

		Service service = null;

		String sql =
				"SELECT id, name, description, price, " +
				"category_id, image " +
				"FROM service " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(1, id);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					service =
							new Service();

					service.setId(
							resultSet.getInt("id")
					);

					service.setName(
							resultSet.getString("name")
					);

					service.setDescription(
							resultSet.getString(
									"description")
					);

					service.setPrice(
							resultSet.getDouble("price")
					);

					service.setCategory_id(
							resultSet.getInt(
									"category_id")
					);

					service.setImage(
							resultSet.getString("image")
					);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return service;
	}

	/*
	 * Retrieve services belonging to one category.
	 */
	public List<Service> retrieveServicesByCategory(
			int categoryId) {

		List<Service> services =
				new ArrayList<>();

		String sql =
				"SELECT id, name, description, price, " +
				"category_id, image " +
				"FROM service " +
				"WHERE category_id = ? " +
				"ORDER BY id";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					categoryId
			);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				while (resultSet.next()) {

					Service service =
							new Service();

					service.setId(
							resultSet.getInt("id")
					);

					service.setName(
							resultSet.getString("name")
					);

					service.setDescription(
							resultSet.getString(
									"description")
					);

					service.setPrice(
							resultSet.getDouble("price")
					);

					service.setCategory_id(
							resultSet.getInt(
									"category_id")
					);

					service.setImage(
							resultSet.getString("image")
					);

					services.add(service);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return services;
	}

	/*
	 * Create a new service.
	 */
	public boolean createService(Service service) {

		String sql =
				"INSERT INTO service " +
				"(name, description, price, category_id, image) " +
				"VALUES (?, ?, ?, ?, ?)";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					service.getName()
			);

			statement.setString(
					2,
					service.getDescription()
			);

			statement.setDouble(
					3,
					service.getPrice()
			);

			statement.setInt(
					4,
					service.getCategory_id()
			);

			statement.setString(
					5,
					service.getImage()
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Update service details without changing its image.
	 */
	public boolean updateService(Service service) {

		String sql =
				"UPDATE service " +
				"SET name = ?, " +
				"description = ?, " +
				"price = ?, " +
				"category_id = ? " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					service.getName()
			);

			statement.setString(
					2,
					service.getDescription()
			);

			statement.setDouble(
					3,
					service.getPrice()
			);

			statement.setInt(
					4,
					service.getCategory_id()
			);

			statement.setInt(
					5,
					service.getId()
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Update only a service image.
	 */
	public boolean updateServicePhoto(
			int serviceId,
			String image) {

		String sql =
				"UPDATE service " +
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
					image
			);

			statement.setInt(
					2,
					serviceId
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Delete one service by ID.
	 */
	public boolean deleteService(int id) {

		String sql =
				"DELETE FROM service " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					id
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}
	
	/*
	 * Count services belonging to one category.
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
					connection.prepareStatement(
							sql)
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
	 * Count all services.
	 */
	public int retrieveNumberOfServices() {

		int count = 0;

		String sql =
				"SELECT COUNT(id) AS service_count " +
				"FROM service";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql);

			ResultSet resultSet =
					statement.executeQuery()
		) {

			if (resultSet.next()) {

				count =
						resultSet.getInt(
								"service_count"
						);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return count;
	}
}