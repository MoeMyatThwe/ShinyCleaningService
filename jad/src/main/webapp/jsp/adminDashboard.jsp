<%--
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"
	session="true"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.sql.SQLException"%>

<%@ page import="java.time.LocalDate"%>

<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Locale"%>

<%@ page import="com.cleaningService.dao.ServiceDAO"%>
<%@ page import="com.cleaningService.dao.BookingDAO"%>
<%@ page import="com.cleaningService.dao.FeedbackDAO"%>

<%@ page import="com.cleaningService.model.Booking"%>
<%@ page import="com.cleaningService.util.DBConnection"%>

<%@ include file="authCheck.jsp"%>

<%!
private String escapeHtml(String value) {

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
%>

<%
/*
 * =========================================================
 * Date and chart-filter setup
 * =========================================================
 */

LocalDate currentDate =
		LocalDate.now();

int currentYear =
		currentDate.getYear();

int currentMonth =
		currentDate.getMonthValue();

/*
 * Allow admins to view up to ten previous years.
 */
int earliestAllowedYear =
		currentYear - 10;

int selectedYear =
		currentYear;

int selectedStartMonth =
		1;

int selectedEndMonth =
		currentMonth;

String selectedYearText =
		request.getParameter(
				"chartYear");

String selectedStartMonthText =
		request.getParameter(
				"startMonth");

String selectedEndMonthText =
		request.getParameter(
				"endMonth");

try {

	if (selectedYearText != null
			&& !selectedYearText
					.trim()
					.isEmpty()) {

		selectedYear =
				Integer.parseInt(
						selectedYearText);
	}

} catch (NumberFormatException e) {

	selectedYear =
			currentYear;
}

try {

	if (selectedStartMonthText != null
			&& !selectedStartMonthText
					.trim()
					.isEmpty()) {

		selectedStartMonth =
				Integer.parseInt(
						selectedStartMonthText);
	}

} catch (NumberFormatException e) {

	selectedStartMonth = 1;
}

try {

	if (selectedEndMonthText != null
			&& !selectedEndMonthText
					.trim()
					.isEmpty()) {

		selectedEndMonth =
				Integer.parseInt(
						selectedEndMonthText);
	}

} catch (NumberFormatException e) {

	selectedEndMonth =
			selectedYear == currentYear
				? currentMonth
				: 12;
}

/*
 * Validate the year.
 */
if (selectedYear < earliestAllowedYear
		|| selectedYear > currentYear) {

	selectedYear =
			currentYear;
}

/*
 * Validate the start month.
 */
if (selectedStartMonth < 1
		|| selectedStartMonth > 12) {

	selectedStartMonth = 1;
}

/*
 * Validate the end month.
 */
if (selectedEndMonth < 1
		|| selectedEndMonth > 12) {

	selectedEndMonth =
			selectedYear == currentYear
				? currentMonth
				: 12;
}

/*
 * Do not allow future months in the current year.
 */
if (selectedYear == currentYear) {

	if (selectedStartMonth > currentMonth) {

		selectedStartMonth =
				currentMonth;
	}

	if (selectedEndMonth > currentMonth) {

		selectedEndMonth =
				currentMonth;
	}
}

/*
 * Swap the values if the starting month is later
 * than the ending month.
 */
if (selectedStartMonth
		> selectedEndMonth) {

	int temporaryMonth =
			selectedStartMonth;

	selectedStartMonth =
			selectedEndMonth;

	selectedEndMonth =
			temporaryMonth;
}

String[] monthNames = {
		"",
		"January",
		"February",
		"March",
		"April",
		"May",
		"June",
		"July",
		"August",
		"September",
		"October",
		"November",
		"December"
};

String selectedPeriodLabel =
		monthNames[selectedStartMonth]
		+ " – "
		+ monthNames[selectedEndMonth]
		+ " "
		+ selectedYear;

/*
 * =========================================================
 * Existing DAO data
 * =========================================================
 */

ServiceDAO serviceDAO =
		new ServiceDAO();

BookingDAO bookingDAO =
		new BookingDAO();

FeedbackDAO feedbackDAO =
		new FeedbackDAO();

int numOfServices = 0;
int numOfBookings = 0;
int numOfFeedbacks = 0;

List<Booking> recentBookings =
		new ArrayList<>();

String dashboardError = null;

try {

	numOfServices =
			serviceDAO
				.retrieveNumberOfServices();

	numOfBookings =
			bookingDAO
				.retrieveBookingNum();

	numOfFeedbacks =
			feedbackDAO
				.retrieveFeedbackNum();

	List<Booking> retrievedBookings =
			bookingDAO
				.retrieveRecentBookings(
						6);

	if (retrievedBookings != null) {

		recentBookings =
				retrievedBookings;
	}

} catch (Exception e) {

	e.printStackTrace();

	dashboardError =
			"Some dashboard information could not be loaded.";
}

/*
 * =========================================================
 * Additional dashboard analytics
 * =========================================================
 */

int totalCustomers = 0;

int pendingBookings = 0;
int inProgressBookings = 0;
int completedBookings = 0;
int cancelledBookings = 0;

double totalBookingValue = 0.0;

List<String> monthLabels =
		new ArrayList<>();

List<Integer> monthlyBookingCounts =
		new ArrayList<>();

String customerCountSql =
		"SELECT COUNT(*) AS customer_count " +
		"FROM users " +
		"WHERE role_id = 2";

String bookingSummarySql =
		"SELECT " +

		"COUNT(*) FILTER (" +
			"WHERE LOWER(COALESCE(status, '')) " +
			"IN (" +
				"'pending', " +
				"'not completed'" +
			")" +
		") AS pending_count, " +

		"COUNT(*) FILTER (" +
			"WHERE LOWER(COALESCE(status, '')) " +
			"= 'in progress'" +
		") AS progress_count, " +

		"COUNT(*) FILTER (" +
			"WHERE LOWER(COALESCE(status, '')) " +
			"= 'completed'" +
		") AS completed_count, " +

		"COUNT(*) FILTER (" +
			"WHERE LOWER(COALESCE(status, '')) " +
			"= 'cancelled'" +
		") AS cancelled_count, " +

		"COALESCE(" +
			"SUM(total_price), " +
			"0" +
		") AS total_booking_value " +

		"FROM bookings";

/*
 * PostgreSQL generates every month in the selected range.
 * The LEFT JOIN ensures months without bookings still
 * appear in the chart with a value of zero.
 */
String monthlyBookingSql =
		"WITH month_series AS (" +

			"SELECT " +

				"GENERATE_SERIES(" +

					"MAKE_DATE(?, ?, 1), " +

					"MAKE_DATE(?, ?, 1), " +

					"INTERVAL '1 month'" +

				")::DATE AS month_start " +

		") " +

		"SELECT " +

			"TO_CHAR(" +
				"month_series.month_start, " +
				"'Mon'" +
			") AS month_label, " +

			"COUNT(b.id) AS booking_count " +

		"FROM month_series " +

		"LEFT JOIN bookings b " +

			"ON b.booking_date >= " +
				"month_series.month_start " +

			"AND b.booking_date < " +
				"month_series.month_start " +
				"+ INTERVAL '1 month' " +

		"GROUP BY " +
			"month_series.month_start " +

		"ORDER BY " +
			"month_series.month_start";

try (
	Connection connection =
			DBConnection.getConnection()
) {

	/*
	 * Customer count.
	 */
	try (
		PreparedStatement customerStatement =
				connection.prepareStatement(
						customerCountSql);

		ResultSet customerResult =
				customerStatement.executeQuery()
	) {

		if (customerResult.next()) {

			totalCustomers =
					customerResult.getInt(
							"customer_count");
		}
	}

	/*
	 * Booking summary statistics.
	 */
	try (
		PreparedStatement summaryStatement =
				connection.prepareStatement(
						bookingSummarySql);

		ResultSet summaryResult =
				summaryStatement.executeQuery()
	) {

		if (summaryResult.next()) {

			pendingBookings =
					summaryResult.getInt(
							"pending_count");

			inProgressBookings =
					summaryResult.getInt(
							"progress_count");

			completedBookings =
					summaryResult.getInt(
							"completed_count");

			cancelledBookings =
					summaryResult.getInt(
							"cancelled_count");

			totalBookingValue =
					summaryResult.getDouble(
							"total_booking_value");
		}
	}

	/*
	 * Selected historical chart period.
	 */
	try (
		PreparedStatement monthlyStatement =
				connection.prepareStatement(
						monthlyBookingSql)
	) {

		monthlyStatement.setInt(
				1,
				selectedYear);

		monthlyStatement.setInt(
				2,
				selectedStartMonth);

		monthlyStatement.setInt(
				3,
				selectedYear);

		monthlyStatement.setInt(
				4,
				selectedEndMonth);

		try (
			ResultSet monthlyResult =
					monthlyStatement.executeQuery()
		) {

			while (monthlyResult.next()) {

				monthLabels.add(
						monthlyResult.getString(
								"month_label"));

				monthlyBookingCounts.add(
						monthlyResult.getInt(
								"booking_count"));
			}
		}
	}

} catch (SQLException e) {

	e.printStackTrace();

	if (dashboardError == null) {

		dashboardError =
				"Dashboard analytics could not be loaded.";
	}
}

/*
 * =========================================================
 * Build JavaScript chart arrays
 * =========================================================
 */

StringBuilder chartMonthLabels =
		new StringBuilder();

StringBuilder chartMonthlyCounts =
		new StringBuilder();

for (int index = 0;
		index < monthLabels.size();
		index++) {

	if (index > 0) {

		chartMonthLabels.append(",");

		chartMonthlyCounts.append(",");
	}

	String monthLabel =
			monthLabels.get(
					index);

	chartMonthLabels
		.append("'")
		.append(
			monthLabel == null
				? ""
				: monthLabel.replace(
						"'",
						"\\'"))
		.append("'");

	chartMonthlyCounts.append(
			monthlyBookingCounts.get(
					index));
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

	<meta charset="UTF-8">

	<meta name="viewport"
		content="width=device-width, initial-scale=1.0">

	<title>Admin Dashboard | Shiny</title>

	<link
		rel="stylesheet"
		href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css">

	<link
		rel="stylesheet"
		href="<%=request.getContextPath()%>/css/adminDashboard.css?v=7">

</head>

<body class="admin-dashboard-page">

	<%@ include file="adminNavbar.jsp"%>

	<main class="dashboard-content">

		<section class="dashboard-topbar">

			<div class="dashboard-title">

				<span class="dashboard-eyebrow">
					Administration
				</span>

				<h1>
					Dashboard Overview
				</h1>

				<p>
					Monitor bookings, services, customers and business activity.
				</p>

			</div>

			<div class="dashboard-topbar-actions">

				<a
					href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
					class="dashboard-secondary-button">

					<i
						class="fa-regular fa-calendar-check"
						aria-hidden="true">
					</i>

					Manage Bookings

				</a>

				<a
					href="<%=request.getContextPath()%>/jsp/adminCreateService.jsp"
					class="dashboard-primary-button">

					<i
						class="fa-solid fa-plus"
						aria-hidden="true">
					</i>

					Create Service

				</a>

			</div>

		</section>

		<%
		if (dashboardError != null) {
		%>

		<div
			class="dashboard-alert"
			role="alert">

			<i
				class="fa-solid fa-triangle-exclamation"
				aria-hidden="true">
			</i>

			<span>
				<%=escapeHtml(dashboardError)%>
			</span>

		</div>

		<%
		}
		%>

		<section
			class="summary-cards"
			aria-label="Dashboard statistics">

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon services-icon">

						<i
							class="fa-solid fa-broom"
							aria-hidden="true">
						</i>

					</span>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
						aria-label="View services">

						<i
							class="fa-solid fa-arrow-up-right-from-square"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<span class="summary-label">
					Total Services
				</span>

				<strong class="summary-value">
					<%=numOfServices%>
				</strong>

				<span class="summary-caption">
					Available cleaning services
				</span>

			</article>

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon bookings-icon">

						<i
							class="fa-regular fa-calendar"
							aria-hidden="true">
						</i>

					</span>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						aria-label="View bookings">

						<i
							class="fa-solid fa-arrow-up-right-from-square"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<span class="summary-label">
					Total Bookings
				</span>

				<strong class="summary-value">
					<%=numOfBookings%>
				</strong>

				<span class="summary-caption">
					All customer appointments
				</span>

			</article>

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon customers-icon">

						<i
							class="fa-solid fa-users"
							aria-hidden="true">
						</i>

					</span>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveMember.jsp"
						aria-label="View customers">

						<i
							class="fa-solid fa-arrow-up-right-from-square"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<span class="summary-label">
					Customers
				</span>

				<strong class="summary-value">
					<%=totalCustomers%>
				</strong>

				<span class="summary-caption">
					Registered customer accounts
				</span>

			</article>

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon pending-icon">

						<i
							class="fa-regular fa-clock"
							aria-hidden="true">
						</i>

					</span>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						aria-label="Review pending bookings">

						<i
							class="fa-solid fa-arrow-up-right-from-square"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<span class="summary-label">
					Pending
				</span>

				<strong class="summary-value">
					<%=pendingBookings%>
				</strong>

				<span class="summary-caption">
					Bookings requiring attention
				</span>

			</article>

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon completed-icon">

						<i
							class="fa-solid fa-check"
							aria-hidden="true">
						</i>

					</span>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						aria-label="View completed bookings">

						<i
							class="fa-solid fa-arrow-up-right-from-square"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<span class="summary-label">
					Completed
				</span>

				<strong class="summary-value">
					<%=completedBookings%>
				</strong>

				<span class="summary-caption">
					Completed cleaning services
				</span>

			</article>

			<article class="summary-card">

				<div class="summary-card-top">

					<span class="summary-icon value-icon">

						<i
							class="fa-solid fa-dollar-sign"
							aria-hidden="true">
						</i>

					</span>

					<span class="summary-small-badge">
						Value
					</span>

				</div>

				<span class="summary-label">
					Total Booking Value
				</span>

				<strong class="summary-value summary-money">

					$<%=String.format(
							Locale.US,
							"%,.2f",
							totalBookingValue)%>

				</strong>

				<span class="summary-caption">
					Value of all recorded bookings
				</span>

			</article>

		</section>

		<section class="dashboard-main-grid">

			<article class="dashboard-panel booking-trend-panel">

				<div class="panel-heading chart-panel-heading">

					<div class="panel-title-area">

						<span class="panel-eyebrow">
							Booking activity
						</span>

						<h2>
							Booking Trend
						</h2>

						<p>

							Showing

							<strong>
								<%=selectedPeriodLabel%>
							</strong>

						</p>

					</div>

					<form
						method="get"
						action="<%=request.getContextPath()%>/jsp/adminDashboard.jsp"
						class="chart-filter-form"
						id="bookingChartFilter">

						<div class="chart-filter-field">

							<label for="chartYear">
								Year
							</label>

							<select
								id="chartYear"
								name="chartYear">

								<%
								for (int year = currentYear;
										year >= earliestAllowedYear;
										year--) {
								%>

								<option
									value="<%=year%>"
									<%=year == selectedYear
											? "selected"
											: ""%>>

									<%=year%>

								</option>

								<%
								}
								%>

							</select>

						</div>

						<div class="chart-filter-field">

							<label for="startMonth">
								From
							</label>

							<select
								id="startMonth"
								name="startMonth">

								<%
								for (int month = 1;
										month <= 12;
										month++) {

									boolean futureMonth =
											selectedYear == currentYear
											&& month > currentMonth;
								%>

								<option
									value="<%=month%>"
									<%=month == selectedStartMonth
											? "selected"
											: ""%>
									<%=futureMonth
											? "disabled"
											: ""%>>

									<%=monthNames[month]%>

								</option>

								<%
								}
								%>

							</select>

						</div>

						<div class="chart-filter-field">

							<label for="endMonth">
								To
							</label>

							<select
								id="endMonth"
								name="endMonth">

								<%
								for (int month = 1;
										month <= 12;
										month++) {

									boolean futureMonth =
											selectedYear == currentYear
											&& month > currentMonth;
								%>

								<option
									value="<%=month%>"
									<%=month == selectedEndMonth
											? "selected"
											: ""%>
									<%=futureMonth
											? "disabled"
											: ""%>>

									<%=monthNames[month]%>

								</option>

								<%
								}
								%>

							</select>

						</div>

						<button
							type="submit"
							class="apply-chart-filter">

							<i
								class="fa-solid fa-filter"
								aria-hidden="true">
							</i>

							Apply

						</button>

						<a
							href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp"
							class="reset-chart-filter">

							Reset

						</a>

					</form>

				</div>

				<div class="chart-wrapper trend-chart-wrapper">

					<canvas
						id="bookingTrendChart"
						aria-label="Booking trend for <%=selectedPeriodLabel%>"
						role="img">
					</canvas>

				</div>

			</article>

			<article class="dashboard-panel status-panel">

				<div class="panel-heading">

					<div>

						<span class="panel-eyebrow">
							Current workload
						</span>

						<h2>
							Booking Status
						</h2>

						<p>
							Distribution across booking stages.
						</p>

					</div>

				</div>

				<div class="status-chart-layout">

					<div class="chart-wrapper status-chart-wrapper">

						<canvas
							id="bookingStatusChart"
							aria-label="Booking status chart"
							role="img">
						</canvas>

					</div>

					<div class="status-legend">

						<div class="status-legend-row">

							<span class="status-dot pending-dot"></span>

							<span>Pending</span>

							<strong>
								<%=pendingBookings%>
							</strong>

						</div>

						<div class="status-legend-row">

							<span class="status-dot progress-dot"></span>

							<span>In Progress</span>

							<strong>
								<%=inProgressBookings%>
							</strong>

						</div>

						<div class="status-legend-row">

							<span class="status-dot completed-dot"></span>

							<span>Completed</span>

							<strong>
								<%=completedBookings%>
							</strong>

						</div>

						<div class="status-legend-row">

							<span class="status-dot cancelled-dot"></span>

							<span>Cancelled</span>

							<strong>
								<%=cancelledBookings%>
							</strong>

						</div>

					</div>

				</div>

			</article>

		</section>

		<section class="dashboard-bottom-grid">

			<article class="dashboard-panel recent-bookings-panel">

				<div class="panel-heading">

					<div>

						<span class="panel-eyebrow">
							Latest activity
						</span>

						<h2>
							Recent Bookings
						</h2>

						<p>
							The latest customer service appointments.
						</p>

					</div>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						class="panel-link">

						Manage bookings

						<i
							class="fa-solid fa-arrow-right"
							aria-hidden="true">
						</i>

					</a>

				</div>

				<div class="dashboard-table-container">

					<table class="dashboard-table">

						<thead>

							<tr>

								<th scope="col">
									Booking
								</th>

								<th scope="col">
									Customer
								</th>

								<th scope="col">
									Service
								</th>

								<th scope="col">
									Schedule
								</th>

								<th
									scope="col"
									class="table-action-heading">

									Action

								</th>

							</tr>

						</thead>

						<tbody>

							<%
							if (recentBookings != null
									&& !recentBookings.isEmpty()) {

								for (Booking booking
										: recentBookings) {

									String customerName =
											booking.getCustomerName();

									String customerInitial =
											"U";

									if (customerName != null
											&& !customerName
													.trim()
													.isEmpty()) {

										customerInitial =
												customerName
													.trim()
													.substring(
															0,
															1)
													.toUpperCase();
									}
							%>

							<tr>

								<td>

									<span class="booking-id">

										#<%=booking.getId()%>

									</span>

								</td>

								<td>

									<div class="customer-cell">

										<span
											class="customer-avatar"
											aria-hidden="true">

											<%=escapeHtml(
													customerInitial)%>

										</span>

										<span>

											<%=escapeHtml(
													customerName)%>

										</span>

									</div>

								</td>

								<td>

									<span class="service-name">

										<%=escapeHtml(
												booking
													.getServiceName())%>

									</span>

								</td>

								<td>

									<div class="schedule-cell">

										<span>

											<i
												class="fa-regular fa-calendar"
												aria-hidden="true">
											</i>

											<%=booking.getDate()%>

										</span>

										<span>

											<i
												class="fa-regular fa-clock"
												aria-hidden="true">
											</i>

											<%=booking.getTime()%>

										</span>

									</div>

								</td>

								<td class="table-action-cell">

									<a
										href="<%=request.getContextPath()%>/jsp/adminUpdateBooking.jsp?bookingId=<%=booking.getId()%>"
										class="view-booking-button">

										View

									</a>

								</td>

							</tr>

							<%
								}

							} else {
							%>

							<tr>

								<td
									colspan="5"
									class="empty-message">

									<div class="empty-table-state">

										<i
											class="fa-regular fa-calendar-xmark"
											aria-hidden="true">
										</i>

										<strong>
											No bookings available
										</strong>

										<span>
											New bookings will appear here.
										</span>

									</div>

								</td>

							</tr>

							<%
							}
							%>

						</tbody>

					</table>

				</div>

			</article>

			<aside class="dashboard-panel quick-actions-panel">

				<div class="panel-heading">

					<div>

						<span class="panel-eyebrow">
							Shortcuts
						</span>

						<h2>
							Quick Actions
						</h2>

						<p>
							Common administration tasks.
						</p>

					</div>

				</div>

				<nav
					class="quick-action-list"
					aria-label="Quick admin actions">

					<a
						href="<%=request.getContextPath()%>/jsp/adminCreateService.jsp">

						<span class="quick-action-icon">

							<i
								class="fa-solid fa-broom"
								aria-hidden="true">
							</i>

						</span>

						<span class="quick-action-text">

							<strong>
								Create Service
							</strong>

							<small>
								Add a new cleaning option
							</small>

						</span>

						<i
							class="fa-solid fa-chevron-right"
							aria-hidden="true">
						</i>

					</a>

					<a
						href="<%=request.getContextPath()%>/jsp/adminCreateCategory.jsp">

						<span class="quick-action-icon">

							<i
								class="fa-solid fa-layer-group"
								aria-hidden="true">
							</i>

						</span>

						<span class="quick-action-text">

							<strong>
								Create Category
							</strong>

							<small>
								Organize related services
							</small>

						</span>

						<i
							class="fa-solid fa-chevron-right"
							aria-hidden="true">
						</i>

					</a>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp">

						<span class="quick-action-icon">

							<i
								class="fa-regular fa-calendar-check"
								aria-hidden="true">
							</i>

						</span>

						<span class="quick-action-text">

							<strong>
								Review Bookings
							</strong>

							<small>
								Update customer appointments
							</small>

						</span>

						<i
							class="fa-solid fa-chevron-right"
							aria-hidden="true">
						</i>

					</a>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveFeedback.jsp">

						<span class="quick-action-icon">

							<i
								class="fa-regular fa-message"
								aria-hidden="true">
							</i>

						</span>

						<span class="quick-action-text">

							<strong>
								Customer Feedback
							</strong>

							<small>
								Read ratings and comments
							</small>

						</span>

						<i
							class="fa-solid fa-chevron-right"
							aria-hidden="true">
						</i>

					</a>

				</nav>

			</aside>

		</section>

	</main>

	<script
		src="https://cdn.jsdelivr.net/npm/chart.js">
	</script>

	<script>
		/*
		 * =====================================================
		 * Chart defaults
		 * =====================================================
		 */

		if (typeof Chart !== "undefined") {

			Chart.defaults.font.family =
				"Georgia, 'Times New Roman', serif";

			Chart.defaults.color =
				"#6b625d";
		}

		/*
		 * =====================================================
		 * Booking trend chart
		 * =====================================================
		 */

		const bookingTrendCanvas =
			document.getElementById(
				"bookingTrendChart"
			);

		if (bookingTrendCanvas
				&& typeof Chart !== "undefined") {

			new Chart(
				bookingTrendCanvas,
				{
					type: "bar",

					data: {
						labels: [
							<%=chartMonthLabels.toString()%>
						],

						datasets: [
							{
								label: "Bookings",

								data: [
									<%=chartMonthlyCounts.toString()%>
								],

								backgroundColor:
									"rgba(103, 70, 54, 0.82)",

								borderColor:
									"#674636",

								borderWidth: 1,

								borderRadius: 6,

								maxBarThickness: 52
							}
						]
					},

					options: {
						responsive: true,

						maintainAspectRatio: false,

						interaction: {
							mode: "index",
							intersect: false
						},

						plugins: {
							legend: {
								display: false
							},

							tooltip: {
								displayColors: false,

								callbacks: {
									title: function (items) {

										if (!items.length) {
											return "";
										}

										return items[0].label
											+ " "
											+ "<%=selectedYear%>";
									},

									label: function (context) {

										const value =
											context.parsed.y;

										return value
											+ (
												value === 1
													? " booking"
													: " bookings"
											);
									}
								}
							}
						},

						scales: {
							x: {
								grid: {
									display: false
								},

								border: {
									display: false
								}
							},

							y: {
								beginAtZero: true,

								ticks: {
									precision: 0,
									stepSize: 1
								},

								grid: {
									color:
										"rgba(103, 70, 54, 0.08)"
								},

								border: {
									display: false
								}
							}
						}
					}
				}
			);
		}

		/*
		 * =====================================================
		 * Booking status chart
		 * =====================================================
		 */

		const bookingStatusCanvas =
			document.getElementById(
				"bookingStatusChart"
			);

		if (bookingStatusCanvas
				&& typeof Chart !== "undefined") {

			new Chart(
				bookingStatusCanvas,
				{
					type: "doughnut",

					data: {
						labels: [
							"Pending",
							"In Progress",
							"Completed",
							"Cancelled"
						],

						datasets: [
							{
								data: [
									<%=pendingBookings%>,
									<%=inProgressBookings%>,
									<%=completedBookings%>,
									<%=cancelledBookings%>
								],

								backgroundColor: [
									"#d5a92f",
									"#c7833e",
									"#4f9462",
									"#b45550"
								],

								borderColor:
									"#ffffff",

								borderWidth: 4,

								hoverOffset: 5
							}
						]
					},

					options: {
						responsive: true,

						maintainAspectRatio: false,

						cutout: "70%",

						plugins: {
							legend: {
								display: false
							},

							tooltip: {
								callbacks: {
									label: function (context) {

										return " "
											+ context.label
											+ ": "
											+ context.parsed;
									}
								}
							}
						}
					}
				}
			);
		}

		/*
		 * =====================================================
		 * Filter future months when the selected year changes
		 * =====================================================
		 */

		const chartYearSelect =
			document.getElementById(
				"chartYear"
			);

		const chartStartMonthSelect =
			document.getElementById(
				"startMonth"
			);

		const chartEndMonthSelect =
			document.getElementById(
				"endMonth"
			);

		const dashboardCurrentYear =
			<%=currentYear%>;

		const dashboardCurrentMonth =
			<%=currentMonth%>;

		function updateAvailableMonths() {

			if (!chartYearSelect
					|| !chartStartMonthSelect
					|| !chartEndMonthSelect) {

				return;
			}

			const selectedChartYear =
				Number.parseInt(
					chartYearSelect.value,
					10
				);

			const availableMonthLimit =
				selectedChartYear
					=== dashboardCurrentYear
						? dashboardCurrentMonth
						: 12;

			const monthSelects = [
				chartStartMonthSelect,
				chartEndMonthSelect
			];

			monthSelects.forEach(
				function (monthSelect) {

					Array
						.from(monthSelect.options)
						.forEach(
							function (option) {

								const monthNumber =
									Number.parseInt(
										option.value,
										10
									);

								option.disabled =
									monthNumber
										> availableMonthLimit;
							}
						);

					if (Number.parseInt(
							monthSelect.value,
							10
						) > availableMonthLimit) {

						monthSelect.value =
							String(
								availableMonthLimit
							);
					}
				}
			);
		}

		if (chartYearSelect) {

			chartYearSelect.addEventListener(
				"change",
				updateAvailableMonths
			);

			updateAvailableMonths();
		}
	</script>

</body>

</html>