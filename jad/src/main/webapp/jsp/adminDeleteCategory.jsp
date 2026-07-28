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

<%@ page import="com.cleaningService.dao.CategoryDAO"%>
<%@ page import="com.cleaningService.dao.ServiceDAO"%>

<%@ include file="authCheck.jsp"%>

<%
/*
 * Category deletion must use POST.
 */
if (!"POST".equalsIgnoreCase(
		request.getMethod())) {

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/adminRetrieveAllCategories.jsp");

	return;
}

String categoryIdText =
		request.getParameter(
				"categoryId");

if (categoryIdText == null
		|| categoryIdText.trim().isEmpty()) {

	session.setAttribute(
			"categoryErrorMessage",
			"Category ID could not be retrieved.");

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/adminRetrieveAllCategories.jsp");

	return;
}

try {

	int categoryId =
			Integer.parseInt(
					categoryIdText.trim());

	CategoryDAO categoryDAO =
			new CategoryDAO();

	ServiceDAO serviceDAO =
			new ServiceDAO();

	/*
	 * Make sure the category exists.
	 */
	if (!categoryDAO.categoryExists(
			categoryId)) {

		session.setAttribute(
				"categoryErrorMessage",
				"The selected category no longer exists.");

		response.sendRedirect(
				request.getContextPath()
				+ "/jsp/adminRetrieveAllCategories.jsp");

		return;
	}

	/*
	 * A category cannot be deleted while services
	 * are still linked to it.
	 */
	int serviceCount =
			serviceDAO.countServicesByCategory(
					categoryId);

	if (serviceCount > 0) {

		String serviceWord =
				serviceCount == 1
					? "service"
					: "services";

		session.setAttribute(
				"categoryErrorMessage",
				"This category cannot be deleted because it contains "
				+ serviceCount
				+ " "
				+ serviceWord
				+ ". Delete those services or move them "
				+ "to another category first.");

		response.sendRedirect(
				request.getContextPath()
				+ "/jsp/adminRetrieveAllCategories.jsp");

		return;
	}

	boolean deleted =
			categoryDAO.deleteCategory(
					categoryId);

	if (deleted) {

		session.setAttribute(
				"categorySuccessMessage",
				"Category deleted successfully.");

	} else {

		session.setAttribute(
				"categoryErrorMessage",
				"The category could not be deleted. "
				+ "It may be referenced by other records.");
	}

} catch (NumberFormatException e) {

	session.setAttribute(
			"categoryErrorMessage",
			"The category ID is invalid.");

} catch (Exception e) {

	e.printStackTrace();

	session.setAttribute(
			"categoryErrorMessage",
			"An unexpected error occurred while deleting the category.");
}

response.sendRedirect(
		request.getContextPath()
		+ "/jsp/adminRetrieveAllCategories.jsp");

return;
%>