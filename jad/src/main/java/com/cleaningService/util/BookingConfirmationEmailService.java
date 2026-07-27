/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;
import java.util.Properties;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import java.io.UnsupportedEncodingException;

import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

public final class BookingConfirmationEmailService {

	private BookingConfirmationEmailService() {

	}

	public static boolean sendForStripeSession(
			String stripeSessionId)
			throws SQLException,
			MessagingException,
			UnsupportedEncodingException {

		if (stripeSessionId == null
				|| stripeSessionId.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Stripe Session ID is required.");
		}

		ConfirmationData confirmationData =
				retrieveConfirmationData(
						stripeSessionId.trim());

		if (confirmationData == null
				|| confirmationData.items.isEmpty()) {

			throw new SQLException(
					"No paid bookings were found for the Stripe payment.");
		}

		/*
		 * Do not send the same confirmation twice.
		 */
		if (confirmationData.emailAlreadySent) {

			return false;
		}

		sendEmail(
				confirmationData,
				stripeSessionId.trim());

		markEmailAsSent(
				stripeSessionId.trim());

		return true;
	}

	private static ConfirmationData retrieveConfirmationData(
			String stripeSessionId)
			throws SQLException {

		String sql =
				"SELECT " +
				"b.id AS booking_id, " +
				"b.booking_date, " +
				"b.booking_time, " +
				"b.duration, " +
				"b.service_address, " +
				"b.special_request, " +
				"b.total_price, " +
				"b.payment_status, " +
				"b.confirmation_email_sent, " +
				"u.name AS customer_name, " +
				"u.email AS customer_email, " +
				"s.name AS service_name " +
				"FROM bookings b " +
				"JOIN users u " +
				"ON b.userid = u.id " +
				"JOIN service s " +
				"ON b.serviceid = s.id " +
				"WHERE b.stripe_session_id = ? " +
				"AND b.payment_status = 'Paid' " +
				"ORDER BY b.id";

		ConfirmationData data = null;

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

				while (resultSet.next()) {

					if (data == null) {

						data =
								new ConfirmationData();

						data.customerName =
								resultSet.getString(
										"customer_name");

						data.customerEmail =
								resultSet.getString(
										"customer_email");
					}

					if (resultSet.getBoolean(
							"confirmation_email_sent")) {

						data.emailAlreadySent = true;
					}

					BookingEmailItem item =
							new BookingEmailItem();

					item.bookingId =
							resultSet.getInt(
									"booking_id");

					item.serviceName =
							resultSet.getString(
									"service_name");

					item.bookingDate =
							resultSet.getString(
									"booking_date");

					item.bookingTime =
							formatTime(
									resultSet.getString(
											"booking_time"));

					item.duration =
							resultSet.getInt(
									"duration");

					item.serviceAddress =
							resultSet.getString(
									"service_address");

					item.specialRequest =
							resultSet.getString(
									"special_request");

					item.totalPrice =
							resultSet.getDouble(
									"total_price");

					data.totalPayment +=
							item.totalPrice;

					data.items.add(item);
				}
			}
		}

		return data;
	}

	private static void sendEmail(
			ConfirmationData data,
			String stripeSessionId)
			throws MessagingException,
			UnsupportedEncodingException {

		validateMailConfiguration();

		Properties properties =
				new Properties();

		properties.put(
				"mail.smtp.auth",
				"true");

		properties.put(
				"mail.smtp.starttls.enable",
				"true");

		properties.put(
				"mail.smtp.starttls.required",
				"true");

		properties.put(
				"mail.smtp.host",
				"smtp.gmail.com");

		properties.put(
				"mail.smtp.port",
				"587");

		properties.put(
				"mail.smtp.connectiontimeout",
				"10000");

		properties.put(
				"mail.smtp.timeout",
				"10000");

		properties.put(
				"mail.smtp.writetimeout",
				"10000");

		Session mailSession =
				Session.getInstance(
						properties,
						new Authenticator() {

							@Override
							protected PasswordAuthentication
									getPasswordAuthentication() {

								return new PasswordAuthentication(
										Config.MAIL_USERNAME,
										Config.MAIL_APP_PASSWORD);
							}
						});

		MimeMessage message =
				new MimeMessage(
						mailSession);

		message.setFrom(
				new InternetAddress(
						Config.MAIL_USERNAME,
						Config.MAIL_FROM_NAME));

		message.setRecipient(
				Message.RecipientType.TO,
				new InternetAddress(
						data.customerEmail));

		message.setSubject(
				"Booking and payment confirmed | Shiny",
				"UTF-8");

		message.setContent(
				buildHtmlEmail(
						data,
						stripeSessionId),
				"text/html; charset=UTF-8");

		Transport.send(message);
	}

	private static String buildHtmlEmail(
			ConfirmationData data,
			String stripeSessionId) {

		StringBuilder bookingRows =
				new StringBuilder();

		for (BookingEmailItem item
				: data.items) {

			bookingRows.append(
					"<div style=\""
					+ "margin-bottom:16px;"
					+ "padding:16px;"
					+ "background:#fffaf0;"
					+ "border:1px solid #e5d8ca;"
					+ "border-radius:8px;"
					+ "\">");

			bookingRows.append(
					"<h3 style=\""
					+ "margin:0 0 10px;"
					+ "color:#674636;"
					+ "font-size:17px;"
					+ "\">"
					+ escapeHtml(item.serviceName)
					+ "</h3>");

			bookingRows.append(
					createDetailRow(
							"Booking ID",
							"#" + item.bookingId));

			bookingRows.append(
					createDetailRow(
							"Date",
							item.bookingDate));

			bookingRows.append(
					createDetailRow(
							"Time",
							item.bookingTime));

			bookingRows.append(
					createDetailRow(
							"Duration",
							item.duration
							+ " hour(s)"));

			bookingRows.append(
					createDetailRow(
							"Address",
							item.serviceAddress));

			bookingRows.append(
					createDetailRow(
							"Special Request",
							normaliseSpecialRequest(
									item.specialRequest)));

			bookingRows.append(
					createDetailRow(
							"Amount Paid",
							"SGD "
							+ String.format(
									"%.2f",
									item.totalPrice)));

			bookingRows.append(
					"</div>");
		}

		return "<!DOCTYPE html>"
				+ "<html>"
				+ "<body style=\""
				+ "margin:0;"
				+ "padding:24px;"
				+ "background:#fff8e1;"
				+ "font-family:Arial,sans-serif;"
				+ "color:#333;"
				+ "\">"

				+ "<div style=\""
				+ "max-width:650px;"
				+ "margin:0 auto;"
				+ "background:#ffffff;"
				+ "border:1px solid #dfd1c4;"
				+ "border-radius:12px;"
				+ "overflow:hidden;"
				+ "\">"

				+ "<div style=\""
				+ "padding:24px;"
				+ "background:#674636;"
				+ "color:#ffffff;"
				+ "text-align:center;"
				+ "\">"

				+ "<h1 style=\""
				+ "margin:0 0 8px;"
				+ "font-size:25px;"
				+ "\">Payment Successful</h1>"

				+ "<p style=\""
				+ "margin:0;"
				+ "font-size:15px;"
				+ "\">Your Shiny booking is confirmed.</p>"

				+ "</div>"

				+ "<div style=\"padding:26px;\">"

				+ "<p style=\""
				+ "margin:0 0 18px;"
				+ "line-height:1.6;"
				+ "\">Dear "
				+ escapeHtml(data.customerName)
				+ ",</p>"

				+ "<p style=\""
				+ "margin:0 0 22px;"
				+ "line-height:1.6;"
				+ "\">Thank you for choosing Shiny Home Services. "
				+ "Your payment was successful and the following "
				+ "booking details have been confirmed.</p>"

				+ bookingRows

				+ "<div style=\""
				+ "margin-top:20px;"
				+ "padding:17px;"
				+ "background:#f3e8d8;"
				+ "border-radius:8px;"
				+ "\">"

				+ "<p style=\""
				+ "margin:0 0 8px;"
				+ "color:#674636;"
				+ "font-weight:bold;"
				+ "\">Total Payment</p>"

				+ "<p style=\""
				+ "margin:0;"
				+ "color:#674636;"
				+ "font-size:22px;"
				+ "font-weight:bold;"
				+ "\">SGD "
				+ String.format(
						"%.2f",
						data.totalPayment)
				+ "</p>"

				+ "</div>"

				+ "<p style=\""
				+ "margin:22px 0 4px;"
				+ "color:#777;"
				+ "font-size:12px;"
				+ "line-height:1.5;"
				+ "\">Payment reference: "
				+ escapeHtml(stripeSessionId)
				+ "</p>"

				+ "<p style=\""
				+ "margin:22px 0 0;"
				+ "line-height:1.6;"
				+ "\">Regards,<br>"
				+ "<strong style=\"color:#674636;\">"
				+ "Shiny Home Services"
				+ "</strong></p>"

				+ "</div>"
				+ "</div>"
				+ "</body>"
				+ "</html>";
	}

	private static String createDetailRow(
			String label,
			String value) {

		return "<p style=\""
				+ "margin:6px 0;"
				+ "font-size:14px;"
				+ "line-height:1.5;"
				+ "\">"
				+ "<strong style=\"color:#674636;\">"
				+ escapeHtml(label)
				+ ":</strong> "
				+ escapeHtml(
						value == null
								? ""
								: value)
				+ "</p>";
	}

	private static void markEmailAsSent(
			String stripeSessionId)
			throws SQLException {

		String sql =
				"UPDATE bookings " +
				"SET confirmation_email_sent = TRUE, " +
				"confirmation_email_sent_at = CURRENT_TIMESTAMP " +
				"WHERE stripe_session_id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setString(
					1,
					stripeSessionId);

			statement.executeUpdate();
		}
	}

	private static void validateMailConfiguration() {

		if (Config.MAIL_USERNAME == null
				|| Config.MAIL_USERNAME
						.trim()
						.isEmpty()) {

			throw new IllegalStateException(
					"MAIL_USERNAME is not configured.");
		}

		if (Config.MAIL_APP_PASSWORD == null
				|| Config.MAIL_APP_PASSWORD
						.trim()
						.isEmpty()) {

			throw new IllegalStateException(
					"MAIL_APP_PASSWORD is not configured.");
		}
	}

	private static String normaliseSpecialRequest(
			String specialRequest) {

		if (specialRequest == null
				|| specialRequest.trim().isEmpty()
				|| "NA".equalsIgnoreCase(
						specialRequest.trim())
				|| "NIL".equalsIgnoreCase(
						specialRequest.trim())) {

			return "None";
		}

		return specialRequest.trim();
	}

	private static String formatTime(
			String time) {

		if (time != null
				&& time.length() >= 5) {

			return time.substring(
					0,
					5);
		}

		return time;
	}

	private static String escapeHtml(
			String value) {

		if (value == null) {
			return "";
		}

		return value
				.replace("&", "&amp;")
				.replace("<", "&lt;")
				.replace(">", "&gt;")
				.replace("\"", "&quot;")
				.replace("'", "&#39;");
	}

	private static final class ConfirmationData {

		private String customerName;
		private String customerEmail;

		private double totalPayment;
		private boolean emailAlreadySent;

		private final List<BookingEmailItem> items =
				new ArrayList<>();
	}

	private static final class BookingEmailItem {

		private int bookingId;
		private String serviceName;

		private String bookingDate;
		private String bookingTime;

		private int duration;

		private String serviceAddress;
		private String specialRequest;

		private double totalPrice;
	}
}