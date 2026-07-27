/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;

import com.cleaningService.dao.UserDAO;
import com.cleaningService.util.PasswordResetEmailService;
import com.cleaningService.util.PasswordResetTokenUtil;

import jakarta.mail.MessagingException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ForgotPasswordServlet")
public class ForgotPasswordServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	/*
	 * Reset links expire after 30 minutes.
	 */
	private static final int RESET_TOKEN_VALID_MINUTES = 30;

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");

		String email =
				request.getParameter("email");

		/*
		 * Validate the submitted email.
		 */
		if (email == null
				|| email.trim().isEmpty()) {

			request.setAttribute(
					"forgotPasswordError",
					"Please enter your email address.");

			request.getRequestDispatcher(
					"/jsp/forgotPassword.jsp")
					.forward(
							request,
							response);

			return;
		}

		String normalisedEmail =
				email.trim();

		UserDAO userDAO =
				new UserDAO();

		/*
		 * Always show the same message whether the email
		 * exists or not.
		 *
		 * This prevents other people from checking which
		 * email addresses are registered in the system.
		 */
		String genericMessage =
				"If an account exists for that email, "
				+ "a password reset link has been sent.";

		boolean emailExists =
				userDAO.userEmailExists(
						normalisedEmail);

		System.out.println(
				"========================================");

		System.out.println(
				"PASSWORD RESET REQUEST");

		System.out.println(
				"Requested email: "
				+ normalisedEmail);

		System.out.println(
				"Email exists in database: "
				+ emailExists);

		if (emailExists) {

			/*
			 * Generate a secure random token.
			 */
			String rawToken =
					PasswordResetTokenUtil
						.generateToken();

			/*
			 * Store only the hash in the database.
			 * The raw token is sent to the user by email.
			 */
			String tokenHash =
					PasswordResetTokenUtil
						.hashToken(
								rawToken);

			Timestamp expiryTime =
					Timestamp.valueOf(
							LocalDateTime
								.now()
								.plusMinutes(
										RESET_TOKEN_VALID_MINUTES));

			boolean tokenSaved =
					userDAO.savePasswordResetToken(
							normalisedEmail,
							tokenHash,
							expiryTime);

			System.out.println(
					"Reset token saved: "
					+ tokenSaved);

			System.out.println(
					"Reset token expiry: "
					+ expiryTime);

			if (tokenSaved) {

				String resetUrl =
						buildResetUrl(
								request,
								rawToken);

				System.out.println(
						"Generated reset URL: "
						+ resetUrl);

				try {
					PasswordResetEmailService
						.sendResetEmail(
								normalisedEmail,
								resetUrl);

					System.out.println(
							"PASSWORD RESET EMAIL SENT SUCCESSFULLY");

					System.out.println(
							"Recipient: "
							+ normalisedEmail);

				} catch (MessagingException
						| IllegalStateException
						| IllegalArgumentException e) {

					System.err.println(
							"PASSWORD RESET EMAIL FAILED");

					System.err.println(
							"Error type: "
							+ e.getClass().getName());

					System.err.println(
							"Error message: "
							+ e.getMessage());

					e.printStackTrace();

					/*
					 * Since the email was not delivered,
					 * remove the unusable token.
					 */
					boolean tokenCleared =
							userDAO.clearPasswordResetToken(
									normalisedEmail);

					System.err.println(
							"Reset token cleared after failure: "
							+ tokenCleared);
				}

			} else {

				System.err.println(
						"Unable to save the password reset token.");
			}
		}

		System.out.println(
				"========================================");

		/*
		 * Show a general success message.
		 *
		 * Do not reveal whether the email exists.
		 */
		HttpSession session =
				request.getSession();

		session.setAttribute(
				"forgotPasswordSuccess",
				genericMessage);

		response.sendRedirect(
				request.getContextPath()
				+ "/jsp/forgotPassword.jsp");
	}

	/**
	 * Creates the full reset-password URL.
	 *
	 * Example:
	 *
	 * http://localhost:8080/jad/jsp/resetPassword.jsp?token=...
	 */
	private String buildResetUrl(
			HttpServletRequest request,
			String rawToken) {

		StringBuilder url =
				new StringBuilder();

		url.append(
				request.getScheme());

		url.append("://");

		url.append(
				request.getServerName());

		int port =
				request.getServerPort();

		boolean defaultHttp =
				"http".equalsIgnoreCase(
						request.getScheme())
				&& port == 80;

		boolean defaultHttps =
				"https".equalsIgnoreCase(
						request.getScheme())
				&& port == 443;

		if (!defaultHttp
				&& !defaultHttps) {

			url.append(":");
			url.append(port);
		}

		url.append(
				request.getContextPath());

		url.append(
				"/jsp/resetPassword.jsp?token=");

		url.append(
				URLEncoder.encode(
						rawToken,
						StandardCharsets.UTF_8));

		return url.toString();
	}
}