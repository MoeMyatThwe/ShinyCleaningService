/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

	/*
	 * Get a PostgreSQL database connection.
	 */
	public static Connection getConnection()
			throws SQLException {

		try {

			/*
			 * Load PostgreSQL JDBC driver.
			 */
			Class.forName(
					"org.postgresql.Driver");

		} catch (ClassNotFoundException e) {

			throw new SQLException(
					"PostgreSQL JDBC Driver not found.",
					e);
		}

		return DriverManager.getConnection(
				Config.DB_URL,
				Config.DB_USER,
				Config.DB_PASSWORD);
	}

	/*
	 * Test the database connection.
	 */
	public static void testConnection() {

		try (
			Connection connection =
					getConnection()
		) {

			System.out.println(
					"Database connection successful.");

			System.out.println(
					"Connected to:");

			System.out.println(
					Config.DB_URL);

		} catch (SQLException e) {

			System.err.println(
					"Database connection failed.");

			System.err.println(
					"SQL State : "
					+ e.getSQLState());

			System.err.println(
					"Error Code: "
					+ e.getErrorCode());

			e.printStackTrace();
		}
	}

	/*
	 * Run this class to test the connection.
	 */
	public static void main(
			String[] args) {

		testConnection();
	}
}