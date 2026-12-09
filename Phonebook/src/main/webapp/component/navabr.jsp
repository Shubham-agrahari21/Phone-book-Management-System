<%@page import="com.security.HtmlUtil"%>
<%@page import="com.entity.User"%>
<nav class="navbar navbar-expand-lg pb-navbar">
  <a class="navbar-brand pb-brand" href="index.jsp">
    <span class="pb-brand-badge"><i class="fas fa-address-book"></i></span>
    <span>PhoneBook<span style="color: var(--accent-mint);">.</span></span>
  </a>

  <button class="navbar-toggler text-white border-0" type="button" data-toggle="collapse" data-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
    <i class="fas fa-bars"></i>
  </button>

  <div class="collapse navbar-collapse" id="navbarSupportedContent">
    <ul class="navbar-nav mr-auto ml-lg-3">
      <li class="nav-item">
        <a class="nav-link pb-nav-link" href="index.jsp"><i class="fas fa-home"></i> Home</a>
      </li>
      <li class="nav-item">
        <a class="nav-link pb-nav-link" href="addContact.jsp"><i class="fas fa-plus-circle"></i> Add Contact</a>
      </li>
      <li class="nav-item">
        <a class="nav-link pb-nav-link" href="viewContact.jsp"><i class="fas fa-layer-group"></i> Directory</a>
      </li>
    </ul>

    <%
      User user = (User) session.getAttribute("user");
      if (user == null) {
    %>
      <div class="d-flex align-items-center" style="gap: 0.6rem;">
        <a href="login.jsp" class="pb-btn-ghost py-2 px-3"><i class="fas fa-sign-in-alt"></i> Login</a>
        <a href="register.jsp" class="pb-btn-primary py-2 px-3"><i class="fas fa-user-plus"></i> Register</a>
      </div>
    <%
      } else {
    %>
      <div class="d-flex align-items-center flex-wrap" style="gap: 0.65rem;">
        <span class="pb-user-pill"><i class="fas fa-user-circle"></i> <%= HtmlUtil.escape(user.getName()) %></span>
        <a data-toggle="modal" data-target="#exampleModalCenter" href="#" class="pb-btn-danger"><i class="fas fa-sign-out-alt"></i> Logout</a>
      </div>
    <%
      }
    %>
  </div>

  <!-- Logout Popup -->
  <div class="modal fade pb-modal" id="exampleModalCenter" tabindex="-1" role="dialog" aria-labelledby="exampleModalCenterTitle" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" role="document">
      <div class="modal-content">
        <div class="modal-header">
          <h5 class="modal-title" id="exampleModalLongTitle"><i class="fas fa-sign-out-alt mr-2" style="color: var(--accent-rose);"></i>Confirm Logout</h5>
          <button type="button" class="close" data-dismiss="modal" aria-label="Close">
            <span aria-hidden="true">&times;</span>
          </button>
        </div>
        <div class="modal-body text-center py-4">
          <p class="mb-3" style="color: var(--text-muted);">Are you sure you want to end your current session?</p>
          <div class="d-flex justify-content-center" style="gap: 0.75rem;">
            <button type="button" class="pb-btn-ghost" data-dismiss="modal">Cancel</button>
            <a href="logout" class="pb-btn-primary">Yes, Logout</a>
          </div>
        </div>
      </div>
    </div>
  </div>
</nav>
