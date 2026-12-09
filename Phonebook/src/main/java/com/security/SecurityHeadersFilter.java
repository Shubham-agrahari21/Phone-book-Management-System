package com.security;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Applies defensive HTTP security headers and disables caching on dynamic pages.
 */
@WebFilter("/*")
public class SecurityHeadersFilter implements Filter {

	@Override
	public void init(FilterConfig filterConfig) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		if (request instanceof HttpServletRequest && response instanceof HttpServletResponse) {
			HttpServletRequest req = (HttpServletRequest) request;
			HttpServletResponse resp = (HttpServletResponse) response;

			resp.setHeader("X-Content-Type-Options", "nosniff");
			resp.setHeader("X-Frame-Options", "DENY");
			resp.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
			resp.setHeader("Permissions-Policy", "geolocation=(), microphone=(), camera=()");

			String uri = req.getRequestURI();
			if (uri != null && !uri.contains("/component/") && !uri.contains("/img/")) {
				resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
				resp.setHeader("Pragma", "no-cache");
			}
		}
		chain.doFilter(request, response);
	}

	@Override
	public void destroy() {
	}
}
