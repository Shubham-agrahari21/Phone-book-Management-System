# Phonebook Management System

A secure Java Servlet & JSP web application with a MySQL backend for managing user accounts, contacts, profile images, and social media links.

## Links

- **Live Website (GitHub Pages)**: https://shubham-agrahari21.github.io/Phone-book-Management-System/
  - App Home: https://shubham-agrahari21.github.io/Phone-book-Management-System/docs/
  - Register: https://shubham-agrahari21.github.io/Phone-book-Management-System/docs/register.html
  - Login: https://shubham-agrahari21.github.io/Phone-book-Management-System/docs/login.html
  - Directory: https://shubham-agrahari21.github.io/Phone-book-Management-System/docs/viewContact.html
- **GitHub Repository**: https://github.com/Shubham-agrahari21/Phone-book-Management-System
- **Clone URL**: `https://github.com/Shubham-agrahari21/Phone-book-Management-System.git`

> **Note**: The GitHub Pages deployment in `docs/` runs an interactive browser-backed (`localStorage`) demo. The full Java Servlet/JSP + MySQL backend lives in `Phonebook/`.

## Key Features

- **Secure Authentication**: Salted `PBKDF2WithHmacSHA256` password hashing (with automatic legacy password upgrade on login), strong password rules, duplicate email prevention, session fixation rotation, `HttpOnly` cookies, and brute-force login lockout.
- **Defense-in-Depth**: Per-session CSRF tokens on forms, session-scoped contact ownership checks, HTML escaping against XSS, and defensive HTTP security headers (`X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, `Cache-Control`).
- **Custom Midnight Bento-Glass UI**: Responsive directory with live instant search, one-click phone copy, and quick social links.
- **Contact Photo Upload**: Upload PNG, JPG, GIF, or WEBP avatars (up to 5 MB) stored safely outside the web root and served via `/contact-image`.
- **Social Media Information Boxes**: Per-contact WhatsApp, LinkedIn, Instagram, and X/Twitter links plus a project connect box on the home page.

## Project Structure

- `Phonebook/src/main/java/com/conn/DbConnect.java` — JDBC MySQL connection helper
- `Phonebook/src/main/java/com/entity/` — `User` and `Contact` models
- `Phonebook/src/main/java/com/dao/` — `UserDAO` and `ContactDAO`
- `Phonebook/src/main/java/com/security/` — `PasswordUtil`, `CsrfUtil`, `LoginAttemptTracker`, `HtmlUtil`, `ImageStorageUtil`, `SecurityHeadersFilter`
- `Phonebook/src/main/java/com/servlet/` — `RegisterServlet`, `LoginServlet`, `LogoutServlet`, `AddContact`, `EditContact`, `DeleteContact`, `ContactImageServlet`
- `Phonebook/src/main/java/com/server/TomcatLauncher.java` — Embedded Apache Tomcat 9 runner
- `Phonebook/src/main/webapp/` — JSP pages (`index.jsp`, `register.jsp`, `login.jsp`, `addContact.jsp`, `viewContact.jsp`, `editcontact.jsp`)
- `Phonebook/schema.sql` — MySQL database and table schema

## Prerequisites

- JDK 8+ (JDK 17 recommended when running Maven)
- Apache Maven 3.9+
- MySQL Server 8.0+

## Database Setup

1. Run `Phonebook/schema.sql` in MySQL:
   ```sql
   SOURCE Phonebook/schema.sql;
   ```
2. Configure database credentials using environment variables, JVM system properties, or `Phonebook/src/main/resources/db.properties` (copied from `db.properties.example`):
   - `DB_URL` / `-Ddb.url` (default: `jdbc:mysql://localhost:3306/phonebook?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC`)
   - `DB_USER` / `-Ddb.user` (default: `root`)
   - `DB_PASSWORD` / `-Ddb.password` (default: `shubham@123`)

## Build & Run

From `Phonebook/`:

```powershell
# Build WAR package
mvn package

# Run with embedded Tomcat 9 on http://localhost:8080/
mvn compile exec:java
```
