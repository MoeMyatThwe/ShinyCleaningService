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

<%
/*
 * Remove only temporary Stripe attempt information.
 *
 * Do not remove the cart.
 */
session.removeAttribute(
		"stripeSelectedCartIndexes");

session.removeAttribute(
		"pendingStripeSessionId");

session.setAttribute(
		"stripeCheckoutError",
		"Payment was cancelled. "
		+ "Your selected services are still in the cart.");

response.sendRedirect(
		request.getContextPath()
		+ "/jsp/cart.jsp");

return;
%>