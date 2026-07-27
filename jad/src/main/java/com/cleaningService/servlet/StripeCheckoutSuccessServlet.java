/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

import com.cleaningService.util.DBConnection;
import com.cleaningService.util.StripeConfig;
import com.cleaningService.util.BookingConfirmationEmailService;

import com.stripe.exception.StripeException;
import com.stripe.model.checkout.Session;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.mail.MessagingException;
import java.io.UnsupportedEncodingException;

@WebServlet("/StripeCheckoutSuccessServlet")
public class StripeCheckoutSuccessServlet
		extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession httpSession =
				request.getSession(false);

		if (httpSession == null
				|| httpSession.getAttribute("userId") == null) {

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/login.jsp");

			return;
		}

		Integer userId =
				(Integer) httpSession.getAttribute(
						"userId");

		String stripeSessionId =
				request.getParameter(
						"session_id");

		if (stripeSessionId == null
				|| stripeSessionId.trim().isEmpty()) {

			redirectToCartWithError(
					request,
					response,
					"Stripe payment information is missing.");

			return;
		}

		String pendingStripeSessionId =
				(String) httpSession.getAttribute(
						"pendingStripeSessionId");

		if (pendingStripeSessionId == null
				|| !pendingStripeSessionId.equals(
						stripeSessionId)) {

			redirectToCartWithError(
					request,
					response,
					"This payment does not match your cart.");

			return;
		}

		@SuppressWarnings("unchecked")
		List<Map<String, Object>> cart =
				(List<Map<String, Object>>)
				httpSession.getAttribute("cart");

		@SuppressWarnings("unchecked")
		List<Integer> selectedIndexes =
				(List<Integer>)
				httpSession.getAttribute(
						"stripeSelectedCartIndexes");

		if (cart == null
				|| selectedIndexes == null
				|| selectedIndexes.isEmpty()) {

			redirectToCartWithError(
					request,
					response,
					"Your pending cart information was not found.");

			return;
		}

		try {
			StripeConfig.initialize();

			Session stripeSession =
					Session.retrieve(
							stripeSessionId);

			/*
			 * No booking is created unless Stripe confirms "paid".
			 */
			if (!"paid".equalsIgnoreCase(
					stripeSession.getPaymentStatus())) {

				redirectToCartWithError(
						request,
						response,
						"Payment was not completed. "
						+ "Your services remain in the cart.");

				return;
			}

			if (!String.valueOf(userId).equals(
					stripeSession.getClientReferenceId())) {

				redirectToCartWithError(
						request,
						response,
						"This payment does not belong to your account.");

				return;
			}

			/*
			 * Prevent duplicate booking rows if the browser
			 * tries to process the same successful Session again.
			 */
			if (!bookingAlreadyCreated(
					stripeSessionId)) {

				createPaidBookings(
						userId,
						stripeSessionId,
						cart,
						selectedIndexes);
			}

			/*
			 * The payment and booking are already successful.
			 *
			 * Email failure must not remove or roll back
			 * the paid booking.
			 */
			boolean confirmationEmailSent = false;

			try {

				confirmationEmailSent =
						BookingConfirmationEmailService
							.sendForStripeSession(
									stripeSessionId);

			} catch (MessagingException
					| UnsupportedEncodingException
					| SQLException
					| IllegalStateException e) {

				e.printStackTrace();
			}

			/*
			 * Only now, after payment and booking insertion,
			 * remove the purchased items.
			 */
			removePaidItemsFromCart(
					cart,
					selectedIndexes);

			if (cart.isEmpty()) {

				httpSession.removeAttribute(
						"cart");

			} else {

				httpSession.setAttribute(
						"cart",
						cart);
			}

			httpSession.removeAttribute(
					"stripeSelectedCartIndexes");

			httpSession.removeAttribute(
					"pendingStripeSessionId");

			String successMessage =
					"Payment was successful and your booking was confirmed.";

			if (confirmationEmailSent) {

				successMessage +=
						" A confirmation email was sent to your registered email address.";

			} else {

				successMessage +=
						" Your booking is confirmed, but the confirmation email "
						+ "could not be sent at this time.";
			}

			httpSession.setAttribute(
					"checkoutSuccessMessage",
					successMessage);
			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/serviceHistory.jsp");

		} catch (StripeException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					"Unable to verify the Stripe payment. "
					+ "Your cart has not been changed.");

		} catch (SQLException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					"Payment was confirmed, but the booking "
					+ "could not be saved. Please contact support.");

		} catch (IllegalArgumentException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					e.getMessage());
		}
	}

	private boolean bookingAlreadyCreated(
			String stripeSessionId)
			throws SQLException {

		String sql =
				"SELECT id " +
				"FROM bookings " +
				"WHERE stripe_session_id = ? " +
				"LIMIT 1";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					stripeSessionId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				return resultSet.next();
			}
		}
	}

	private void createPaidBookings(
			int userId,
			String stripeSessionId,
			List<Map<String, Object>> cart,
			List<Integer> selectedIndexes)
			throws SQLException {

		String serviceSql =
				"SELECT category_id, price " +
				"FROM service " +
				"WHERE id = ?";

		String bookingSql =
				"INSERT INTO bookings (" +
				"userid, " +
				"categoryid, " +
				"serviceid, " +
				"booking_date, " +
				"booking_time, " +
				"duration, " +
				"service_address, " +
				"special_request, " +
				"status, " +
				"total_price, " +
				"stripe_session_id, " +
				"payment_status, " +
				"created" +
				") VALUES (" +
				"?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, " +
				"CURRENT_TIMESTAMP)";

		try (
			Connection connection =
					DBConnection.getConnection()
		) {

			connection.setAutoCommit(false);

			try (
				PreparedStatement serviceStatement =
						connection.prepareStatement(
								serviceSql);

				PreparedStatement bookingStatement =
						connection.prepareStatement(
								bookingSql)
			) {

				for (Integer selectedIndex
						: selectedIndexes) {

					if (selectedIndex == null
							|| selectedIndex < 0
							|| selectedIndex >= cart.size()) {

						throw new SQLException(
								"An invalid cart item was selected.");
					}

					Map<String, Object> item =
							cart.get(selectedIndex);

					int serviceId =
							getRequiredInteger(
									item,
									"serviceId");

					int duration =
							getRequiredInteger(
									item,
									"duration");

					String bookingDate =
							getRequiredString(
									item,
									"date");

					String bookingTime =
							getRequiredString(
									item,
									"time");

					String serviceAddress =
							getRequiredString(
									item,
									"serviceAddress");

					String specialRequest =
							getOptionalString(
									item,
									"specialRequest",
									"NA");

					serviceStatement.setInt(
							1,
							serviceId);

					try (
						ResultSet serviceResult =
								serviceStatement.executeQuery()
					) {

						if (!serviceResult.next()) {

							throw new SQLException(
									"The selected service does not exist.");
						}

						int categoryId =
								serviceResult.getInt(
										"category_id");

						double hourlyPrice =
								serviceResult.getDouble(
										"price");

						double totalPrice =
								hourlyPrice * duration;

						java.sql.Date sqlDate =
								java.sql.Date.valueOf(
										bookingDate);

						String normalisedTime =
								bookingTime;

						if (normalisedTime.length() == 5) {

							normalisedTime += ":00";
						}

						java.sql.Time sqlTime =
								java.sql.Time.valueOf(
										normalisedTime);

						bookingStatement.setInt(
								1,
								userId);

						bookingStatement.setInt(
								2,
								categoryId);

						bookingStatement.setInt(
								3,
								serviceId);

						bookingStatement.setDate(
								4,
								sqlDate);

						bookingStatement.setTime(
								5,
								sqlTime);

						bookingStatement.setInt(
								6,
								duration);

						bookingStatement.setString(
								7,
								serviceAddress);

						bookingStatement.setString(
								8,
								specialRequest);

						bookingStatement.setString(
								9,
								"Pending");

						bookingStatement.setDouble(
								10,
								totalPrice);

						bookingStatement.setString(
								11,
								stripeSessionId);

						bookingStatement.setString(
								12,
								"Paid");

						bookingStatement.addBatch();
					}
				}

				bookingStatement.executeBatch();

				connection.commit();

			} catch (Exception e) {

				connection.rollback();

				throw new SQLException(
						"Unable to create the paid booking.",
						e);

			} finally {

				connection.setAutoCommit(true);
			}
		}
	}

	private void removePaidItemsFromCart(
			List<Map<String, Object>> cart,
			List<Integer> selectedIndexes) {

		List<Integer> descendingIndexes =
				new ArrayList<>(
						selectedIndexes);

		descendingIndexes.sort(
				Comparator.reverseOrder());

		for (Integer index
				: descendingIndexes) {

			if (index != null
					&& index >= 0
					&& index < cart.size()) {

				cart.remove(
						index.intValue());
			}
		}
	}

	private int getRequiredInteger(
			Map<String, Object> item,
			String key) {

		Object value =
				item.get(key);

		if (value == null) {

			throw new IllegalArgumentException(
					"Missing cart value: "
					+ key);
		}

		try {
			return Integer.parseInt(
					value.toString());

		} catch (NumberFormatException e) {

			throw new IllegalArgumentException(
					"Invalid cart value: "
					+ key);
		}
	}

	private String getRequiredString(
			Map<String, Object> item,
			String key) {

		Object value =
				item.get(key);

		if (value == null
				|| value.toString().trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Missing cart value: "
					+ key);
		}

		return value.toString().trim();
	}

	private String getOptionalString(
			Map<String, Object> item,
			String key,
			String defaultValue) {

		Object value =
				item.get(key);

		if (value == null
				|| value.toString().trim().isEmpty()) {

			return defaultValue;
		}

		return value.toString().trim();
	}

	private void redirectToCartWithError(
			HttpServletRequest request,
			HttpServletResponse response,
			String message)
			throws IOException {

		HttpSession session =
				request.getSession();

		session.setAttribute(
				"stripeCheckoutError",
				message);

		response.sendRedirect(
				request.getContextPath()
					+ "/jsp/cart.jsp");
	}
}