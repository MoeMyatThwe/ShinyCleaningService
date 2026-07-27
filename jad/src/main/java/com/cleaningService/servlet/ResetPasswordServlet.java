/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;

import com.cleaningService.dao.UserDAO;
import com.cleaningService.model.User;

import com.cleaningService.util.PasswordResetTokenUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ResetPasswordServlet")
public class ResetPasswordServlet
		extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		String rawToken =
				request.getParameter(
						"token");

		String newPassword =
				request.getParameter(
						"newPassword");

		String confirmPassword =
				request.getParameter(
						"confirmPassword");

		String pageError =
				validateInput(
						rawToken,
						newPassword,
						confirmPassword);

		User user = null;

		if (pageError == null) {

			String tokenHash =
					PasswordResetTokenUtil
						.hashToken(
								rawToken);

			UserDAO userDAO =
					new UserDAO();

			user =
					userDAO
						.retrieveUserByValidResetToken(
								tokenHash);

			if (user == null) {

				pageError =
						"This password reset link is invalid or has expired.";

			} else {

				boolean updated =
						userDAO.resetPassword(
								user.getId(),
								newPassword);

				if (updated) {

					HttpSession session =
							request.getSession();

					session.setAttribute(
							"passwordResetSuccess",
							"Your password was reset successfully. "
							+ "You can now log in with your new password.");

					response.sendRedirect(
							request.getContextPath()
							+ "/jsp/login.jsp");

					return;

				} else {

					pageError =
							"Your password could not be updated. "
							+ "Please try again.";
				}
			}
		}

		request.setAttribute(
				"resetPasswordError",
				pageError);

		request.setAttribute(
				"resetToken",
				rawToken);

		request
			.getRequestDispatcher(
					"/jsp/resetPassword.jsp")
			.forward(
					request,
					response);
	}

	private String validateInput(
			String rawToken,
			String newPassword,
			String confirmPassword) {

		if (rawToken == null
				|| rawToken.trim().isEmpty()) {

			return "The password reset token is missing.";
		}

		if (newPassword == null
				|| newPassword.isEmpty()) {

			return "Please enter a new password.";
		}

		if (newPassword.length() < 8) {

			return "Your new password must contain at least 8 characters.";
		}

		if (newPassword.length() > 72) {

			return "Your new password must not exceed 72 characters.";
		}

		if (confirmPassword == null
				|| confirmPassword.isEmpty()) {

			return "Please confirm your new password.";
		}

		if (!newPassword.equals(
				confirmPassword)) {

			return "The passwords do not match.";
		}

		return null;
	}
}