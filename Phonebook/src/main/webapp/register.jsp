<%@page import="com.security.CsrfUtil"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Register — PhoneBook Studio</title>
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
              <span class="pb-hero-chip"><i class="fas fa-lock"></i> Secure Sign-Up</span>
              <h2 class="text-white mb-3">Build your personal contact hub.</h2>
              <p style="color: var(--text-muted); font-size: 0.94rem; line-height: 1.6;">
                Your password is salted and hashed with PBKDF2-HMAC-SHA256 before storage and never kept in plaintext.
              </p>
            </div>
            <div class="pt-4">
              <div class="small" style="color: var(--text-muted);">Already have an account?</div>
              <a href="login.jsp" class="font-weight-bold" style="color: var(--accent-mint);">Sign in instead &rarr;</a>
            </div>
          </div>

          <div class="col-md-7 p-4 p-md-5">
            <h3 class="text-white mb-1">Create Account</h3>
            <p class="mb-4" style="color: var(--text-muted); font-size: 0.92rem;">Use a unique email and a strong password.</p>

            <%
              String sucssMsg = (String) session.getAttribute("sucssMsg");
              String errorMsg = (String) session.getAttribute("errorMsg");
              if (sucssMsg != null) {
            %>
              <div class="pb-alert-success mb-3"><i class="fas fa-check-circle mr-2"></i><%= sucssMsg %></div>
            <%
                session.removeAttribute("sucssMsg");
              }
              if (errorMsg != null) {
            %>
              <div class="pb-alert-danger mb-3"><i class="fas fa-exclamation-circle mr-2"></i><%= errorMsg %></div>
            <%
                session.removeAttribute("errorMsg");
              }
            %>

            <form action="register" method="post" id="registerForm" autocomplete="on">
              <input type="hidden" name="csrfToken" value="<%= csrfToken %>">

              <div class="form-group">
                <label class="pb-label" for="regName">Full Name</label>
                <input name="name" type="text" class="form-control pb-input" id="regName" minlength="2" maxlength="100" placeholder="e.g. Shubham Agrahari" autocomplete="name" required>
              </div>
              <div class="form-group">
                <label class="pb-label" for="regEmail">Email Address</label>
                <input name="email" type="email" class="form-control pb-input" id="regEmail" maxlength="150" placeholder="you@example.com" autocomplete="email" required>
              </div>
              <div class="form-group">
                <label class="pb-label" for="regPassword">Password</label>
                <div class="input-group">
                  <input name="password" type="password" class="form-control pb-input" id="regPassword" minlength="8" maxlength="128" placeholder="Min 8 chars, mixed case, number &amp; symbol" autocomplete="new-password" required>
                  <div class="input-group-append ml-2">
                    <button type="button" class="pb-btn-ghost px-3" onclick="toggleRegPassword('regPassword', this)" title="Show or hide password">
                      <i class="far fa-eye"></i>
                    </button>
                  </div>
                </div>
                <div class="mt-2" style="height: 5px; border-radius: 999px; background: rgba(255,255,255,0.08); overflow: hidden;">
                  <div id="strengthBar" style="height: 100%; width: 0%; transition: width 0.2s ease, background 0.2s ease;"></div>
                </div>
                <div class="small mt-2" id="pwdRules" style="color: var(--text-muted); line-height: 1.5;">
                  Must include: <span id="rLen">8+ chars</span> &middot; <span id="rUp">uppercase</span> &middot; <span id="rLow">lowercase</span> &middot; <span id="rNum">number</span> &middot; <span id="rSym">symbol</span>
                </div>
              </div>
              <div class="form-group mb-4">
                <label class="pb-label" for="regConfirm">Confirm Password</label>
                <input name="confirmPassword" type="password" class="form-control pb-input" id="regConfirm" minlength="8" maxlength="128" placeholder="Re-enter your password" autocomplete="new-password" required>
                <div class="small mt-1 d-none" id="matchHint" style="color: var(--accent-rose);">Passwords do not match.</div>
              </div>
              <button type="submit" class="pb-btn-primary btn-block py-2">
                <i class="fas fa-user-plus"></i> Create Secure Account
              </button>
            </form>
          </div>
        </div>
      </div>
    </div>
  </main>

  <script>
    function toggleRegPassword(inputId, btn) {
      var input = document.getElementById(inputId);
      var icon = btn.querySelector('i');
      if (!input) return;
      var show = input.type === 'password';
      input.type = show ? 'text' : 'password';
      if (icon) icon.className = show ? 'far fa-eye-slash' : 'far fa-eye';
    }

    (function () {
      var pwd = document.getElementById('regPassword');
      var conf = document.getElementById('regConfirm');
      var bar = document.getElementById('strengthBar');
      var hint = document.getElementById('matchHint');

      function mark(id, ok) {
        var el = document.getElementById(id);
        if (el) el.style.color = ok ? '#2dd4bf' : '#94a3b8';
        return ok ? 1 : 0;
      }

      function updateStrength() {
        var v = pwd.value || '';
        var score = 0;
        score += mark('rLen', v.length >= 8);
        score += mark('rUp', /[A-Z]/.test(v));
        score += mark('rLow', /[a-z]/.test(v));
        score += mark('rNum', /[0-9]/.test(v));
        score += mark('rSym', /[^a-zA-Z0-9\s]/.test(v));
        bar.style.width = (score * 20) + '%';
        bar.style.background = score <= 2 ? '#fb7185' : (score <= 4 ? '#f59e0b' : '#2dd4bf');
        checkMatch();
      }

      function checkMatch() {
        if (!conf.value) {
          hint.classList.add('d-none');
          return;
        }
        hint.classList.toggle('d-none', pwd.value === conf.value);
      }

      if (pwd && conf) {
        pwd.addEventListener('input', updateStrength);
        conf.addEventListener('input', checkMatch);
      }
    })();
  </script>

  <%@include file="component/footer.jsp" %>
</body>
</html>
