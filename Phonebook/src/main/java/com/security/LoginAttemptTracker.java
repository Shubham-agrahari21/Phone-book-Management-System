package com.security;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * In-memory sliding lockout tracker for failed login attempts.
 */
public final class LoginAttemptTracker {

	private static final int MAX_ACCOUNT_ATTEMPTS = 5;
	private static final int MAX_IP_ATTEMPTS = 15;
	private static final long LOCK_DURATION_MS = 5 * 60 * 1000L;

	private static final Map<String, AttemptState> ACCOUNT_ATTEMPTS = new ConcurrentHashMap<>();
	private static final Map<String, AttemptState> IP_ATTEMPTS = new ConcurrentHashMap<>();

	private static final class AttemptState {
		int count;
		long lockedUntil;
		long lastAttemptAt;
	}

	private LoginAttemptTracker() {
	}

	public static long getRemainingLockSeconds(String ip, String email) {
		long now = System.currentTimeMillis();
		long accountRem = remainingSecondsForKey(ACCOUNT_ATTEMPTS, accountKey(ip, email), now);
		long ipRem = remainingSecondsForKey(IP_ATTEMPTS, safeIp(ip), now);
		return Math.max(accountRem, ipRem);
	}

	public static void recordFailure(String ip, String email) {
		long now = System.currentTimeMillis();
		increment(ACCOUNT_ATTEMPTS, accountKey(ip, email), MAX_ACCOUNT_ATTEMPTS, now);
		increment(IP_ATTEMPTS, safeIp(ip), MAX_IP_ATTEMPTS, now);
	}

	public static void recordSuccess(String ip, String email) {
		ACCOUNT_ATTEMPTS.remove(accountKey(ip, email));
	}

	private static long remainingSecondsForKey(Map<String, AttemptState> store, String key, long now) {
		AttemptState state = store.get(key);
		if (state == null) {
			return 0;
		}
		synchronized (state) {
			if (state.lockedUntil > now) {
				return (state.lockedUntil - now + 999) / 1000;
			}
			if (state.lockedUntil > 0 && state.lockedUntil <= now) {
				store.remove(key);
			}
			return 0;
		}
	}

	private static void increment(Map<String, AttemptState> store, String key, int maxAttempts, long now) {
		AttemptState state = store.computeIfAbsent(key, k -> new AttemptState());
		synchronized (state) {
			if (state.lastAttemptAt > 0 && (now - state.lastAttemptAt) > LOCK_DURATION_MS) {
				state.count = 0;
				state.lockedUntil = 0;
			}
			state.lastAttemptAt = now;
			state.count++;
			if (state.count >= maxAttempts) {
				state.lockedUntil = now + LOCK_DURATION_MS;
			}
		}
	}

	private static String accountKey(String ip, String email) {
		String normEmail = (email == null) ? "" : email.trim().toLowerCase();
		return safeIp(ip) + "|" + normEmail;
	}

	private static String safeIp(String ip) {
		return (ip == null || ip.trim().isEmpty()) ? "unknown" : ip.trim();
	}
}
