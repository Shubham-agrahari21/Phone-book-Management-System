<%@page import="com.security.HtmlUtil"%>
<%@page import="java.util.List"%>
<%@page import="com.entity.Contact"%>
<%@page import="com.dao.ContactDAO"%>
<%@page import="com.entity.User"%>
<%@page import="com.conn.DbConnect"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>PhoneBook Studio — Smart Contact Directory</title>
<%@include file="component/allCss.jsp" %>
</head>
<body class="pb-body">
  <%@include file="component/navabr.jsp" %>

  <main class="pb-main">
    <div class="container">
      <%
        int savedCount = 0;
        if (user != null) {
          ContactDAO homeDao = new ContactDAO(DbConnect.getConn());
          List<Contact> homeContacts = homeDao.getAllContact(user.getId());
          if (homeContacts != null) {
            savedCount = homeContacts.size();
          }
        }
      %>

      <section class="pb-card pb-hero-card">
        <div class="row align-items-center">
          <div class="col-lg-7 mb-4 mb-lg-0 pr-lg-4">
            <span class="pb-hero-chip">
              <i class="fas fa-bolt"></i>
              <% if (user != null) { %>
                Signed in as <%= HtmlUtil.escape(user.getName()) %> &middot; <%= savedCount %> saved contact<%= savedCount == 1 ? "" : "s" %>
              <% } else { %>
                Personal Contact Studio &middot; Fast &amp; Organized
              <% } %>
            </span>

            <h1 class="pb-hero-title">
              Every important connection, <span class="pb-gradient-text">styled &amp; searchable.</span>
            </h1>
            <p class="mb-4" style="color: var(--text-muted); font-size: 1.05rem; line-height: 1.65; max-width: 560px;">
              Keep your personal and professional network organized in a private, distraction-free directory with instant filtering, quick copy, and clean editing.
            </p>

            <div class="d-flex flex-wrap align-items-center" style="gap: 0.85rem;">
              <% if (user != null) { %>
                <a href="viewContact.jsp" class="pb-btn-primary">
                  <i class="fas fa-layer-group"></i> Open Directory (<%= savedCount %>)
                </a>
                <a href="addContact.jsp" class="pb-btn-ghost">
                  <i class="fas fa-plus-circle"></i> Add New Contact
                </a>
              <% } else { %>
                <a href="register.jsp" class="pb-btn-primary">
                  <i class="fas fa-user-plus"></i> Create Free Account
                </a>
                <a href="login.jsp" class="pb-btn-ghost">
                  <i class="fas fa-sign-in-alt"></i> Sign In
                </a>
              <% } %>
            </div>
          </div>

          <div class="col-lg-5">
            <div class="pb-hero-visual">
              <img src="img/imresizer-1733583396353.jpg" alt="Phonebook Directory Preview">
              <div class="pb-hero-overlay">
                <div class="d-flex align-items-center justify-content-between mb-2">
                  <span class="badge badge-pill px-3 py-2" style="background: rgba(45, 212, 191, 0.2); color: #99f6e4; border: 1px solid rgba(45, 212, 191, 0.35);">
                    <i class="fas fa-shield-alt mr-1"></i> Private Vault
                  </span>
                  <span class="pb-mono" style="color: var(--accent-amber); font-size: 0.84rem;">MySQL Synced</span>
                </div>
                <h5 class="mb-1 text-white">Instant Contact Recall</h5>
                <p class="mb-0" style="color: var(--text-muted); font-size: 0.88rem;">
                  Search by name, number, email, or notes the moment you need to reach someone.
                </p>
              </div>
            </div>
          </div>
        </div>
      </section>

      <section class="pb-bento-grid">
        <div class="pb-bento-tile">
          <div class="pb-tile-icon pb-icon-mint"><i class="fas fa-search"></i></div>
          <h5 class="text-white mb-2">Live Instant Filter</h5>
          <p class="mb-0" style="color: var(--text-muted); font-size: 0.9rem;">
            Filter your saved contacts in real time across names, phone numbers, emails, and notes.
          </p>
        </div>
        <div class="pb-bento-tile">
          <div class="pb-tile-icon pb-icon-indigo"><i class="fas fa-copy"></i></div>
          <h5 class="text-white mb-2">One-Tap Number Copy</h5>
          <p class="mb-0" style="color: var(--text-muted); font-size: 0.9rem;">
            Copy phone numbers to your clipboard or initiate calls straight from any contact card.
          </p>
        </div>
        <div class="pb-bento-tile">
          <div class="pb-tile-icon pb-icon-amber"><i class="fas fa-user-lock"></i></div>
          <h5 class="text-white mb-2">Account Scoped Data</h5>
          <p class="mb-0" style="color: var(--text-muted); font-size: 0.9rem;">
            Every contact entry, photo, and social profile is isolated to your signed-in account.
          </p>
        </div>
      </section>

      <section class="pb-card pb-connect-box">
        <div class="d-flex flex-column flex-md-row align-items-md-center justify-content-between mb-3" style="gap: 0.5rem;">
          <div>
            <span class="pb-hero-chip mb-2"><i class="fas fa-share-alt"></i> Social Media &amp; Contact Information</span>
            <h4 class="text-white mb-0">Connect With PhoneBook Studio</h4>
          </div>
          <span class="small" style="color: var(--text-muted);">Project channels &amp; quick support links</span>
        </div>

        <div class="pb-connect-grid">
          <a href="https://github.com/Shubham-agrahari21/Phone-book-Management-System" target="_blank" rel="noopener noreferrer" class="pb-connect-item">
            <span class="pb-connect-icon pb-social-gh"><i class="fab fa-github"></i></span>
            <div>
              <div class="font-weight-bold small">GitHub</div>
              <div class="small" style="color: var(--text-muted);">Shubham-agrahari21</div>
            </div>
          </a>

          <a href="https://www.linkedin.com/" target="_blank" rel="noopener noreferrer" class="pb-connect-item">
            <span class="pb-connect-icon pb-social-li"><i class="fab fa-linkedin"></i></span>
            <div>
              <div class="font-weight-bold small">LinkedIn</div>
              <div class="small" style="color: var(--text-muted);">Professional Network</div>
            </div>
          </a>

          <a href="https://www.instagram.com/" target="_blank" rel="noopener noreferrer" class="pb-connect-item">
            <span class="pb-connect-icon pb-social-ig"><i class="fab fa-instagram"></i></span>
            <div>
              <div class="font-weight-bold small">Instagram</div>
              <div class="small" style="color: var(--text-muted);">Updates &amp; Highlights</div>
            </div>
          </a>

          <a href="https://x.com/" target="_blank" rel="noopener noreferrer" class="pb-connect-item">
            <span class="pb-connect-icon pb-social-tw"><i class="fab fa-twitter"></i></span>
            <div>
              <div class="font-weight-bold small">X / Twitter</div>
              <div class="small" style="color: var(--text-muted);">Announcements</div>
            </div>
          </a>

          <a href="mailto:shubhamagrahari722@gmail.com" class="pb-connect-item">
            <span class="pb-connect-icon" style="color: var(--accent-mint);"><i class="fas fa-envelope"></i></span>
            <div style="min-width: 0;">
              <div class="font-weight-bold small">Email Support</div>
              <div class="small text-truncate" style="color: var(--text-muted);">shubhamagrahari722@gmail.com</div>
            </div>
          </a>
        </div>
      </section>
    </div>
  </main>

  <%@include file="component/footer.jsp" %>
</body>
</html>
