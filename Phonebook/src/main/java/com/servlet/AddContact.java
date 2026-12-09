package com.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.conn.DbConnect;
import com.dao.ContactDAO;
import com.entity.Contact;
import com.entity.User;
import com.security.CsrfUtil;
import com.security.ImageStorageUtil;

@WebServlet("/addContact")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class AddContact extends HttpServlet {

	private static String cleanParam(String val) {
		return val == null ? "" : val.trim();
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			session.setAttribute("invalidMsg", "Login Please...");
			resp.sendRedirect("login.jsp");
			return;
		}

		if (!CsrfUtil.isValid(req)) {
			session.setAttribute("failMsg", "Security validation failed. Please refresh and try again.");
			resp.sendRedirect("addContact.jsp");
			return;
		}

		String name = cleanParam(req.getParameter("name"));
		String email = cleanParam(req.getParameter("email"));
		String phno = cleanParam(req.getParameter("phno"));
		String about = cleanParam(req.getParameter("about"));
		String whatsapp = cleanParam(req.getParameter("whatsapp"));
		String linkedin = cleanParam(req.getParameter("linkedin"));
		String instagram = cleanParam(req.getParameter("instagram"));
		String twitter = cleanParam(req.getParameter("twitter"));

		if (name.isEmpty() || email.isEmpty() || phno.isEmpty()) {
			session.setAttribute("failMsg", "Name, email, and phone number are required.");
			resp.sendRedirect("addContact.jsp");
			return;
		}

		String savedImage = null;
		try {
			Part photoPart = req.getPart("photo");
			savedImage = ImageStorageUtil.saveContactImage(photoPart);
		} catch (IllegalArgumentException ex) {
			session.setAttribute("failMsg", ex.getMessage());
			resp.sendRedirect("addContact.jsp");
			return;
		}

		Contact c = new Contact(name, email, phno, about, user.getId());
		c.setImage(savedImage);
		c.setWhatsapp(whatsapp);
		c.setLinkedin(linkedin);
		c.setInstagram(instagram);
		c.setTwitter(twitter);

		ContactDAO dao = new ContactDAO(DbConnect.getConn());
		boolean saved = dao.saveContact(c);
		if (saved) {
			session.setAttribute("succMsg", "Your Contact Saved..");
		} else {
			ImageStorageUtil.deleteIfExists(savedImage);
			session.setAttribute("failMsg", "Something wrong on server..");
		}
		resp.sendRedirect("addContact.jsp");
	}
}
