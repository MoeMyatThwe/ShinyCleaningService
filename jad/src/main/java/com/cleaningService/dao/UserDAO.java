/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.dao;

import java.sql.Connection;
import java.sql.Timestamp;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;

import com.cleaningService.model.User;
import com.cleaningService.util.DBConnection;

public class UserDAO {

	public boolean registerUser(User user) {

		boolean isUserRegistered = false;

		String sql =
				"INSERT INTO users " +
				"(name, email, password, phone_number, " +
				"address, postal_code, role_id) " +
				"VALUES (?, ?, ?, ?, ?, ?, ?)";

		String hashedPassword =
				BCrypt.hashpw(
						user.getPassword(),
						BCrypt.gensalt()
				);

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					user.getName()
			);

			statement.setString(
					2,
					user.getEmail()
			);

			statement.setString(
					3,
					hashedPassword
			);

			statement.setString(
					4,
					user.getPhoneNum()
			);

			statement.setString(
					5,
					user.getAddress()
			);

			statement.setInt(
					6,
					user.getPostalCode()
			);

			/*
			 * New registered users are customers.
			 */
			statement.setInt(
					7,
					2
			);

			int rowsInserted =
					statement.executeUpdate();

			if (rowsInserted > 0) {
				isUserRegistered = true;
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return isUserRegistered;
	}

	public User getUserByEmail(
			String email,
			String password) {

		User user = null;

		String sql =
				"SELECT id, name, email, password, " +
				"phone_number, address, postal_code, role_id " +
				"FROM users " +
				"WHERE email = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					email
			);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					String storedPassword =
							resultSet.getString(
									"password"
							);

					if (BCrypt.checkpw(
							password,
							storedPassword)) {

						user = new User();

						user.setId(
								resultSet.getInt(
										"id"
								)
						);

						user.setName(
								resultSet.getString(
										"name"
								)
						);

						user.setEmail(
								resultSet.getString(
										"email"
								)
						);

						user.setPhoneNum(
								resultSet.getString(
										"phone_number"
								)
						);

						user.setAddress(
								resultSet.getString(
										"address"
								)
						);

						user.setPostalCode(
								resultSet.getInt(
										"postal_code"
								)
						);

						user.setRoleId(
								resultSet.getInt(
										"role_id"
								)
						);
					}
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return user;
	}

	public List<User> retrieveAllUsers() {

		List<User> users =
				new ArrayList<>();

		String sql =
				"SELECT id, name, email, phone_number, " +
				"address, postal_code, role_id " +
				"FROM users " +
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

				User user =
						new User();

				user.setId(
						resultSet.getInt(
								"id"
						)
				);

				user.setName(
						resultSet.getString(
								"name"
						)
				);

				user.setEmail(
						resultSet.getString(
								"email"
						)
				);

				user.setPhoneNum(
						resultSet.getString(
								"phone_number"
						)
				);

				user.setAddress(
						resultSet.getString(
								"address"
						)
				);

				user.setPostalCode(
						resultSet.getInt(
								"postal_code"
						)
				);

				user.setRoleId(
						resultSet.getInt(
								"role_id"
						)
				);

				users.add(user);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return users;
	}

	/*
	 * Retrieve one user for adminUpdateMember.jsp.
	 */
	public User retrieveUserById(int userId) {

		User user = null;

		String sql =
				"SELECT id, name, email, phone_number, " +
				"address, postal_code, role_id " +
				"FROM users " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					userId
			);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					user = new User();

					user.setId(
							resultSet.getInt(
									"id"
							)
					);

					user.setName(
							resultSet.getString(
									"name"
							)
					);

					user.setEmail(
							resultSet.getString(
									"email"
							)
					);

					user.setPhoneNum(
							resultSet.getString(
									"phone_number"
							)
					);

					user.setAddress(
							resultSet.getString(
									"address"
							)
					);

					user.setPostalCode(
							resultSet.getInt(
									"postal_code"
							)
					);

					user.setRoleId(
							resultSet.getInt(
									"role_id"
							)
					);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return user;
	}

	/*
	 * Update user information from the admin page.
	 *
	 * The password is not changed here.
	 */
	public boolean updateUserByAdmin(User user) {

		String sql =
				"UPDATE users " +
				"SET name = ?, " +
				"email = ?, " +
				"phone_number = ?, " +
				"address = ?, " +
				"postal_code = ?, " +
				"role_id = ?, " +
				"updated_at = CURRENT_TIMESTAMP " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					user.getName()
			);

			statement.setString(
					2,
					user.getEmail()
			);

			statement.setString(
					3,
					user.getPhoneNum()
			);

			statement.setString(
					4,
					user.getAddress()
			);

			statement.setInt(
					5,
					user.getPostalCode()
			);

			statement.setInt(
					6,
					user.getRoleId()
			);

			statement.setInt(
					7,
					user.getId()
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}
	
	/*
	 * Check whether an email belongs to an existing user.
	 */
	public boolean userEmailExists(
			String email) {

		String sql =
				"SELECT id " +
				"FROM users " +
				"WHERE LOWER(email) = LOWER(?)";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					email);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				return resultSet.next();
			}

		} catch (SQLException e) {

			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Save a hashed password reset token.
	 *
	 * The raw token sent through email is not stored.
	 */
	public boolean savePasswordResetToken(
			String email,
			String tokenHash,
			Timestamp expiryTime) {

		String sql =
				"UPDATE users " +
				"SET reset_token_hash = ?, " +
				"reset_token_expiry = ? " +
				"WHERE LOWER(email) = LOWER(?)";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					tokenHash);

			statement.setTimestamp(
					2,
					expiryTime);

			statement.setString(
					3,
					email);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {

			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Retrieve the user belonging to a valid,
	 * non-expired reset token.
	 */
	public User retrieveUserByValidResetToken(
			String tokenHash) {

		User user = null;

		String sql =
				"SELECT id, name, email, role_id " +
				"FROM users " +
				"WHERE reset_token_hash = ? " +
				"AND reset_token_expiry IS NOT NULL " +
				"AND reset_token_expiry > CURRENT_TIMESTAMP";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					tokenHash);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					user = new User();

					user.setId(
							resultSet.getInt(
									"id"));

					user.setName(
							resultSet.getString(
									"name"));

					user.setEmail(
							resultSet.getString(
									"email"));

					user.setRoleId(
							resultSet.getInt(
									"role_id"));
				}
			}

		} catch (SQLException e) {

			e.printStackTrace();
		}

		return user;
	}

	/*
	 * Replace the password and invalidate the reset token.
	 */
	public boolean resetPassword(
			int userId,
			String newPlainPassword) {

		String hashedPassword =
				BCrypt.hashpw(
						newPlainPassword,
						BCrypt.gensalt());

		String sql =
				"UPDATE users " +
				"SET password = ?, " +
				"reset_token_hash = NULL, " +
				"reset_token_expiry = NULL, " +
				"updated_at = CURRENT_TIMESTAMP " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					hashedPassword);

			statement.setInt(
					2,
					userId);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {

			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Remove an existing reset token.
	 */
	public boolean clearPasswordResetToken(
			String email) {

		String sql =
				"UPDATE users " +
				"SET reset_token_hash = NULL, " +
				"reset_token_expiry = NULL " +
				"WHERE LOWER(email) = LOWER(?)";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					email);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {

			e.printStackTrace();
			return false;
		}
	}
}