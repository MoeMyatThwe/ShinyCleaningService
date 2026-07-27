<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Thiri Lae Win, Moe Myat Thwe
    Admin No.: P2340739, P2340362
--%>

<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/adminNavbar.css?v=5">

<header class="admin-header">

	<nav class="admin-navbar">

		<div class="admin-navbar-container">

			<div class="admin-logo">

				<a
					href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp">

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
				aria-expanded="false">

				<span></span>
				<span></span>
				<span></span>

			</button>

			<ul
				class="admin-navbar-links"
				id="adminNavbarLinks">

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminDashboard.jsp">
						Dashboard
					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminManageBooking.jsp">
						Bookings
					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminRetrieveMember.jsp">
						Users
					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminRetrieveServices.jsp">
						Services
					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminRetrieveAllCategories.jsp">
						Categories
					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/adminRetrieveFeedback.jsp">
						Customer Feedback
					</a>
				</li>

				<li>
					<a
						href="<%=request.getContextPath()%>/jsp/home.jsp"
						target="_blank"
						rel="noopener noreferrer">

						View Public Site

					</a>
				</li>

				<li>
					<a href="<%=request.getContextPath()%>/jsp/logout.jsp">
						Logout
					</a>
				</li>

			</ul>

		</div>

	</nav>

</header>

<script>
	const adminMenuToggle =
		document.getElementById("adminMenuToggle");

	const adminNavbarLinks =
		document.getElementById("adminNavbarLinks");

	if (adminMenuToggle && adminNavbarLinks) {

		adminMenuToggle.addEventListener(
			"click",
			function () {

				const isOpen =
					adminNavbarLinks.classList.toggle("show");

				adminMenuToggle.setAttribute(
					"aria-expanded",
					String(isOpen)
				);
			}
		);
	}
</script>