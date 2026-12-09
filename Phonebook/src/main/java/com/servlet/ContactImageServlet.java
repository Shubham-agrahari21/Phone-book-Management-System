package com.servlet;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.entity.User;
import com.security.ImageStorageUtil;

@WebServlet("/contact-image")
public class ContactImageServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
			return;
		}

		String fileName = req.getParameter("file");
		Path path = ImageStorageUtil.resolveExistingImage(fileName);
		if (path == null) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		String contentType = Files.probeContentType(path);
		if (contentType == null || !contentType.startsWith("image/")) {
			contentType = "application/octet-stream";
		}
		resp.setContentType(contentType);
		resp.setContentLengthLong(Files.size(path));
		resp.setHeader("Cache-Control", "private, max-age=3600");
		Files.copy(path, resp.getOutputStream());
	}
}
