/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;

import com.cleaningService.dao.UserDAO;
import com.cleaningService.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/UpdateMemberServlet")
public class UpdateMemberServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");

		String userIdText =
				request.getParameter("userId");

		String name =
				request.getParameter("name");

		String email =
				request.getParameter("email");

		String phoneNumber =
				request.getParameter("phoneNumber");

		String address =
				request.getParameter("address");

		String postalCodeText =
				request.getParameter("postalCode");

		String roleIdText =
				request.getParameter("roleId");

		try {
			validateRequired(
					userIdText,
					"User ID is required."
			);

			validateRequired(
					name,
					"Name is required."
			);

			validateRequired(
					email,
					"Email is required."
			);

			validateRequired(
					postalCodeText,
					"Postal code is required."
			);

			validateRequired(
					roleIdText,
					"Role is required."
			);

			int userId =
					Integer.parseInt(
							userIdText
					);

			int postalCode =
					Integer.parseInt(
							postalCodeText
					);

			int roleId =
					Integer.parseInt(
							roleIdText
					);

			if (postalCode < 0) {
				throw new IllegalArgumentException(
						"Postal code cannot be negative."
				);
			}

			if (roleId != 1 && roleId != 2) {
				throw new IllegalArgumentException(
						"The selected role is invalid."
				);
			}

			User user =
					new User();

			user.setId(userId);

			user.setName(
					name.trim()
			);

			user.setEmail(
					email.trim()
			);

			user.setPhoneNum(
					phoneNumber == null
							|| phoneNumber.trim().isEmpty()
					? null
					: phoneNumber.trim()
			);

			user.setAddress(
					address == null
							|| address.trim().isEmpty()
					? null
					: address.trim()
			);

			user.setPostalCode(
					postalCode
			);

			user.setRoleId(
					roleId
			);

			UserDAO userDAO =
					new UserDAO();

			boolean updated =
					userDAO.updateUserByAdmin(
							user
					);

			if (!updated) {
				throw new ServletException(
						"User could not be updated."
				);
			}

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminRetrieveMember.jsp"
			);

		} catch (NumberFormatException e) {

			forwardWithError(
					request,
					response,
					userIdText,
					"User ID, postal code or role contains an invalid value."
			);

		} catch (IllegalArgumentException e) {

			forwardWithError(
					request,
					response,
					userIdText,
					e.getMessage()
			);

		} catch (Exception e) {

			e.printStackTrace();

			forwardWithError(
					request,
					response,
					userIdText,
					"An error occurred while updating the user."
			);
		}
	}

	private void validateRequired(
			String value,
			String errorMessage) {

		if (value == null
				|| value.trim().isEmpty()) {

			throw new IllegalArgumentException(
					errorMessage
			);
		}
	}

	private void forwardWithError(
			HttpServletRequest request,
			HttpServletResponse response,
			String userIdText,
			String errorMessage)
			throws ServletException, IOException {

		request.setAttribute(
				"errorMessage",
				errorMessage
		);

		String safeUserId =
				userIdText == null
				? ""
				: userIdText;

		request
			.getRequestDispatcher(
				"/jsp/adminUpdateMember.jsp?userId="
				+ safeUserId
			)
			.forward(
				request,
				response
			);
	}
}