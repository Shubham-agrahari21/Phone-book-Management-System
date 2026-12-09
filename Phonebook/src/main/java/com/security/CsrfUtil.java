package com.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Per-session synchronizer CSRF token generation and constant-time validation.
 */
public final class CsrfUtil {

	public static final String SESSION_ATTR = "csrfToken";
	public static final String PARAM_NAME = "csrfToken";
	private static final SecureRandom SECURE_RANDOM = new SecureRandom();

	private CsrfUtil() {
	}

	public static String getOrCreateToken(HttpSession session) {
		if (session == null) {
			return "";
		}
		Object existing = session.getAttribute(SESSION_ATTR);
		if (existing instanceof String && !((String) existing).isEmpty()) {
			return (String) existing;
		}
		return rotateToken(session);
	}

	public static String rotateToken(HttpSession session) {
		byte[] bytes = new byte[32];
		SECURE_RANDOM.nextBytes(bytes);
		String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
		session.setAttribute(SESSION_ATTR, token);
		return token;
	}

	public static boolean isValid(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		if (session == null) {
			return false;
		}
		Object expectedObj = session.getAttribute(SESSION_ATTR);
		String provided = req.getParameter(PARAM_NAME);
		if (!(expectedObj instanceof String) || provided == null || provided.isEmpty()) {
			return false;
		}
		String expected = (String) expectedObj;
		return MessageDigest.isEqual(
				expected.getBytes(StandardCharsets.UTF_8),
				provided.getBytes(StandardCharsets.UTF_8));
	}
}
