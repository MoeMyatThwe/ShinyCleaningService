<%--  
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<%@ page language="java"
	contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"
	session="true"%>

<%@ page import="com.cleaningService.dao.FeedbackDAO"%>

<%
Integer loggedInUserId =
		(Integer) session.getAttribute(
				"userId"
		);

if (loggedInUserId == null) {

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/login.jsp"
	);

	return;
}

if (!"POST".equalsIgnoreCase(
		request.getMethod())) {

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/yourFeedback.jsp"
	);

	return;
}

String feedbackIdText =
		request.getParameter(
				"feedbackId"
		);

if (feedbackIdText == null
		|| feedbackIdText.trim().isEmpty()) {

	session.setAttribute(
			"feedbackErrorMessage",
			"The feedback ID is missing."
	);

	response.sendRedirect(
			request.getContextPath()
			+ "/jsp/yourFeedback.jsp"
	);

	return;
}

try {
	int feedbackId =
			Integer.parseInt(
					feedbackIdText.trim()
			);

	FeedbackDAO feedbackDAO =
			new FeedbackDAO();

	boolean deleted =
			feedbackDAO.deleteFeedback(
					feedbackId,
					loggedInUserId
			);

	if (deleted) {

		session.setAttribute(
				"feedbackSuccessMessage",
				"Your feedback was deleted successfully."
		);

	} else {

		session.setAttribute(
				"feedbackErrorMessage",
				"The feedback could not be deleted, or you do not have permission to delete it."
		);
	}

} catch (NumberFormatException e) {

	session.setAttribute(
			"feedbackErrorMessage",
			"The feedback ID is invalid."
	);

} catch (Exception e) {

	e.printStackTrace();

	session.setAttribute(
			"feedbackErrorMessage",
			"An error occurred while deleting the feedback."
	);
}

response.sendRedirect(
		request.getContextPath()
		+ "/jsp/yourFeedback.jsp"
);
%>