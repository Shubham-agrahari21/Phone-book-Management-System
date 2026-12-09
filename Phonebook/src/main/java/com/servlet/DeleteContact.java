package com.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.conn.DbConnect;
import com.dao.ContactDAO;
import com.entity.Contact;
import com.entity.User;
import com.security.ImageStorageUtil;

@WebServlet("/delete")
public class DeleteContact extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			session.setAttribute("invalidMsg", "Login Please...");
			resp.sendRedirect("login.jsp");
			return;
		}

		int cid;
		try {
			cid = Integer.parseInt(req.getParameter("cid"));
		} catch (NumberFormatException e) {
			session.setAttribute("failMsg", "Invalid contact reference.");
			resp.sendRedirect("viewContact.jsp");
			return;
		}

		ContactDAO dao = new ContactDAO(DbConnect.getConn());
		Contact existing = dao.getContactByIDAndUser(cid, user.getId());
		boolean deleted = dao.deleteContactByIdAndUser(cid, user.getId());
		if (deleted) {
			if (existing != null && existing.getImage() != null) {
				ImageStorageUtil.deleteIfExists(existing.getImage());
			}
			session.setAttribute("succMsg", "Contact Deleted Successfully..");
		} else {
			session.setAttribute("failMsg", "Unable to delete contact.");
		}
		resp.sendRedirect("viewContact.jsp");
	}
}
