/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CartCheckoutServlet")
public class CartCheckoutServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session =
				request.getSession(false);

		if (session == null
				|| session.getAttribute("userId") == null) {

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/login.jsp");

			return;
		}

		@SuppressWarnings("unchecked")
		List<Map<String, Object>> cart =
				(List<Map<String, Object>>)
				session.getAttribute("cart");

		if (cart == null || cart.isEmpty()) {

			session.setAttribute(
					"cartErrorMessage",
					"Your cart is already empty.");

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/cart.jsp");

			return;
		}

		String removeIndexText =
				request.getParameter("remove");

		if (removeIndexText == null
				|| removeIndexText.trim().isEmpty()) {

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/cart.jsp");

			return;
		}

		try {
			int removeIndex =
					Integer.parseInt(
							removeIndexText.trim());

			if (removeIndex < 0
					|| removeIndex >= cart.size()) {

				session.setAttribute(
						"cartErrorMessage",
						"The selected cart item could not be found.");

			} else {

				cart.remove(removeIndex);

				if (cart.isEmpty()) {

					session.removeAttribute("cart");

				} else {

					session.setAttribute(
							"cart",
							cart);
				}

				session.setAttribute(
						"cartSuccessMessage",
						"The service was removed from your cart.");
			}

		} catch (NumberFormatException e) {

			session.setAttribute(
					"cartErrorMessage",
					"The selected cart item is invalid.");
		}

		response.sendRedirect(
				request.getContextPath()
				+ "/jsp/cart.jsp");
	}
}