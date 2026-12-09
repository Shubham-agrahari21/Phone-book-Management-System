<%@page import="com.security.CsrfUtil"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Add Contact — PhoneBook Studio</title>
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
    String csrfToken = CsrfUtil.getOrCreateToken(session);
  %>

  <main class="pb-main d-flex align-items-center">
    <div class="container">
      <div class="pb-card pb-form-shell" style="max-width: 640px;">
        <div class="d-flex align-items-center justify-content-between mb-3">
          <div>
            <span class="pb-hero-chip mb-2"><i class="fas fa-user-plus"></i> New Entry</span>
            <h3 class="text-white mb-0">Add Contact</h3>
          </div>
          <a href="viewContact.jsp" class="pb-btn-ghost py-2 px-3"><i class="fas fa-arrow-left"></i> Directory</a>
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

        <form action="addContact" method="post" enctype="multipart/form-data">
          <input type="hidden" name="csrfToken" value="<%= csrfToken %>">

          <div class="form-group">
            <label class="pb-label">Contact Photo (Optional)</label>
            <div class="pb-photo-picker">
              <div class="pb-photo-preview" id="addPhotoPreview">
                <i class="fas fa-camera"></i>
              </div>
              <div style="min-width: 0; flex: 1;">
                <input type="file" name="photo" id="addPhotoInput" accept="image/png,image/jpeg,image/gif,image/webp" class="form-control-file text-light small">
                <div class="small mt-1" style="color: var(--text-muted);">PNG, JPG, GIF, or WEBP up to 5 MB.</div>
              </div>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group col-md-6">
              <label class="pb-label" for="contactName">Full Name</label>
              <input name="name" type="text" class="form-control pb-input" id="contactName" placeholder="e.g. Aarav Sharma" required>
            </div>
            <div class="form-group col-md-6">
              <label class="pb-label" for="contactPhno">Phone Number</label>
              <input name="phno" type="tel" inputmode="tel" class="form-control pb-input pb-mono" id="contactPhno" placeholder="+91 98765 43210" required>
            </div>
          </div>

          <div class="form-group">
            <label class="pb-label" for="contactEmail">Email Address</label>
            <input name="email" type="email" class="form-control pb-input" id="contactEmail" placeholder="aarav@example.com" required>
          </div>

          <div class="form-group">
            <label class="pb-label" for="contactAbout">About / Notes</label>
            <textarea rows="2" placeholder="Relationship, company, or quick note..." name="about" id="contactAbout" class="form-control pb-input"></textarea>
          </div>

          <div class="pb-social-box mb-4">
            <div class="pb-social-box-title"><i class="fas fa-share-alt"></i> Social Media Information (Optional)</div>
            <div class="form-row">
              <div class="form-group col-md-6 mb-md-2">
                <label class="pb-label" for="addWhatsapp"><i class="fab fa-whatsapp mr-1" style="color: #4ade80;"></i> WhatsApp</label>
                <input name="whatsapp" type="text" class="form-control pb-input" id="addWhatsapp" placeholder="e.g. 919876543210 or wa.me link">
              </div>
              <div class="form-group col-md-6 mb-md-2">
                <label class="pb-label" for="addLinkedin"><i class="fab fa-linkedin mr-1" style="color: #60a5fa;"></i> LinkedIn</label>
                <input name="linkedin" type="text" class="form-control pb-input" id="addLinkedin" placeholder="username or profile URL">
              </div>
              <div class="form-group col-md-6 mb-0">
                <label class="pb-label" for="addInstagram"><i class="fab fa-instagram mr-1" style="color: #f472b6;"></i> Instagram</label>
                <input name="instagram" type="text" class="form-control pb-input" id="addInstagram" placeholder="@handle or profile URL">
              </div>
              <div class="form-group col-md-6 mb-0">
                <label class="pb-label" for="addTwitter"><i class="fab fa-twitter mr-1" style="color: #38bdf8;"></i> X / Twitter</label>
                <input name="twitter" type="text" class="form-control pb-input" id="addTwitter" placeholder="@handle or profile URL">
              </div>
            </div>
          </div>

          <button type="submit" class="pb-btn-primary btn-block py-2">
            <i class="fas fa-save"></i> Save Contact
          </button>
        </form>
      </div>
    </div>
  </main>

  <script>
    (function () {
      var input = document.getElementById('addPhotoInput');
      var preview = document.getElementById('addPhotoPreview');
      if (input && preview) {
        input.addEventListener('change', function () {
          var file = this.files && this.files[0];
          if (!file) {
            preview.innerHTML = '<i class="fas fa-camera"></i>';
            return;
          }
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
