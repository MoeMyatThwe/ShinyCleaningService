package com.cleaningService.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import com.cleaningService.model.Booking;
import com.cleaningService.util.DBConnection;

public class BookingDAO {

	public List<Booking> retrieveRecentBookings(int limit) {

		List<Booking> bookings = new ArrayList<>();

		String sql =
				"SELECT b.id, " +
				"u.name AS customer_name, " +
				"s.name AS service_name, " +
				"b.booking_date, " +
				"b.booking_time " +
				"FROM bookings b " +
				"JOIN users u ON b.userid = u.id " +
				"JOIN service s ON b.serviceid = s.id " +
				"ORDER BY b.created DESC " +
				"LIMIT ?";

		try (
			Connection connection = DBConnection.getConnection();
			PreparedStatement statement = connection.prepareStatement(sql)
		) {

			statement.setInt(1, limit);

			try (ResultSet rs = statement.executeQuery()) {

				while (rs.next()) {

					Booking booking = new Booking();

					booking.setId(rs.getInt("id"));
					booking.setCustomerName(
							rs.getString("customer_name"));
					booking.setServiceName(
							rs.getString("service_name"));
					booking.setDate(
							rs.getString("booking_date"));
					booking.setTime(
							rs.getString("booking_time"));

					bookings.add(booking);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return bookings;
	}

	public List<Booking> retrieveAllBookings() {

		List<Booking> bookings = new ArrayList<>();

		String sql =
				"SELECT b.id, " +
				"b.userid, " +
				"b.serviceid, " +
				"b.categoryid, " +
				"u.name AS customer_name, " +
				"u.email AS customer_email, " +
				"u.phone_number AS customer_phone, " +
				"s.name AS service_name, " +
				"c.name AS category_name, " +
				"b.special_request, " +
				"b.duration, " +
				"b.service_address, " +
				"b.booking_date, " +
				"b.booking_time, " +
				"b.status, " +
				"b.total_price, " +
				"b.cleaner_id " +
				"FROM bookings b " +
				"JOIN users u ON b.userid = u.id " +
				"JOIN service s ON b.serviceid = s.id " +
				"JOIN category c ON b.categoryid = c.id " +
				"ORDER BY b.created DESC";

		try (
			Connection connection = DBConnection.getConnection();
			PreparedStatement statement = connection.prepareStatement(sql);
			ResultSet rs = statement.executeQuery()
		) {

			while (rs.next()) {

				Booking booking =
						mapBooking(rs);

				bookings.add(booking);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return bookings;
	}

	/*
	 * Retrieve one full booking for the admin update page.
	 */
	public Booking retrieveBookingById(int bookingId) {

		Booking booking = null;

		String sql =
				"SELECT b.id, " +
				"b.userid, " +
				"b.serviceid, " +
				"b.categoryid, " +
				"u.name AS customer_name, " +
				"u.email AS customer_email, " +
				"u.phone_number AS customer_phone, " +
				"s.name AS service_name, " +
				"c.name AS category_name, " +
				"b.special_request, " +
				"b.duration, " +
				"b.service_address, " +
				"b.booking_date, " +
				"b.booking_time, " +
				"b.status, " +
				"b.total_price, " +
				"b.cleaner_id " +
				"FROM bookings b " +
				"JOIN users u ON b.userid = u.id " +
				"JOIN service s ON b.serviceid = s.id " +
				"JOIN category c ON b.categoryid = c.id " +
				"WHERE b.id = ?";

		try (
			Connection connection = DBConnection.getConnection();
			PreparedStatement statement = connection.prepareStatement(sql)
		) {

			statement.setInt(1, bookingId);

			try (ResultSet rs = statement.executeQuery()) {

				if (rs.next()) {
					booking = mapBooking(rs);
				}
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return booking;
	}

	/*
	 * Update editable booking details.
	 *
	 * Customer, service and category relationships are not changed here.
	 */
	public boolean updateBookingByAdmin(
			Booking booking) {

		String sql =
				"UPDATE bookings SET " +
				"booking_date = ?, " +
				"booking_time = ?, " +
				"duration = ?, " +
				"service_address = ?, " +
				"special_request = ?, " +
				"status = ?, " +
				"total_price = ?, " +
				"cleaner_id = ? " +
				"WHERE id = ?";

		try (
			Connection connection = DBConnection.getConnection();
			PreparedStatement statement = connection.prepareStatement(sql)
		) {

			statement.setDate(
					1,
					java.sql.Date.valueOf(
							booking.getDate()));

			statement.setTime(
					2,
					java.sql.Time.valueOf(
							normaliseTime(
									booking.getTime())));

			statement.setInt(
					3,
					booking.getDuration());

			statement.setString(
					4,
					booking.getServiceAddress());

			statement.setString(
					5,
					booking.getSpecialRequest());

			statement.setString(
					6,
					booking.getStatus());

			statement.setDouble(
					7,
					booking.getTotalPrice());

			if (booking.getCleanerId() == null) {

				statement.setNull(
						8,
						java.sql.Types.INTEGER);

			} else {

				statement.setInt(
						8,
						booking.getCleanerId());
			}

			statement.setInt(
					9,
					booking.getId());

			return statement.executeUpdate() > 0;

		} catch (
				SQLException |
				IllegalArgumentException e) {

			e.printStackTrace();
			return false;
		}
	}

	public int retrieveBookingNum() {

		int count = 0;

		String sql =
				"SELECT COUNT(id) AS bookings " +
				"FROM bookings";

		try (
			Connection connection = DBConnection.getConnection();
			PreparedStatement statement = connection.prepareStatement(sql);
			ResultSet resultSet = statement.executeQuery()
		) {

			if (resultSet.next()) {

				count =
						resultSet.getInt(
								"bookings");
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return count;
	}

	private Booking mapBooking(
			ResultSet rs)
			throws SQLException {

		Booking booking =
				new Booking();

		booking.setId(
				rs.getInt("id"));

		booking.setUserId(
				rs.getInt("userid"));

		booking.setServiceId(
				rs.getInt("serviceid"));

		booking.setCategoryId(
				rs.getInt("categoryid"));

		booking.setCustomerName(
				rs.getString("customer_name"));

		booking.setCustomerEmail(
				rs.getString("customer_email"));

		booking.setCustomerPhone(
				rs.getString("customer_phone"));

		booking.setServiceName(
				rs.getString("service_name"));

		booking.setCategoryName(
				rs.getString("category_name"));

		booking.setSpecialRequest(
				rs.getString("special_request"));

		booking.setDuration(
				rs.getInt("duration"));

		booking.setServiceAddress(
				rs.getString("service_address"));

		booking.setDate(
				rs.getString("booking_date"));

		booking.setTime(
				rs.getString("booking_time"));

		booking.setStatus(
				rs.getString("status"));

		booking.setTotalPrice(
				rs.getDouble("total_price"));

		int cleanerId =
				rs.getInt("cleaner_id");

		if (rs.wasNull()) {

			booking.setCleanerId(null);

		} else {

			booking.setCleanerId(
					cleanerId);
		}

		return booking;
	}

	private String normaliseTime(
			String time) {

		if (time == null
				|| time.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Booking time is required.");
		}

		String cleanedTime =
				time.trim();

		if (cleanedTime.length() == 5) {

			return cleanedTime + ":00";
		}

		return cleanedTime;
	}
}