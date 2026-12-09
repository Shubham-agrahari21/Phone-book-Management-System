package com.servlet;

import java.io.IOException;
import java.util.regex.Pattern;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.conn.DbConnect;
import com.dao.UserDAO;
import com.entity.User;
import com.security.CsrfUtil;
import com.security.PasswordUtil;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

	private static final Pattern EMAIL_PATTERN = Pattern
			.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession();

		if (!CsrfUtil.isValid(request)) {
			session.setAttribute("errorMsg", "Security validation failed. Please refresh the page and try again.");
			response.sendRedirect("register.jsp");
			return;
		}

		String name = request.getParameter("name");
		String email = request.getParameter("email");
		String password = request.getParameter("password");
		String confirmPassword = request.getParameter("confirmPassword");

		name = (name == null) ? "" : name.trim();
		email = (email == null) ? "" : email.trim().toLowerCase();

		if (name.length() < 2 || name.length() > 100) {
			session.setAttribute("errorMsg", "Name must be between 2 and 100 characters.");
			response.sendRedirect("register.jsp");
			return;
		}

		if (email.length() > 150 || !EMAIL_PATTERN.matcher(email).matches()) {
			session.setAttribute("errorMsg", "Please enter a valid email address.");
			response.sendRedirect("register.jsp");
			return;
		}

		String strengthError = PasswordUtil.validateStrength(password);
		if (strengthError != null) {
			session.setAttribute("errorMsg", strengthError);
			response.sendRedirect("register.jsp");
			return;
		}

		if (confirmPassword == null || !password.equals(confirmPassword)) {
			session.setAttribute("errorMsg", "Password and Confirm Password do not match.");
			response.sendRedirect("register.jsp");
			return;
		}

		UserDAO dao = new UserDAO(DbConnect.getConn());
		if (dao.emailExists(email)) {
			session.setAttribute("errorMsg", "An account with this email already exists.");
			response.sendRedirect("register.jsp");
			return;
		}

		User u = new User(name, email, password);
		boolean registered = dao.userRegister(u);
		if (registered) {
			CsrfUtil.rotateToken(session);
			session.setAttribute("sucssMsg", "Account created securely. You can now sign in.");
		} else {
			session.setAttribute("errorMsg", "Unable to complete registration. Please try again.");
		}
		response.sendRedirect("register.jsp");
	}
}
