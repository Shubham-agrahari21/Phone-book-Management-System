<%@page import="com.security.HtmlUtil"%>
<%@page import="java.util.List"%>
<%@page import="com.entity.Contact"%>
<%@page import="com.dao.ContactDAO"%>
<%@page import="com.conn.DbConnect"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Directory — PhoneBook Studio</title>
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

    ContactDAO dao = new ContactDAO(DbConnect.getConn());
    List<Contact> contactList = dao.getAllContact(user.getId());
    int totalContacts = (contactList != null) ? contactList.size() : 0;
  %>

  <main class="pb-main">
    <div class="container">
      <div class="pb-toolbar">
        <div>
          <span class="pb-hero-chip mb-2"><i class="fas fa-address-card"></i> <%= totalContacts %> Saved Contact<%= totalContacts == 1 ? "" : "s" %></span>
          <h2 class="text-white mb-0">Contact Directory</h2>
        </div>

        <div class="d-flex flex-wrap align-items-center" style="gap: 0.75rem; flex: 1 1 auto; justify-content: flex-end;">
          <div class="pb-search-wrap">
            <i class="fas fa-search"></i>
            <input type="text" id="contactSearch" class="form-control pb-input pb-search-input" placeholder="Search name, phone, email, social, note...">
          </div>
          <a href="addContact.jsp" class="pb-btn-primary">
            <i class="fas fa-plus"></i> Add Contact
          </a>
        </div>
      </div>

      <%
        String succMsg = (String) session.getAttribute("succMsg");
        String failMsg = (String) session.getAttribute("failMsg");
        if (succMsg != null) {
      %>
        <div class="pb-alert-success mb-4"><i class="fas fa-check-circle mr-2"></i><%= succMsg %></div>
      <%
          session.removeAttribute("succMsg");
        }
        if (failMsg != null) {
      %>
        <div class="pb-alert-danger mb-4"><i class="fas fa-exclamation-circle mr-2"></i><%= failMsg %></div>
      <%
          session.removeAttribute("failMsg");
        }
      %>

      <% if (totalContacts == 0) { %>
        <div class="pb-card p-5 text-center">
          <div class="pb-tile-icon pb-icon-mint mx-auto mb-3" style="width: 58px; height: 58px; font-size: 1.4rem;">
            <i class="fas fa-address-book"></i>
          </div>
          <h4 class="text-white mb-2">Your directory is empty</h4>
          <p class="mb-4" style="color: var(--text-muted);">Start building your personal phonebook by adding your first contact with photo &amp; social links.</p>
          <a href="addContact.jsp" class="pb-btn-primary"><i class="fas fa-plus-circle"></i> Add First Contact</a>
        </div>
      <% } else { %>
        <div class="pb-contact-grid" id="contactGrid">
          <%
            String[] avatarGradients = {
              "linear-gradient(135deg, #2dd4bf, #0ea5e9)",
              "linear-gradient(135deg, #818cf8, #c084fc)",
              "linear-gradient(135deg, #f59e0b, #fb7185)",
              "linear-gradient(135deg, #34d399, #10b981)"
            };
            int idx = 0;
            for (Contact c : contactList) {
              String rawName = c.getName() != null ? c.getName().trim() : "";
              String rawPhno = c.getphno() != null ? c.getphno().trim() : "";
              String rawEmail = c.getEmail() != null ? c.getEmail().trim() : "";
              String rawAbout = c.getAbout() != null ? c.getAbout().trim() : "";
              String rawImg = c.getImage() != null ? c.getImage().trim() : "";

              String waHref = HtmlUtil.safeSocialHref("whatsapp", c.getWhatsapp());
              String liHref = HtmlUtil.safeSocialHref("linkedin", c.getLinkedin());
              String igHref = HtmlUtil.safeSocialHref("instagram", c.getInstagram());
              String twHref = HtmlUtil.safeSocialHref("twitter", c.getTwitter());

              String name = HtmlUtil.escape(rawName);
              String phno = HtmlUtil.escape(rawPhno);
              String email = HtmlUtil.escape(rawEmail);
              String about = HtmlUtil.escape(rawAbout);
              String initial = HtmlUtil.escape(rawName.isEmpty() ? "?" : rawName.substring(0, 1).toUpperCase());
              String gradient = avatarGradients[idx % avatarGradients.length];
              idx++;

              String searchText = (rawName + " " + rawPhno + " " + rawEmail + " " + rawAbout + " "
                  + (c.getWhatsapp() != null ? c.getWhatsapp() : "") + " "
                  + (c.getLinkedin() != null ? c.getLinkedin() : "") + " "
                  + (c.getInstagram() != null ? c.getInstagram() : "") + " "
                  + (c.getTwitter() != null ? c.getTwitter() : "")).toLowerCase();
          %>
            <article class="pb-contact-card" data-search="<%= HtmlUtil.escape(searchText) %>">
              <div>
                <div class="d-flex align-items-center mb-3" style="gap: 0.85rem;">
                  <% if (!rawImg.isEmpty()) { %>
                    <img src="contact-image?file=<%= HtmlUtil.escape(rawImg) %>" alt="<%= name %>" class="pb-avatar-img">
                  <% } else { %>
                    <div class="pb-avatar" style="background: <%= gradient %>;"><%= initial %></div>
                  <% } %>
                  <div style="min-width: 0;">
                    <h5 class="text-white mb-0 text-truncate"><%= name %></h5>
                    <span class="small" style="color: var(--text-muted);">Contact #<%= c.getId() %></span>
                  </div>
                </div>

                <div class="pb-meta-row justify-content-between">
                  <div class="d-flex align-items-center" style="gap: 0.6rem;">
                    <i class="fas fa-phone-alt"></i>
                    <a href="tel:<%= phno %>" class="pb-mono text-white text-decoration-none"><%= phno %></a>
                  </div>
                  <button type="button" class="pb-copy-btn" title="Copy phone number" data-phone="<%= phno %>" onclick="copyPhone(this.getAttribute('data-phone'), this)">
                    <i class="far fa-copy"></i>
                  </button>
                </div>

                <div class="pb-meta-row">
                  <i class="fas fa-envelope"></i>
                  <a href="mailto:<%= email %>" style="color: #cbd5e1;"><%= email %></a>
                </div>

                <% if (!about.isEmpty()) { %>
                  <div class="pb-about-chip">
                    <i class="fas fa-sticky-note mr-1" style="color: var(--accent-amber);"></i> <%= about %>
                  </div>
                <% } %>

                <% if (!waHref.isEmpty() || !liHref.isEmpty() || !igHref.isEmpty() || !twHref.isEmpty()) { %>
                  <div class="pb-social-pills">
                    <% if (!waHref.isEmpty()) { %>
                      <a href="<%= HtmlUtil.escape(waHref) %>" target="_blank" rel="noopener noreferrer" class="pb-social-pill pb-social-wa">
                        <i class="fab fa-whatsapp"></i> WhatsApp
                      </a>
                    <% } %>
                    <% if (!liHref.isEmpty()) { %>
                      <a href="<%= HtmlUtil.escape(liHref) %>" target="_blank" rel="noopener noreferrer" class="pb-social-pill pb-social-li">
                        <i class="fab fa-linkedin"></i> LinkedIn
                      </a>
                    <% } %>
                    <% if (!igHref.isEmpty()) { %>
                      <a href="<%= HtmlUtil.escape(igHref) %>" target="_blank" rel="noopener noreferrer" class="pb-social-pill pb-social-ig">
                        <i class="fab fa-instagram"></i> Instagram
                      </a>
                    <% } %>
                    <% if (!twHref.isEmpty()) { %>
                      <a href="<%= HtmlUtil.escape(twHref) %>" target="_blank" rel="noopener noreferrer" class="pb-social-pill pb-social-tw">
                        <i class="fab fa-twitter"></i> X
                      </a>
                    <% } %>
                  </div>
                <% } %>
              </div>

              <div class="d-flex align-items-center mt-3 pt-3" style="gap: 0.6rem; border-top: 1px solid var(--border-subtle);">
                <a href="editcontact.jsp?cid=<%= c.getId() %>" class="pb-btn-ghost flex-fill py-2">
                  <i class="fas fa-pen"></i> Edit
                </a>
                <a href="delete?cid=<%= c.getId() %>" class="pb-btn-danger flex-fill py-2">
                  <i class="fas fa-trash-alt"></i> Delete
                </a>
              </div>
            </article>
          <%
            }
          %>
        </div>

        <div id="noSearchMatches" class="pb-card p-5 text-center d-none mt-3">
          <h5 class="text-white mb-1">No matching contacts</h5>
          <p class="mb-0" style="color: var(--text-muted);">Try a different name, phone number, social handle, or keyword.</p>
        </div>
      <% } %>
    </div>
  </main>

  <script>
    (function () {
      var searchInput = document.getElementById('contactSearch');
      var grid = document.getElementById('contactGrid');
      var emptyBox = document.getElementById('noSearchMatches');
      if (searchInput && grid) {
        searchInput.addEventListener('input', function () {
          var q = this.value.trim().toLowerCase();
          var cards = grid.querySelectorAll('.pb-contact-card');
          var visible = 0;
          cards.forEach(function (card) {
            var haystack = card.getAttribute('data-search') || '';
            var match = haystack.indexOf(q) !== -1;
            card.style.display = match ? 'flex' : 'none';
            if (match) visible++;
          });
          if (emptyBox) {
            emptyBox.classList.toggle('d-none', visible > 0);
          }
        });
      }
    })();

    function copyPhone(num, btn) {
      if (!navigator.clipboard) return;
      navigator.clipboard.writeText(num).then(function () {
        var icon = btn.querySelector('i');
        if (icon) {
          icon.className = 'fas fa-check';
          setTimeout(function () { icon.className = 'far fa-copy'; }, 1200);
        }
      });
    }
  </script>

  <%@include file="component/footer.jsp" %>
</body>
</html>
