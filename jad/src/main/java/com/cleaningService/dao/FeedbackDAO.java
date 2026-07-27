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

import com.cleaningService.model.Feedback;
import com.cleaningService.util.DBConnection;

public class FeedbackDAO {

	/*
	 * Add feedback for one booking.
	 */
	public boolean addFeedback(
			int userId,
			int bookingId,
			int serviceId,
			String comments,
			int rating) {

		String sql =
				"INSERT INTO feedback " +
				"(userid, bookingid, serviceid, comment, rating) " +
				"VALUES (?, ?, ?, ?, ?)";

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

			statement.setInt(
					2,
					bookingId
			);

			statement.setInt(
					3,
					serviceId
			);

			statement.setString(
					4,
					comments
			);

			statement.setInt(
					5,
					rating
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Check whether the customer has already submitted
	 * feedback for this booking.
	 */
	public boolean feedbackExists(
			int userId,
			int bookingId) {

		String sql =
				"SELECT id " +
				"FROM feedback " +
				"WHERE userid = ? " +
				"AND bookingid = ?";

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

			statement.setInt(
					2,
					bookingId
			);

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
	 * Retrieve feedback belonging to one customer.
	 */
	public List<Feedback> retrieveFeedbackByUser(
			int userId) {

		List<Feedback> feedbackList =
				new ArrayList<>();

		String sql =
				"SELECT " +
				"f.id, " +
				"f.bookingid, " +
				"f.comment, " +
				"f.rating, " +
				"s.name AS service_name " +
				"FROM feedback f " +
				"JOIN service s " +
				"ON f.serviceid = s.id " +
				"WHERE f.userid = ? " +
				"ORDER BY f.created DESC";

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

				while (resultSet.next()) {

					Feedback feedback =
							new Feedback();

					feedback.setId(
							resultSet.getInt(
									"id"
							)
					);

					feedback.setBooking_id(
							resultSet.getInt(
									"bookingid"
							)
					);

					feedback.setComments(
							resultSet.getString(
									"comment"
							)
					);

					feedback.setRating(
							resultSet.getInt(
									"rating"
							)
					);

					feedback.setServiceName(
							resultSet.getString(
									"service_name"
							)
					);

					feedbackList.add(
							feedback
					);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return feedbackList;
	}

	/*
	 * Retrieve one feedback record belonging to a customer.
	 */
	public Feedback retrieveFeedbackById(
			int feedbackId,
			int userId) {

		Feedback feedback = null;

		String sql =
				"SELECT " +
				"f.id, " +
				"f.bookingid, " +
				"f.comment, " +
				"f.rating, " +
				"s.name AS service_name " +
				"FROM feedback f " +
				"JOIN service s " +
				"ON f.serviceid = s.id " +
				"WHERE f.id = ? " +
				"AND f.userid = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					feedbackId
			);

			statement.setInt(
					2,
					userId
			);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					feedback =
							new Feedback();

					feedback.setId(
							resultSet.getInt(
									"id"
							)
					);

					feedback.setBooking_id(
							resultSet.getInt(
									"bookingid"
							)
					);

					feedback.setComments(
							resultSet.getString(
									"comment"
							)
					);

					feedback.setRating(
							resultSet.getInt(
									"rating"
							)
					);

					feedback.setServiceName(
							resultSet.getString(
									"service_name"
							)
					);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return feedback;
	}

	/*
	 * Update feedback belonging to the logged-in customer.
	 */
	public boolean updateFeedback(
			int feedbackId,
			int userId,
			String comments,
			int rating) {

		String sql =
				"UPDATE feedback " +
				"SET comment = ?, rating = ? " +
				"WHERE id = ? " +
				"AND userid = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					comments
			);

			statement.setInt(
					2,
					rating
			);

			statement.setInt(
					3,
					feedbackId
			);

			statement.setInt(
					4,
					userId
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/*
	 * Delete only feedback belonging to the logged-in customer.
	 */
	public boolean deleteFeedback(
			int feedbackId,
			int userId) {

		String sql =
				"DELETE FROM feedback " +
				"WHERE id = ? " +
				"AND userid = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					feedbackId
			);

			statement.setInt(
					2,
					userId
			);

			return statement.executeUpdate() > 0;

		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	/////////////////////////////////////////////////////////////////////////////
	// ADMIN
	/////////////////////////////////////////////////////////////////////////////

	public int retrieveFeedbackNum() {

		int count = 0;

		String sql =
				"SELECT COUNT(id) AS feedback_count " +
				"FROM feedback";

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
								"feedback_count"
						);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return count;
	}

	/*
	 * Admin can retrieve feedback from every customer.
	 */
	public List<Feedback> retrieveAllFeedbacks() {

		List<Feedback> feedbackList =
				new ArrayList<>();

		String sql =
				"SELECT " +
				"f.id, " +
				"f.bookingid, " +
				"f.comment, " +
				"f.rating, " +
				"u.name AS customer_name, " +
				"s.name AS service_name " +
				"FROM feedback f " +
				"JOIN users u " +
				"ON f.userid = u.id " +
				"JOIN service s " +
				"ON f.serviceid = s.id " +
				"ORDER BY f.created DESC";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql);

			ResultSet resultSet =
					statement.executeQuery()
		) {

			while (resultSet.next()) {

				Feedback feedback =
						new Feedback();

				feedback.setId(
						resultSet.getInt(
								"id"
						)
				);

				feedback.setBooking_id(
						resultSet.getInt(
								"bookingid"
						)
				);

				feedback.setComments(
						resultSet.getString(
								"comment"
						)
				);

				feedback.setRating(
						resultSet.getInt(
								"rating"
						)
				);

				feedback.setUsername(
						resultSet.getString(
								"customer_name"
						)
				);

				feedback.setServiceName(
						resultSet.getString(
								"service_name"
						)
				);

				feedbackList.add(
						feedback
				);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return feedbackList;
	}
}