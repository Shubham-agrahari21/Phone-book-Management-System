package com.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.security.CsrfUtil;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession existing = req.getSession(false);
		if (existing != null) {
			existing.invalidate();
		}
		HttpSession fresh = req.getSession(true);
		CsrfUtil.rotateToken(fresh);
		fresh.setAttribute("logMsg", "Logged out securely.");
		resp.sendRedirect("login.jsp");
	}
}
