package com.aurionpro.Controller;

import com.aurionpro.Model.User;
import com.aurionpro.Service.TransactionService;
import com.aurionpro.Dao.TransactionDao;
import com.aurionpro.Dao.UserDao;
import com.aurionpro.Dao.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.SQLException;

@WebServlet("/transaction")
public class TransactionController extends HttpServlet {
	private TransactionService transactionService;

	@Override
	public void init() throws ServletException {
		try {
			Connection connection = DBConnection.getConnection();
			transactionService = new TransactionService(new TransactionDao(connection), new UserDao(connection));
		} catch (SQLException e) {
			throw new ServletException("Database connection failed!", e);
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session = request.getSession(false);
		if (session == null || session.getAttribute("user") == null) {
			response.sendRedirect(request.getContextPath() + "/View/Login.jsp");
			return;
		}

		User user = (User) session.getAttribute("user");
		String type = request.getParameter("type");
		double amount;
		String pin = request.getParameter("pin");

		response.setContentType("application/json");
		PrintWriter out = response.getWriter();

		// 🔐 PIN validation
		if (pin == null || !pin.equals(user.getPin())) {
			out.write("{\"status\":\"error\", \"message\":\"Invalid PIN!\"}");
			return;
		}

		// ✅ Validate amount
		try {
			amount = Double.parseDouble(request.getParameter("amount"));
			if (amount <= 0)
				throw new NumberFormatException("Amount must be positive");
		} catch (NumberFormatException e) {
			out.write("{\"status\":\"error\", \"message\":\"Enter a valid positive amount\"}");
			return;
		}

		try {
			if (type.equalsIgnoreCase("Transfer")) {
				String toAccountNumber = request.getParameter("toAccount");
				String ifsc = request.getParameter("ifsc");

				try {
					transactionService.transfer(user.getUserId(), toAccountNumber, ifsc, amount);
				} catch (IllegalArgumentException ex) {
					out.write("{\"status\":\"error\", \"message\":\"" + ex.getMessage() + "\"}");
					return;
				}

			} else {
				if (type.equalsIgnoreCase("Withdrawal") && user.getBalance() < amount) {
					out.write("{\"status\":\"error\", \"message\":\"Transaction failed: Insufficient balance\"}");
					return;
				}
				transactionService.performTransaction(user.getUserId(), type, amount);
			}

			// ✅ Update session user balance
			User updatedUser = new UserDao(DBConnection.getConnection()).getUserById(user.getUserId());
			session.setAttribute("user", updatedUser);

			out.write("{\"status\":\"success\", \"message\":\"Transaction successful!\", \"balance\":\""
					+ updatedUser.getBalance() + "\"}");

		} catch (SQLException e) {
			out.write("{\"status\":\"error\", \"message\":\"Transaction error: " + e.getMessage() + "\"}");
		}
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.getRequestDispatcher("/View/Transfer.jsp").forward(request, response);
	}
}
