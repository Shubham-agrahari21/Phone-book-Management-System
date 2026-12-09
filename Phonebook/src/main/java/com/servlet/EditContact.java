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

@WebServlet("/update")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class EditContact extends HttpServlet {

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

		int cid;
		try {
			cid = Integer.parseInt(req.getParameter("cid"));
		} catch (NumberFormatException e) {
			session.setAttribute("failMsg", "Invalid contact reference.");
			resp.sendRedirect("viewContact.jsp");
			return;
		}

		if (!CsrfUtil.isValid(req)) {
			session.setAttribute("failMsg", "Security validation failed. Please refresh and try again.");
			resp.sendRedirect("editcontact.jsp?cid=" + cid);
			return;
		}

		ContactDAO dao = new ContactDAO(DbConnect.getConn());
		Contact existing = dao.getContactByIDAndUser(cid, user.getId());
		if (existing == null) {
			session.setAttribute("failMsg", "Contact not found.");
			resp.sendRedirect("viewContact.jsp");
			return;
		}

		String currentImage = existing.getImage();
		String newImage = null;
		boolean removePhoto = "true".equals(req.getParameter("removePhoto"));
		try {
			Part photoPart = req.getPart("photo");
			newImage = ImageStorageUtil.saveContactImage(photoPart);
		} catch (IllegalArgumentException ex) {
			session.setAttribute("failMsg", ex.getMessage());
			resp.sendRedirect("editcontact.jsp?cid=" + cid);
			return;
		}

		String finalImage = currentImage;
		if (newImage != null) {
			finalImage = newImage;
		} else if (removePhoto) {
			finalImage = null;
		}

		Contact c = new Contact();
		c.setId(cid);
		c.setUserId(user.getId());
		c.setName(cleanParam(req.getParameter("name")));
		c.setEmail(cleanParam(req.getParameter("email")));
		c.setPhno(cleanParam(req.getParameter("phno")));
		c.setAbout(cleanParam(req.getParameter("about")));
		c.setImage(finalImage);
		c.setWhatsapp(cleanParam(req.getParameter("whatsapp")));
		c.setLinkedin(cleanParam(req.getParameter("linkedin")));
		c.setInstagram(cleanParam(req.getParameter("instagram")));
		c.setTwitter(cleanParam(req.getParameter("twitter")));

		boolean updated = dao.updateContact(c);
		if (updated) {
			if ((newImage != null || removePhoto) && currentImage != null && !currentImage.equals(finalImage)) {
				ImageStorageUtil.deleteIfExists(currentImage);
			}
			session.setAttribute("succMsg", "Your Contact Updated..");
			resp.sendRedirect("viewContact.jsp");
		} else {
			if (newImage != null) {
				ImageStorageUtil.deleteIfExists(newImage);
			}
			session.setAttribute("failMsg", "Unable to update contact.");
			resp.sendRedirect("editcontact.jsp?cid=" + cid);
		}
	}
}
