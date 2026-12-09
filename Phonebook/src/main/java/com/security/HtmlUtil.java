package com.security;

/**
 * Minimal HTML escaping and safe social link normalization for JSP templates.
 */
public final class HtmlUtil {

	private HtmlUtil() {
	}

	public static String escape(String input) {
		if (input == null) {
			return "";
		}
		StringBuilder sb = new StringBuilder(input.length());
		for (int i = 0; i < input.length(); i++) {
			char ch = input.charAt(i);
			switch (ch) {
			case '&':
				sb.append("&amp;");
				break;
			case '<':
				sb.append("&lt;");
				break;
			case '>':
				sb.append("&gt;");
				break;
			case '"':
				sb.append("&quot;");
				break;
			case '\'':
				sb.append("&#x27;");
				break;
			default:
				sb.append(ch);
			}
		}
		return sb.toString();
	}

	/**
	 * Builds a safe external https:// URL for social handles/links and rejects unsafe schemes.
	 */
	public static String safeSocialHref(String platform, String rawValue) {
		if (rawValue == null) {
			return "";
		}
		String val = rawValue.trim();
		if (val.isEmpty()) {
			return "";
		}
		String lower = val.toLowerCase();
		if (lower.startsWith("javascript:") || lower.startsWith("data:") || lower.startsWith("vbscript:")) {
			return "";
		}
		if ("whatsapp".equals(platform)) {
			if (lower.startsWith("http://") || lower.startsWith("https://")) {
				return val;
			}
			String digits = val.replaceAll("[^0-9]", "");
			return digits.isEmpty() ? "" : "https://wa.me/" + digits;
		}
		if (lower.startsWith("http://") || lower.startsWith("https://")) {
			return val;
		}
		String handle = val.startsWith("@") ? val.substring(1) : val;
		if ("linkedin".equals(platform)) {
			if (handle.contains("linkedin.com")) {
				return "https://" + handle;
			}
			return "https://www.linkedin.com/in/" + handle;
		}
		if ("instagram".equals(platform)) {
			if (handle.contains("instagram.com")) {
				return "https://" + handle;
			}
			return "https://www.instagram.com/" + handle;
		}
		if ("twitter".equals(platform)) {
			if (handle.contains("x.com") || handle.contains("twitter.com")) {
				return "https://" + handle;
			}
			return "https://x.com/" + handle;
		}
		return "";
	}
}
