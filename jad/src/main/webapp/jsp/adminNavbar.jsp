<%--
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<%
String adminCurrentUri =
		request.getRequestURI();

boolean adminDashboardActive =
		adminCurrentUri.endsWith(
				"/adminDashboard.jsp");

boolean adminBookingsActive =
		adminCurrentUri.endsWith(
				"/adminManageBooking.jsp")
		|| adminCurrentUri.endsWith(
				"/adminUpdateBooking.jsp");

boolean adminUsersActive =
		adminCurrentUri.endsWith(
				"/adminRetrieveMember.jsp")
		|| adminCurrentUri.endsWith(
				"/adminUpdateMember.jsp");

boolean adminServicesActive =
		adminCurrentUri.endsWith(
				"/adminRetrieveServices.jsp")
		|| adminCurrentUri.endsWith(
				"/adminCreateService.jsp")
		|| adminCurrentUri.endsWith(
				"/adminUpdateService.jsp")
		|| adminCurrentUri.endsWith(
				"/adminUpdatePhoto.jsp");

boolean adminCategoriesActive =
		adminCurrentUri.endsWith(
				"/adminRetrieveAllCategories.jsp")
		|| adminCurrentUri.endsWith(
				"/adminCreateCategory.jsp")
		|| adminCurrentUri.endsWith(
				"/adminUpdateCategory.jsp")
		|| adminCurrentUri.endsWith(
				"/adminDeleteCategory.jsp");

boolean adminFeedbackActive =
		adminCurrentUri.endsWith(
				"/adminRetrieveFeedback.jsp");
%>

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/adminNavbar.css?v=6">

<header class="admin-header">

	<nav
		class="admin-navbar"
		aria-label="Admin navigation">

		<div class="admin-navbar-container">

			<div class="admin-logo">

				<a
					href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp"
					aria-label="Shiny admin dashboard">

					<img
						src="<%=request.getContextPath()%>/gallery/ShinyLogo.jpg"
						alt="Shiny Logo">

					<span>Shiny</span>

				</a>

			</div>

			<button
				type="button"
				class="admin-menu-toggle"
				id="adminMenuToggle"
				aria-label="Open navigation menu"
				aria-controls="adminNavbarLinks"
				aria-expanded="false">

				<span></span>
				<span></span>
				<span></span>

			</button>

			<ul
				class="admin-navbar-links"
				id="adminNavbarLinks">

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp"
						class="<%=adminDashboardActive ? "active" : ""%>"
						<%=adminDashboardActive
								? "aria-current=\"page\""
								: ""%>>

						Dashboard

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp"
						class="<%=adminBookingsActive ? "active" : ""%>"
						<%=adminBookingsActive
								? "aria-current=\"page\""
								: ""%>>

						Bookings

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveMember.jsp"
						class="<%=adminUsersActive ? "active" : ""%>"
						<%=adminUsersActive
								? "aria-current=\"page\""
								: ""%>>

						Users

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp"
						class="<%=adminServicesActive ? "active" : ""%>"
						<%=adminServicesActive
								? "aria-current=\"page\""
								: ""%>>

						Services

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveAllCategories.jsp"
						class="<%=adminCategoriesActive ? "active" : ""%>"
						<%=adminCategoriesActive
								? "aria-current=\"page\""
								: ""%>>

						Categories

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/adminRetrieveFeedback.jsp"
						class="<%=adminFeedbackActive ? "active" : ""%>"
						<%=adminFeedbackActive
								? "aria-current=\"page\""
								: ""%>>

						Customer Feedback

					</a>

				</li>

				<li>

					<a
						href="<%=request.getContextPath()%>/jsp/logout.jsp">

						Logout

					</a>

				</li>

			</ul>

		</div>

	</nav>

</header>

<script>
	const adminMenuToggle =
		document.getElementById(
			"adminMenuToggle"
		);

	const adminNavbarLinks =
		document.getElementById(
			"adminNavbarLinks"
		);

	if (adminMenuToggle
			&& adminNavbarLinks) {

		adminMenuToggle.addEventListener(
			"click",
			function () {

				const isOpen =
					adminNavbarLinks.classList
						.toggle("show");

				adminMenuToggle.setAttribute(
					"aria-expanded",
					String(isOpen)
				);

				adminMenuToggle.setAttribute(
					"aria-label",
					isOpen
						? "Close navigation menu"
						: "Open navigation menu"
				);
			}
		);

		const adminNavigationLinks =
			adminNavbarLinks.querySelectorAll(
				"a"
			);

		adminNavigationLinks.forEach(
			function (link) {

				link.addEventListener(
					"click",
					function () {

						adminNavbarLinks.classList
							.remove("show");

						adminMenuToggle.setAttribute(
							"aria-expanded",
							"false"
						);
					}
				);
			}
		);
	}
</script>