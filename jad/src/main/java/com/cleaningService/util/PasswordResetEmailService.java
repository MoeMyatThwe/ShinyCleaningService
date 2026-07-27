/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name:Moe Myat Thwe
 * Admin No.:P2340362
 */

package com.cleaningService.util;

import java.io.UnsupportedEncodingException;

import java.util.Properties;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;

import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

public final class PasswordResetEmailService {

	private PasswordResetEmailService() {

	}

	public static void sendResetEmail(
			String recipientEmail,
			String resetUrl)
			throws MessagingException {

		validateConfiguration();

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

		try {
			message.setFrom(
					new InternetAddress(
							Config.MAIL_USERNAME,
							Config.MAIL_FROM_NAME));

		} catch (UnsupportedEncodingException e) {

			throw new MessagingException(
					"Unable to encode the sender name.",
					e);
		}

		message.setRecipient(
				Message.RecipientType.TO,
				new InternetAddress(
						recipientEmail));

		message.setSubject(
				"Reset your Shiny password",
				"UTF-8");

		message.setContent(
				buildEmailContent(
						resetUrl),
				"text/html; charset=UTF-8");

		Transport.send(
				message);
	}

	private static String buildEmailContent(
			String resetUrl) {

		String safeResetUrl =
				escapeHtml(
						resetUrl);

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
				+ "max-width:620px;"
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
				+ "margin:0;"
				+ "font-size:25px;"
				+ "\">Reset Your Password</h1>"

				+ "</div>"

				+ "<div style=\"padding:28px;\">"

				+ "<p style=\""
				+ "margin:0 0 16px;"
				+ "line-height:1.6;"
				+ "\">We received a request to reset the password "
				+ "for your Shiny account.</p>"

				+ "<p style=\""
				+ "margin:0 0 22px;"
				+ "line-height:1.6;"
				+ "\">Use the button below to create a new password. "
				+ "This link expires in 30 minutes.</p>"

				+ "<div style=\""
				+ "margin:26px 0;"
				+ "text-align:center;"
				+ "\">"

				+ "<a href=\""
				+ safeResetUrl
				+ "\" style=\""
				+ "display:inline-block;"
				+ "padding:13px 24px;"
				+ "color:#ffffff;"
				+ "background:#674636;"
				+ "border-radius:7px;"
				+ "font-weight:bold;"
				+ "text-decoration:none;"
				+ "\">Reset Password</a>"

				+ "</div>"

				+ "<p style=\""
				+ "margin:0 0 10px;"
				+ "color:#666;"
				+ "font-size:14px;"
				+ "line-height:1.6;"
				+ "\">If the button does not work, copy and paste "
				+ "this address into your browser:</p>"

				+ "<p style=\""
				+ "margin:0;"
				+ "padding:12px;"
				+ "background:#fffaf0;"
				+ "border:1px solid #e5d8ca;"
				+ "border-radius:7px;"
				+ "font-size:12px;"
				+ "overflow-wrap:anywhere;"
				+ "\">"
				+ safeResetUrl
				+ "</p>"

				+ "<p style=\""
				+ "margin:24px 0 0;"
				+ "color:#777;"
				+ "font-size:13px;"
				+ "line-height:1.6;"
				+ "\">If you did not request a password reset, "
				+ "you can safely ignore this email.</p>"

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

	private static void validateConfiguration() {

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
}