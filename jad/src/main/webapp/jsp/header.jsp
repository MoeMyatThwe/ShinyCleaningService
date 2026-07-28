<%--
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page session="true"%>
<%@ page import="jakarta.servlet.http.Cookie"%>

<%
/*
 * Keep this exact variable name because some existing JSP pages
 * still use userId after including header.jsp.
 */
Integer userId =
		(Integer) session.getAttribute(
				"userId");

/*
 * Restore userId from the cookie when the session
 * does not currently contain it.
 */
if (userId == null) {

	Cookie[] headerCookies =
			request.getCookies();

	if (headerCookies != null) {

		for (Cookie headerCookie : headerCookies) {

			if ("userId".equals(
					headerCookie.getName())) {

				try {

					userId =
							Integer.parseInt(
									headerCookie.getValue());

					session.setAttribute(
							"userId",
							userId);

				} catch (NumberFormatException e) {

					userId = null;
				}

				break;
			}
		}
	}
}

/*
 * Retrieve the current login information.
 */
String username =
		(String) session.getAttribute(
				"username");

String role =
		(String) session.getAttribute(
				"role");

/*
 * getServletPath() returns values such as:
 *
 * /jsp/home.jsp
 * /jsp/profile.jsp
 * /jsp/cart.jsp
 *
 * It does not include the context path /jad.
 */
String headerCurrentPage =
		request.getServletPath();

/*
 * Public and customer navigation states.
 */
boolean headerHomeActive =
		"/jsp/home.jsp".equals(
				headerCurrentPage);

boolean headerServicesActive =
		"/jsp/categories.jsp".equals(
				headerCurrentPage)
		|| "/jsp/services.jsp".equals(
				headerCurrentPage)
		|| "/jsp/bookingDetails.jsp".equals(
				headerCurrentPage);

boolean headerProfileActive =
		"/jsp/profile.jsp".equals(
				headerCurrentPage)
		|| "/jsp/updateProfile.jsp".equals(
				headerCurrentPage)
		|| "/jsp/updateAvatar.jsp".equals(
				headerCurrentPage);

boolean headerCartActive =
		"/jsp/cart.jsp".equals(
				headerCurrentPage)
		|| "/jsp/stripeCheckoutCancelled.jsp".equals(
				headerCurrentPage);

boolean headerHistoryActive =
		"/jsp/serviceHistory.jsp".equals(
				headerCurrentPage);

boolean headerFeedbackActive =
		"/jsp/yourFeedback.jsp".equals(
				headerCurrentPage)
		|| "/jsp/feedback.jsp".equals(
				headerCurrentPage)
		|| "/jsp/updateFeedback.jsp".equals(
				headerCurrentPage)
		|| "/jsp/deleteFeedback.jsp".equals(
				headerCurrentPage)
		|| "/jsp/processUpdateFeedback.jsp".equals(
				headerCurrentPage);

boolean headerRegisterActive =
		"/jsp/register.jsp".equals(
				headerCurrentPage);

boolean headerLoginActive =
		"/jsp/login.jsp".equals(
				headerCurrentPage)
		|| "/jsp/forgotPassword.jsp".equals(
				headerCurrentPage)
		|| "/jsp/resetPassword.jsp".equals(
				headerCurrentPage);
%>

<header class="site-header">

	<nav
		class="site-navbar"
		aria-label="Main navigation">

		<div class="navbar-container">

			<div class="logo">

				<a
					href="<%=request.getContextPath()%>/jsp/home.jsp"
					aria-label="Shiny home page">

					<img
						src="<%=request.getContextPath()%>/gallery/ShinyLogo.jpg"
						alt="Shiny Logo">

					<span>
						Shiny
					</span>

				</a>

			</div>

			<button
				type="button"
				class="hamburger-menu"
				id="customerMenuToggle"
				aria-label="Open navigation menu"
				aria-controls="customerNavbarLinks"
				aria-expanded="false">

				<span></span>
				<span></span>
				<span></span>

			</button>

			<ul
				class="navbar"
				id="customerNavbarLinks">

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/home.jsp"
						class="<%=headerHomeActive ? "active" : ""%>"
						<%=headerHomeActive
								? "aria-current=\"page\""
								: ""%>>

						Home

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/categories.jsp"
						class="<%=headerServicesActive ? "active" : ""%>"
						<%=headerServicesActive
								? "aria-current=\"page\""
								: ""%>>

						Services

					</a>

				</li>

				<%
				if (username != null) {

					if ("admin".equalsIgnoreCase(
							role)) {
				%>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp">

						Admin Dashboard

					</a>

				</li>

				<%
					} else {
				%>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/profile.jsp"
						class="<%=headerProfileActive ? "active" : ""%>"
						<%=headerProfileActive
								? "aria-current=\"page\""
								: ""%>>

						Profile

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/cart.jsp"
						class="<%=headerCartActive ? "active" : ""%>"
						<%=headerCartActive
								? "aria-current=\"page\""
								: ""%>>

						Cart

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/serviceHistory.jsp"
						class="<%=headerHistoryActive ? "active" : ""%>"
						<%=headerHistoryActive
								? "aria-current=\"page\""
								: ""%>>

						Service History

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/yourFeedback.jsp"
						class="<%=headerFeedbackActive ? "active" : ""%>"
						<%=headerFeedbackActive
								? "aria-current=\"page\""
								: ""%>>

						Feedback

					</a>

				</li>

				<%
					}
				%>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/logout.jsp">

						Logout

					</a>

				</li>

				<%
				} else {
				%>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/register.jsp"
						class="<%=headerRegisterActive ? "active" : ""%>"
						<%=headerRegisterActive
								? "aria-current=\"page\""
								: ""%>>

						Register

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/login.jsp"
						class="<%=headerLoginActive ? "active" : ""%>"
						<%=headerLoginActive
								? "aria-current=\"page\""
								: ""%>>

						Login

					</a>

				</li>

				<%
				}
				%>

			</ul>

		</div>

	</nav>

</header>

<script>
	const customerMenuToggle =
		document.getElementById(
			"customerMenuToggle"
		);

	const customerNavbarLinks =
		document.getElementById(
			"customerNavbarLinks"
		);

	if (customerMenuToggle
			&& customerNavbarLinks) {

		customerMenuToggle.addEventListener(
			"click",
			function () {

				const isOpen =
					customerNavbarLinks.classList
						.toggle("show");

				customerMenuToggle.setAttribute(
					"aria-expanded",
					String(isOpen)
				);

				customerMenuToggle.setAttribute(
					"aria-label",
					isOpen
						? "Close navigation menu"
						: "Open navigation menu"
				);
			}
		);

		const customerNavigationLinks =
			customerNavbarLinks.querySelectorAll(
				"a"
			);

		customerNavigationLinks.forEach(
			function (link) {

				link.addEventListener(
					"click",
					function () {

						customerNavbarLinks.classList
							.remove("show");

						customerMenuToggle.setAttribute(
							"aria-expanded",
							"false"
						);

						customerMenuToggle.setAttribute(
							"aria-label",
							"Open navigation menu"
						);
					}
				);
			}
		);

		window.addEventListener(
			"resize",
			function () {

				if (window.innerWidth > 768) {

					customerNavbarLinks.classList
						.remove("show");

					customerMenuToggle.setAttribute(
						"aria-expanded",
						"false"
					);

					customerMenuToggle.setAttribute(
						"aria-label",
						"Open navigation menu"
					);
				}
			}
		);
	}
</script>