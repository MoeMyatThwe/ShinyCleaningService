/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.servlet;

import java.io.IOException;

import java.math.BigDecimal;
import java.math.RoundingMode;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import com.cleaningService.util.DBConnection;
import com.cleaningService.util.StripeConfig;

import com.stripe.exception.StripeException;
import com.stripe.model.checkout.Session;
import com.stripe.param.checkout.SessionCreateParams;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CreateStripeCheckoutSessionServlet")
public class CreateStripeCheckoutSessionServlet
		extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(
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

		@SuppressWarnings("unchecked")
		List<Map<String, Object>> cart =
				(List<Map<String, Object>>)
				httpSession.getAttribute("cart");

		if (cart == null || cart.isEmpty()) {

			redirectToCartWithError(
					request,
					response,
					"Your cart is empty.");

			return;
		}

		String[] selectedValues =
				request.getParameterValues(
						"selectedItems");

		if (selectedValues == null
				|| selectedValues.length == 0) {

			redirectToCartWithError(
					request,
					response,
					"Please select at least one service before payment.");

			return;
		}

		List<Integer> selectedIndexes =
				new ArrayList<>();

		SessionCreateParams.Builder checkoutBuilder =
				SessionCreateParams.builder()
					.setMode(
							SessionCreateParams.Mode.PAYMENT)
					.setClientReferenceId(
							String.valueOf(userId));

		try {
			for (String selectedValue
					: selectedValues) {

				int cartIndex =
						Integer.parseInt(
								selectedValue);

				if (cartIndex < 0
						|| cartIndex >= cart.size()) {

					throw new IllegalArgumentException(
							"An invalid cart item was selected.");
				}

				Map<String, Object> cartItem =
						cart.get(cartIndex);

				int serviceId =
						getRequiredInteger(
								cartItem,
								"serviceId");

				int duration =
						getRequiredInteger(
								cartItem,
								"duration");

				if (duration < 1) {

					throw new IllegalArgumentException(
							"Service duration must be at least one hour.");
				}

				ServicePaymentDetails service =
						retrieveServiceDetails(
								serviceId);

				if (service == null) {

					throw new IllegalArgumentException(
							"One selected service no longer exists.");
				}

				/*
				 * Stripe requires the smallest currency unit.
				 *
				 * SGD 20.00 becomes 2000 cents.
				 */
				long priceInCents =
						BigDecimal
							.valueOf(service.price)
							.multiply(
									BigDecimal.valueOf(100))
							.setScale(
									0,
									RoundingMode.HALF_UP)
							.longValueExact();

				SessionCreateParams.LineItem.PriceData.ProductData
						productData =
							SessionCreateParams.LineItem
								.PriceData
								.ProductData
								.builder()
								.setName(service.name)
								.setDescription(
										duration
										+ " hour(s) cleaning service")
								.build();

				SessionCreateParams.LineItem.PriceData
						priceData =
							SessionCreateParams.LineItem
								.PriceData
								.builder()
								.setCurrency("sgd")
								.setUnitAmount(
										priceInCents)
								.setProductData(
										productData)
								.build();

				SessionCreateParams.LineItem lineItem =
						SessionCreateParams.LineItem
							.builder()
							.setQuantity(
									(long) duration)
							.setPriceData(
									priceData)
							.build();

				checkoutBuilder.addLineItem(
						lineItem);

				selectedIndexes.add(
						cartIndex);
			}

			String applicationBaseUrl =
					buildApplicationBaseUrl(
							request);

			/*
			 * Stripe replaces this literal placeholder
			 * with the real Checkout Session ID.
			 */
			checkoutBuilder.setSuccessUrl(
					applicationBaseUrl
					+ "/StripeCheckoutSuccessServlet"
					+ "?session_id={CHECKOUT_SESSION_ID}");

			checkoutBuilder.setCancelUrl(
					applicationBaseUrl
					+ "/jsp/stripeCheckoutCancelled.jsp");

			StripeConfig.initialize();

			Session stripeSession =
					Session.create(
							checkoutBuilder.build());

			/*
			 * Save pending payment information only.
			 *
			 * The cart is not removed and no booking is created here.
			 */
			httpSession.setAttribute(
					"stripeSelectedCartIndexes",
					selectedIndexes);

			httpSession.setAttribute(
					"pendingStripeSessionId",
					stripeSession.getId());

			response.sendRedirect(
					stripeSession.getUrl());

		} catch (NumberFormatException e) {

			redirectToCartWithError(
					request,
					response,
					"One selected cart item is invalid.");

		} catch (IllegalArgumentException e) {

			redirectToCartWithError(
					request,
					response,
					e.getMessage());

		} catch (SQLException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					"Unable to retrieve the service price.");

		} catch (StripeException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					"Unable to start Stripe Checkout.");

		} catch (IllegalStateException e) {

			e.printStackTrace();

			redirectToCartWithError(
					request,
					response,
					"Stripe is not configured correctly.");
		}
	}

	private ServicePaymentDetails retrieveServiceDetails(
			int serviceId)
			throws SQLException {

		String sql =
				"SELECT name, price " +
				"FROM service " +
				"WHERE id = ?";

		try (
			Connection connection =
					DBConnection.getConnection();

			PreparedStatement statement =
					connection.prepareStatement(sql)
		) {

			statement.setInt(
					1,
					serviceId);

			try (
				ResultSet resultSet =
						statement.executeQuery()
			) {

				if (resultSet.next()) {

					return new ServicePaymentDetails(
							resultSet.getString(
									"name"),
							resultSet.getDouble(
									"price"));
				}
			}
		}

		return null;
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

	private String buildApplicationBaseUrl(
			HttpServletRequest request) {

		StringBuilder url =
				new StringBuilder();

		url.append(
				request.getScheme());

		url.append("://");

		url.append(
				request.getServerName());

		int port =
				request.getServerPort();

		boolean standardHttp =
				"http".equalsIgnoreCase(
						request.getScheme())
				&& port == 80;

		boolean standardHttps =
				"https".equalsIgnoreCase(
						request.getScheme())
				&& port == 443;

		if (!standardHttp
				&& !standardHttps) {

			url.append(":");
			url.append(port);
		}

		url.append(
				request.getContextPath());

		return url.toString();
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

	private static final class
			ServicePaymentDetails {

		private final String name;
		private final double price;

		private ServicePaymentDetails(
				String name,
				double price) {

			this.name = name;
			this.price = price;
		}
	}
}