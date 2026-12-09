package com.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.conn.DbConnect;
import com.dao.UserDAO;
import com.entity.User;
import com.security.CsrfUtil;
import com.security.LoginAttemptTracker;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession();

		if (!CsrfUtil.isValid(req)) {
			session.setAttribute("invalidMsg", "Security validation failed. Please refresh the page and try again.");
			resp.sendRedirect("login.jsp");
			return;
		}

		String email = req.getParameter("email");
		String password = req.getParameter("password");
		email = (email == null) ? "" : email.trim().toLowerCase();

		if (email.isEmpty() || password == null || password.isEmpty()) {
			session.setAttribute("invalidMsg", "Email and password are required.");
			resp.sendRedirect("login.jsp");
			return;
		}

		String clientIp = req.getRemoteAddr();
		long remainingLock = LoginAttemptTracker.getRemainingLockSeconds(clientIp, email);
		if (remainingLock > 0) {
			session.setAttribute("invalidMsg",
					"Too many failed login attempts. Please wait " + remainingLock + " seconds before trying again.");
			resp.sendRedirect("login.jsp");
			return;
		}

		UserDAO dao = new UserDAO(DbConnect.getConn());
		User u = dao.loginUser(email, password);

		if (u != null) {
			LoginAttemptTracker.recordSuccess(clientIp, email);
			session.invalidate();
			HttpSession newSession = req.getSession(true);
			newSession.setMaxInactiveInterval(30 * 60);
			CsrfUtil.rotateToken(newSession);
			newSession.setAttribute("user", u);
			resp.sendRedirect("index.jsp");
		} else {
			LoginAttemptTracker.recordFailure(clientIp, email);
			long lockedNow = LoginAttemptTracker.getRemainingLockSeconds(clientIp, email);
			if (lockedNow > 0) {
				session.setAttribute("invalidMsg",
						"Too many failed attempts. Account sign-in temporarily locked for " + lockedNow + " seconds.");
			} else {
				session.setAttribute("invalidMsg", "Invalid email or password.");
			}
			resp.sendRedirect("login.jsp");
		}
	}
}
