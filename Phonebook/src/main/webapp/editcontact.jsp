<%@page import="com.security.CsrfUtil"%>
<%@page import="com.security.HtmlUtil"%>
<%@page import="com.entity.Contact"%>
<%@page import="com.conn.DbConnect"%>
<%@page import="com.dao.ContactDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit Contact — PhoneBook Studio</title>
<%@include file="component/allCss.jsp" %>
</head>
<body class="pb-body">
  <%@include file="component/navabr.jsp" %>
  <%
    if (user == null) {
      session.setAttribute("invalidMsg", "Login Please...");
      response.sendRedirect("login.jsp");
      return;
    }

    int cid;
    try {
      cid = Integer.parseInt(request.getParameter("cid"));
    } catch (NumberFormatException e) {
      session.setAttribute("failMsg", "Invalid contact reference.");
      response.sendRedirect("viewContact.jsp");
      return;
    }

    ContactDAO dao = new ContactDAO(DbConnect.getConn());
    Contact c = dao.getContactByIDAndUser(cid, user.getId());
    if (c == null) {
      session.setAttribute("failMsg", "Contact not found.");
      response.sendRedirect("viewContact.jsp");
      return;
    }

    String csrfToken = CsrfUtil.getOrCreateToken(session);
    String name = HtmlUtil.escape(c.getName());
    String email = HtmlUtil.escape(c.getEmail());
    String phno = HtmlUtil.escape(c.getphno());
    String about = HtmlUtil.escape(c.getAbout());
    String image = c.getImage() != null ? c.getImage().trim() : "";
    String whatsapp = HtmlUtil.escape(c.getWhatsapp());
    String linkedin = HtmlUtil.escape(c.getLinkedin());
    String instagram = HtmlUtil.escape(c.getInstagram());
    String twitter = HtmlUtil.escape(c.getTwitter());
  %>

  <main class="pb-main d-flex align-items-center">
    <div class="container">
      <div class="pb-card pb-form-shell" style="max-width: 640px;">
        <div class="d-flex align-items-center justify-content-between mb-3">
          <div>
            <span class="pb-hero-chip mb-2"><i class="fas fa-pen"></i> Update Entry #<%= cid %></span>
            <h3 class="text-white mb-0">Edit Contact</h3>
          </div>
          <a href="viewContact.jsp" class="pb-btn-ghost py-2 px-3"><i class="fas fa-arrow-left"></i> Back</a>
        </div>

        <%
          String succMsg = (String) session.getAttribute("succMsg");
          String failMsg = (String) session.getAttribute("failMsg");
          if (succMsg != null) {
        %>
          <div class="pb-alert-success mb-3"><i class="fas fa-check-circle mr-2"></i><%= succMsg %></div>
        <%
            session.removeAttribute("succMsg");
          }
          if (failMsg != null) {
        %>
          <div class="pb-alert-danger mb-3"><i class="fas fa-exclamation-circle mr-2"></i><%= failMsg %></div>
        <%
            session.removeAttribute("failMsg");
          }
        %>

        <form action="update" method="post" enctype="multipart/form-data">
          <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
          <input type="hidden" name="cid" value="<%= cid %>">

          <div class="form-group">
            <label class="pb-label">Contact Photo</label>
            <div class="pb-photo-picker">
              <div class="pb-photo-preview" id="editPhotoPreview">
                <% if (!image.isEmpty()) { %>
                  <img src="contact-image?file=<%= HtmlUtil.escape(image) %>" alt="<%= name %>">
                <% } else { %>
                  <i class="fas fa-camera"></i>
                <% } %>
              </div>
              <div style="min-width: 0; flex: 1;">
                <input type="file" name="photo" id="editPhotoInput" accept="image/png,image/jpeg,image/gif,image/webp" class="form-control-file text-light small">
                <% if (!image.isEmpty()) { %>
                  <div class="form-check mt-2">
                    <input class="form-check-input" type="checkbox" name="removePhoto" value="true" id="removePhotoCheck">
                    <label class="form-check-label small" for="removePhotoCheck" style="color: var(--text-muted);">Remove current photo</label>
                  </div>
                <% } else { %>
                  <div class="small mt-1" style="color: var(--text-muted);">PNG, JPG, GIF, or WEBP up to 5 MB.</div>
                <% } %>
              </div>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group col-md-6">
              <label class="pb-label" for="editName">Full Name</label>
              <input value="<%= name %>" name="name" type="text" class="form-control pb-input" id="editName" placeholder="Enter Name" required>
            </div>
            <div class="form-group col-md-6">
              <label class="pb-label" for="editPhno">Phone Number</label>
              <input value="<%= phno %>" name="phno" type="tel" inputmode="tel" class="form-control pb-input pb-mono" id="editPhno" required>
            </div>
          </div>

          <div class="form-group">
            <label class="pb-label" for="editEmail">Email Address</label>
            <input value="<%= email %>" name="email" type="email" class="form-control pb-input" id="editEmail" placeholder="Enter Email" required>
          </div>

          <div class="form-group">
            <label class="pb-label" for="editAbout">About / Notes</label>
            <textarea rows="2" placeholder="Enter About" name="about" id="editAbout" class="form-control pb-input"><%= about %></textarea>
          </div>

          <div class="pb-social-box mb-4">
            <div class="pb-social-box-title"><i class="fas fa-share-alt"></i> Social Media Information</div>
            <div class="form-row">
              <div class="form-group col-md-6 mb-md-2">
                <label class="pb-label" for="editWhatsapp"><i class="fab fa-whatsapp mr-1" style="color: #4ade80;"></i> WhatsApp</label>
                <input value="<%= whatsapp %>" name="whatsapp" type="text" class="form-control pb-input" id="editWhatsapp" placeholder="e.g. 919876543210 or wa.me link">
              </div>
              <div class="form-group col-md-6 mb-md-2">
                <label class="pb-label" for="editLinkedin"><i class="fab fa-linkedin mr-1" style="color: #60a5fa;"></i> LinkedIn</label>
                <input value="<%= linkedin %>" name="linkedin" type="text" class="form-control pb-input" id="editLinkedin" placeholder="username or profile URL">
              </div>
              <div class="form-group col-md-6 mb-0">
                <label class="pb-label" for="editInstagram"><i class="fab fa-instagram mr-1" style="color: #f472b6;"></i> Instagram</label>
                <input value="<%= instagram %>" name="instagram" type="text" class="form-control pb-input" id="editInstagram" placeholder="@handle or profile URL">
              </div>
              <div class="form-group col-md-6 mb-0">
                <label class="pb-label" for="editTwitter"><i class="fab fa-twitter mr-1" style="color: #38bdf8;"></i> X / Twitter</label>
                <input value="<%= twitter %>" name="twitter" type="text" class="form-control pb-input" id="editTwitter" placeholder="@handle or profile URL">
              </div>
            </div>
          </div>

          <button type="submit" class="pb-btn-primary btn-block py-2">
            <i class="fas fa-check"></i> Update Contact
          </button>
        </form>
      </div>
    </div>
  </main>

  <script>
    (function () {
      var input = document.getElementById('editPhotoInput');
      var preview = document.getElementById('editPhotoPreview');
      if (input && preview) {
        input.addEventListener('change', function () {
          var file = this.files && this.files[0];
          if (!file) return;
          var reader = new FileReader();
          reader.onload = function (e) {
            preview.innerHTML = '<img src="' + e.target.result + '" alt="Preview">';
          };
          reader.readAsDataURL(file);
        });
      }
    })();
  </script>

  <%@include file="component/footer.jsp" %>
</body>
</html>
