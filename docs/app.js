(function () {
  var USERS_KEY = 'pb_demo_users_v1';
  var CONTACTS_KEY = 'pb_demo_contacts_v1';
  var SESSION_KEY = 'pb_demo_session_v1';
  var FLASH_KEY = 'pb_demo_flash_v1';
  var LOCK_KEY = 'pb_demo_lock_v1';

  function readJson(key, fallback) {
    try {
      var raw = localStorage.getItem(key);
      return raw ? JSON.parse(raw) : fallback;
    } catch (e) {
      return fallback;
    }
  }

  function writeJson(key, val) {
    localStorage.setItem(key, JSON.stringify(val));
  }

  function escapeHtml(str) {
    if (str == null) return '';
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#x27;');
  }

  function safeSocialHref(platform, rawValue) {
    if (!rawValue) return '';
    var val = rawValue.trim();
    if (!val) return '';
    var lower = val.toLowerCase();
    if (lower.startsWith('javascript:') || lower.startsWith('data:') || lower.startsWith('vbscript:')) {
      return '';
    }
    if (platform === 'whatsapp') {
      if (lower.startsWith('http://') || lower.startsWith('https://')) return val;
      var digits = val.replace(/[^0-9]/g, '');
      return digits ? 'https://wa.me/' + digits : '';
    }
    if (lower.startsWith('http://') || lower.startsWith('https://')) return val;
    var handle = val.startsWith('@') ? val.slice(1) : val;
    if (platform === 'linkedin') {
      return handle.indexOf('linkedin.com') !== -1 ? 'https://' + handle : 'https://www.linkedin.com/in/' + handle;
    }
    if (platform === 'instagram') {
      return handle.indexOf('instagram.com') !== -1 ? 'https://' + handle : 'https://www.instagram.com/' + handle;
    }
    if (platform === 'twitter') {
      return (handle.indexOf('x.com') !== -1 || handle.indexOf('twitter.com') !== -1) ? 'https://' + handle : 'https://x.com/' + handle;
    }
    return '';
  }

  async function hashWithSalt(password, saltHex) {
    if (!saltHex) {
      var arr = new Uint8Array(16);
      window.crypto.getRandomValues(arr);
      saltHex = Array.from(arr).map(function (b) { return b.toString(16).padStart(2, '0'); }).join('');
    }
    var enc = new TextEncoder();
    var data = enc.encode(saltHex + ':' + password);
    var digest = await window.crypto.subtle.digest('SHA-256', data);
    var hashHex = Array.from(new Uint8Array(digest)).map(function (b) { return b.toString(16).padStart(2, '0'); }).join('');
    return 'sha256$' + saltHex + '$' + hashHex;
  }

  async function verifyPassword(password, stored) {
    if (!stored || !stored.startsWith('sha256$')) return false;
    var parts = stored.split('$');
    if (parts.length !== 3) return false;
    var recomputed = await hashWithSalt(password, parts[1]);
    return recomputed === stored;
  }

  function validatePasswordStrength(pwd) {
    if (!pwd || pwd.length < 8) return 'Password must be at least 8 characters long.';
    if (pwd.length > 128) return 'Password must not exceed 128 characters.';
    if (!/[A-Z]/.test(pwd)) return 'Password must include at least one uppercase letter.';
    if (!/[a-z]/.test(pwd)) return 'Password must include at least one lowercase letter.';
    if (!/[0-9]/.test(pwd)) return 'Password must include at least one number.';
    if (!/[^a-zA-Z0-9\s]/.test(pwd)) return 'Password must include at least one special character (e.g. @, #, $, !).';
    return null;
  }

  function setFlash(type, msg) {
    writeJson(FLASH_KEY, { type: type, msg: msg });
  }

  function consumeFlash(containerId) {
    var box = document.getElementById(containerId);
    if (!box) return;
    var flash = readJson(FLASH_KEY, null);
    localStorage.removeItem(FLASH_KEY);
    if (!flash || !flash.msg) return;
    var cls = flash.type === 'success' ? 'pb-alert-success' : 'pb-alert-danger';
    var icon = flash.type === 'success' ? 'fa-check-circle' : 'fa-exclamation-circle';
    box.innerHTML = '<div class="' + cls + ' mb-3"><i class="fas ' + icon + ' mr-2"></i>' + escapeHtml(flash.msg) + '</div>';
  }

  function getSessionUser() {
    return readJson(SESSION_KEY, null);
  }

  function getUserContacts(userId) {
    return readJson(CONTACTS_KEY, []).filter(function (c) { return c.userId === userId; });
  }

  function renderNavAndFooter() {
    var navHost = document.getElementById('pbNavHost');
    var footerHost = document.getElementById('pbFooterHost');
    var user = getSessionUser();

    if (navHost) {
      var authHtml = !user
        ? '<div class="d-flex align-items-center" style="gap: 0.6rem;">'
          + '<a href="login.html" class="pb-btn-ghost py-2 px-3"><i class="fas fa-sign-in-alt"></i> Login</a>'
          + '<a href="register.html" class="pb-btn-primary py-2 px-3"><i class="fas fa-user-plus"></i> Register</a>'
          + '</div>'
        : '<div class="d-flex align-items-center flex-wrap" style="gap: 0.65rem;">'
          + '<span class="pb-user-pill"><i class="fas fa-user-circle"></i> ' + escapeHtml(user.name) + '</span>'
          + '<a data-toggle="modal" data-target="#exampleModalCenter" href="#" class="pb-btn-danger"><i class="fas fa-sign-out-alt"></i> Logout</a>'
          + '</div>';

      navHost.innerHTML =
        '<nav class="navbar navbar-expand-lg pb-navbar">'
        + '<a class="navbar-brand pb-brand" href="index.html">'
        + '<span class="pb-brand-badge"><i class="fas fa-address-book"></i></span>'
        + '<span>PhoneBook<span style="color: var(--accent-mint);">.</span></span>'
        + '</a>'
        + '<button class="navbar-toggler text-white border-0" type="button" data-toggle="collapse" data-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">'
        + '<i class="fas fa-bars"></i>'
        + '</button>'
        + '<div class="collapse navbar-collapse" id="navbarSupportedContent">'
        + '<ul class="navbar-nav mr-auto ml-lg-3">'
        + '<li class="nav-item"><a class="nav-link pb-nav-link" href="index.html"><i class="fas fa-home"></i> Home</a></li>'
        + '<li class="nav-item"><a class="nav-link pb-nav-link" href="addContact.html"><i class="fas fa-plus-circle"></i> Add Contact</a></li>'
        + '<li class="nav-item"><a class="nav-link pb-nav-link" href="viewContact.html"><i class="fas fa-layer-group"></i> Directory</a></li>'
        + '</ul>'
        + authHtml
        + '</div>'
        + '<div class="modal fade pb-modal" id="exampleModalCenter" tabindex="-1" role="dialog" aria-hidden="true">'
        + '<div class="modal-dialog modal-dialog-centered" role="document">'
        + '<div class="modal-content">'
        + '<div class="modal-header">'
        + '<h5 class="modal-title"><i class="fas fa-sign-out-alt mr-2" style="color: var(--accent-rose);"></i>Confirm Logout</h5>'
        + '<button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>'
        + '</div>'
        + '<div class="modal-body text-center py-4">'
        + '<p class="mb-3" style="color: var(--text-muted);">Are you sure you want to end your current session?</p>'
        + '<div class="d-flex justify-content-center" style="gap: 0.75rem;">'
        + '<button type="button" class="pb-btn-ghost" data-dismiss="modal">Cancel</button>'
        + '<button type="button" id="confirmLogoutBtn" class="pb-btn-primary">Yes, Logout</button>'
        + '</div></div></div></div></div>'
        + '</nav>';

      var logoutBtn = document.getElementById('confirmLogoutBtn');
      if (logoutBtn) {
        logoutBtn.addEventListener('click', function () {
          localStorage.removeItem(SESSION_KEY);
          setFlash('success', 'Logged out securely.');
          window.location.href = 'login.html';
        });
      }
    }

    if (footerHost) {
      footerHost.innerHTML =
        '<footer class="pb-footer mt-auto">'
        + '<div class="container d-flex flex-column flex-md-row align-items-center justify-content-between" style="gap: 0.5rem;">'
        + '<div><strong class="text-white">PhoneBook<span style="color: var(--accent-mint);">.</span></strong>'
        + '<span class="ml-2">Personal Contact Studio (GitHub Pages Demo)</span></div>'
        + '<div>Developed &amp; designed by <span class="text-white">Shubham Agrahari, Rajat, Prakhar, Rudra1, Rudra2</span></div>'
        + '</div></footer>';
    }
  }

  function requireAuth() {
    var user = getSessionUser();
    if (!user) {
      setFlash('danger', 'Login Please...');
      window.location.href = 'login.html';
      return null;
    }
    return user;
  }

  function readImageAsDataUrl(fileInput) {
    return new Promise(function (resolve, reject) {
      var file = fileInput && fileInput.files && fileInput.files[0];
      if (!file) return resolve(null);
      if (!file.type || !file.type.startsWith('image/')) {
        return reject(new Error('Only PNG, JPG, GIF, and WEBP image files are supported.'));
      }
      if (file.size > 5 * 1024 * 1024) {
        return reject(new Error('Image must be 5 MB or smaller.'));
      }
      var reader = new FileReader();
      reader.onload = function (e) { resolve(e.target.result); };
      reader.onerror = function () { reject(new Error('Failed to read image file.')); };
      reader.readAsDataURL(file);
    });
  }

  window.PhoneBookApp = {
    escapeHtml: escapeHtml,
    safeSocialHref: safeSocialHref,
    hashWithSalt: hashWithSalt,
    verifyPassword: verifyPassword,
    validatePasswordStrength: validatePasswordStrength,
    setFlash: setFlash,
    consumeFlash: consumeFlash,
    getSessionUser: getSessionUser,
    requireAuth: requireAuth,
    readJson: readJson,
    writeJson: writeJson,
    USERS_KEY: USERS_KEY,
    CONTACTS_KEY: CONTACTS_KEY,
    SESSION_KEY: SESSION_KEY,
    LOCK_KEY: LOCK_KEY,
    getUserContacts: getUserContacts,
    readImageAsDataUrl: readImageAsDataUrl,
    initPage: renderNavAndFooter,
    seedDemoAccount: async function () {
      var users = readJson(USERS_KEY, []);
      var demoEmail = 'demo@phonebook.app';
      var demoUser = users.find(function (u) { return u.email === demoEmail; });
      if (!demoUser) {
        var pwdHash = await hashWithSalt('Demo@1234');
        demoUser = { id: Date.now(), name: 'Shubham Demo', email: demoEmail, passwordHash: pwdHash };
        users.push(demoUser);
        writeJson(USERS_KEY, users);

        var contacts = readJson(CONTACTS_KEY, []);
        contacts.push(
          {
            id: Date.now() + 1,
            userId: demoUser.id,
            name: 'Aarav Sharma',
            email: 'aarav@example.com',
            phno: '+91 98765 43210',
            about: 'Product Designer',
            image: '',
            whatsapp: '919876543210',
            linkedin: 'aarav-sharma',
            instagram: '@aarav.design',
            twitter: '@aarav_ui'
          },
          {
            id: Date.now() + 2,
            userId: demoUser.id,
            name: 'Priya Verma',
            email: 'priya@example.com',
            phno: '+91 91234 56789',
            about: 'Backend Engineer',
            image: '',
            whatsapp: '919123456789',
            linkedin: 'priya-verma',
            instagram: '',
            twitter: '@priya_dev'
          }
        );
        writeJson(CONTACTS_KEY, contacts);
      }
      writeJson(SESSION_KEY, { id: demoUser.id, name: demoUser.name, email: demoUser.email });
      window.location.href = 'viewContact.html';
    }
  };
})();
