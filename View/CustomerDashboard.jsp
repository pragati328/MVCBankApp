<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="com.aurionpro.Model.User"%>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"CUSTOMER".equalsIgnoreCase(user.getRole())) {
	response.sendRedirect(request.getContextPath() + "/View/Login.jsp?error=Access+Denied");
	return;
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Customer Dashboard</title>
<link rel="stylesheet" type="text/css"
	href="<%=request.getContextPath()%>/CSS/customer.css">
</head>
<body>
	<div class="container">
		<h1>
			Welcome,
			<%=user.getName()%>
			👋
		</h1>
		<div class="balance">
			Balance: ₹<%=user.getBalance()%></div>

		<div class="card-container">
			<div class="card">
				<a href="<%=request.getContextPath()%>/View/Transfer.jsp">💸
					Transfer Money</a>
			</div>
			<div class="card">
				<a href="<%=request.getContextPath()%>/passbook">📒 View
					Passbook</a>
			</div>
			<div class="card logout-card">
				<a href="<%=request.getContextPath()%>/auth?logout=true">🚪
					Logout</a>
			</div>
		</div>
	</div>
</body>
</html>
