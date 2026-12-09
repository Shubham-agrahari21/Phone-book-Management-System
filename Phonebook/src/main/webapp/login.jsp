<%@page import="com.security.CsrfUtil"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Login — PhoneBook Studio</title>
<%@include file="component/allCss.jsp" %>
</head>
<body class="pb-body">
  <%@include file="component/navabr.jsp" %>
  <%
    String csrfToken = CsrfUtil.getOrCreateToken(session);
  %>

  <main class="pb-main d-flex align-items-center">
    <div class="container">
      <div class="pb-card pb-auth-split">
        <div class="row no-gutters">
          <div class="col-md-5 pb-auth-aside">
            <div>
              <span class="pb-hero-chip"><i class="fas fa-shield-alt"></i> Protected Sign-In</span>
              <h2 class="text-white mb-3">Access your private directory.</h2>
              <p style="color: var(--text-muted); font-size: 0.94rem; line-height: 1.6;">
                Protected with PBKDF2 password hashing, CSRF tokens, session rotation, and brute-force lockout protection.
              </p>
            </div>
            <div class="pt-4">
              <div class="small" style="color: var(--text-muted);">New to PhoneBook?</div>
              <a href="register.jsp" class="font-weight-bold" style="color: var(--accent-mint);">Create an account &rarr;</a>
            </div>
          </div>

          <div class="col-md-7 p-4 p-md-5">
            <h3 class="text-white mb-1">Sign In</h3>
            <p class="mb-4" style="color: var(--text-muted); font-size: 0.92rem;">Enter your registered email and password.</p>

            <%
              String invalidMsg = (String) session.getAttribute("invalidMsg");
              if (invalidMsg != null) {
            %>
              <div class="pb-alert-danger mb-3"><i class="fas fa-exclamation-circle mr-2"></i><%= invalidMsg %></div>
            <%
                session.removeAttribute("invalidMsg");
              }

              String logMsg = (String) session.getAttribute("logMsg");
              if (logMsg != null) {
            %>
              <div class="pb-alert-success mb-3"><i class="fas fa-check-circle mr-2"></i><%= logMsg %></div>
            <%
                session.removeAttribute("logMsg");
              }
            %>

            <form action="LoginServlet" method="post" autocomplete="on">
              <input type="hidden" name="csrfToken" value="<%= csrfToken %>">

              <div class="form-group">
                <label class="pb-label" for="loginEmail">Email Address</label>
                <input name="email" type="email" class="form-control pb-input" id="loginEmail" placeholder="you@example.com" autocomplete="email" required>
              </div>
              <div class="form-group mb-4">
                <label class="pb-label" for="loginPassword">Password</label>
                <div class="input-group">
                  <input name="password" type="password" class="form-control pb-input" id="loginPassword" placeholder="Enter your password" autocomplete="current-password" required>
                  <div class="input-group-append ml-2">
                    <button type="button" class="pb-btn-ghost px-3" onclick="togglePassword('loginPassword', this)" title="Show or hide password">
                      <i class="far fa-eye"></i>
                    </button>
                  </div>
                </div>
              </div>
              <button type="submit" class="pb-btn-primary btn-block py-2">
                <i class="fas fa-sign-in-alt"></i> Login to Directory
              </button>
            </form>
          </div>
        </div>
      </div>
    </div>
  </main>

  <script>
    function togglePassword(inputId, btn) {
      var input = document.getElementById(inputId);
      var icon = btn.querySelector('i');
      if (!input) return;
      var show = input.type === 'password';
      input.type = show ? 'text' : 'password';
      if (icon) icon.className = show ? 'far fa-eye-slash' : 'far fa-eye';
    }
  </script>

  <%@include file="component/footer.jsp" %>
</body>
</html>
