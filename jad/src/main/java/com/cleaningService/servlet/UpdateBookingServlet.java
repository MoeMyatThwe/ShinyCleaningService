package com.cleaningService.servlet;

import java.io.IOException;

import java.util.Set;

import com.cleaningService.dao.BookingDAO;
import com.cleaningService.model.Booking;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/UpdateBookingServlet")
public class UpdateBookingServlet
		extends HttpServlet {

	private static final long serialVersionUID = 1L;

	private static final Set<String>
			ALLOWED_STATUSES =
			Set.of(
				"Pending",
				"Confirmed",
				"In Progress",
				"Completed",
				"Cancelled"
			);

	@Override
	protected void doPost(
			HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding(
				"UTF-8");

		String bookingIdText =
				request.getParameter(
						"bookingId");

		String bookingDate =
				request.getParameter(
						"bookingDate");

		String bookingTime =
				request.getParameter(
						"bookingTime");

		String durationText =
				request.getParameter(
						"duration");

		String serviceAddress =
				request.getParameter(
						"serviceAddress");

		String specialRequest =
				request.getParameter(
						"specialRequest");

		String status =
				request.getParameter(
						"status");

		String totalPriceText =
				request.getParameter(
						"totalPrice");

		String cleanerIdText =
				request.getParameter(
						"cleanerId");

		try {
			validateRequired(
					bookingIdText,
					"Booking ID is missing.");

			validateRequired(
					bookingDate,
					"Booking date is required.");

			validateRequired(
					bookingTime,
					"Booking time is required.");

			validateRequired(
					durationText,
					"Duration is required.");

			validateRequired(
					serviceAddress,
					"Service address is required.");

			validateRequired(
					status,
					"Status is required.");

			validateRequired(
					totalPriceText,
					"Total price is required.");

			if (!ALLOWED_STATUSES.contains(
					status)) {

				throw new IllegalArgumentException(
						"The selected booking status is invalid.");
			}

			int bookingId =
					Integer.parseInt(
							bookingIdText);

			int duration =
					Integer.parseInt(
							durationText);

			double totalPrice =
					Double.parseDouble(
							totalPriceText);

			if (duration < 1) {

				throw new IllegalArgumentException(
						"Duration must be at least one hour.");
			}

			if (totalPrice < 0) {

				throw new IllegalArgumentException(
						"Total price cannot be negative.");
			}

			Integer cleanerId = null;

			if (cleanerIdText != null
					&& !cleanerIdText
							.trim()
							.isEmpty()) {

				cleanerId =
						Integer.parseInt(
								cleanerIdText);

				if (cleanerId < 1) {

					throw new IllegalArgumentException(
							"Cleaner ID must be a positive number.");
				}
			}

			Booking booking =
					new Booking();

			booking.setId(
					bookingId);

			booking.setDate(
					bookingDate);

			booking.setTime(
					bookingTime);

			booking.setDuration(
					duration);

			booking.setServiceAddress(
					serviceAddress.trim());

			booking.setSpecialRequest(
					specialRequest == null
							? ""
							: specialRequest.trim());

			booking.setStatus(
					status);

			booking.setTotalPrice(
					totalPrice);

			booking.setCleanerId(
					cleanerId);

			BookingDAO bookingDAO =
					new BookingDAO();

			boolean updated =
					bookingDAO.updateBookingByAdmin(
							booking);

			if (!updated) {

				throw new ServletException(
						"Booking could not be updated.");
			}

			request
				.getSession()
				.setAttribute(
						"bookingSuccessMessage",
						"Booking updated successfully.");

			response.sendRedirect(
					request.getContextPath()
					+ "/jsp/adminManageBooking.jsp");

		} catch (
				NumberFormatException e) {

			forwardWithError(
					request,
					response,
					"Booking ID, duration, price or cleaner ID contains an invalid value.");

		} catch (
				IllegalArgumentException e) {

			forwardWithError(
					request,
					response,
					e.getMessage());

		} catch (Exception e) {

			e.printStackTrace();

			forwardWithError(
					request,
					response,
					"An error occurred while updating the booking.");
		}
	}

	private void validateRequired(
			String value,
			String message) {

		if (value == null
				|| value.trim().isEmpty()) {

			throw new IllegalArgumentException(
					message);
		}
	}

	private void forwardWithError(
			HttpServletRequest request,
			HttpServletResponse response,
			String message)
			throws ServletException, IOException {

		request.setAttribute(
				"bookingErrorMessage",
				message);

		request
			.getRequestDispatcher(
					"/jsp/adminUpdateBooking.jsp")
			.forward(
					request,
					response);
	}
}