package com.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import java.util.regex.Pattern;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * Password hashing, constant-time verification, and strength validation using PBKDF2-HMAC-SHA256.
 */
public final class PasswordUtil {

	private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
	private static final String PREFIX = "pbkdf2";
	private static final int ITERATIONS = 120000;
	private static final int SALT_BYTES = 16;
	private static final int KEY_BITS = 256;

	private static final SecureRandom SECURE_RANDOM = new SecureRandom();
	private static final Pattern HAS_UPPER = Pattern.compile("[A-Z]");
	private static final Pattern HAS_LOWER = Pattern.compile("[a-z]");
	private static final Pattern HAS_DIGIT = Pattern.compile("[0-9]");
	private static final Pattern HAS_SPECIAL = Pattern.compile("[^a-zA-Z0-9\\s]");

	private PasswordUtil() {
	}

	public static String hashPassword(String plainPassword) {
		if (plainPassword == null) {
			throw new IllegalArgumentException("Password cannot be null");
		}
		byte[] salt = new byte[SALT_BYTES];
		SECURE_RANDOM.nextBytes(salt);
		byte[] hash = deriveKey(plainPassword.toCharArray(), salt, ITERATIONS, KEY_BITS);
		return PREFIX + "$" + ITERATIONS + "$"
				+ Base64.getEncoder().encodeToString(salt) + "$"
				+ Base64.getEncoder().encodeToString(hash);
	}

	public static boolean verifyPassword(String plainPassword, String storedValue) {
		if (plainPassword == null || storedValue == null || storedValue.isEmpty()) {
			return false;
		}
		if (!storedValue.startsWith(PREFIX + "$")) {
			return MessageDigest.isEqual(
					plainPassword.getBytes(StandardCharsets.UTF_8),
					storedValue.getBytes(StandardCharsets.UTF_8));
		}
		String[] parts = storedValue.split("\\$");
		if (parts.length != 4) {
			return false;
		}
		try {
			int iterations = Integer.parseInt(parts[1]);
			if (iterations <= 0) {
				return false;
			}
			byte[] salt = Base64.getDecoder().decode(parts[2]);
			byte[] expectedHash = Base64.getDecoder().decode(parts[3]);
			byte[] actualHash = deriveKey(plainPassword.toCharArray(), salt, iterations, expectedHash.length * 8);
			return MessageDigest.isEqual(actualHash, expectedHash);
		} catch (IllegalArgumentException e) {
			return false;
		}
	}

	public static boolean needsRehash(String storedValue) {
		return storedValue == null || !storedValue.startsWith(PREFIX + "$" + ITERATIONS + "$");
	}

	public static String validateStrength(String password) {
		if (password == null || password.length() < 8) {
			return "Password must be at least 8 characters long.";
		}
		if (password.length() > 128) {
			return "Password must not exceed 128 characters.";
		}
		if (!HAS_UPPER.matcher(password).find()) {
			return "Password must include at least one uppercase letter.";
		}
		if (!HAS_LOWER.matcher(password).find()) {
			return "Password must include at least one lowercase letter.";
		}
		if (!HAS_DIGIT.matcher(password).find()) {
			return "Password must include at least one number.";
		}
		if (!HAS_SPECIAL.matcher(password).find()) {
			return "Password must include at least one special character (e.g. @, #, $, !).";
		}
		return null;
	}

	private static byte[] deriveKey(char[] password, byte[] salt, int iterations, int keyBits) {
		PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, keyBits);
		try {
			SecretKeyFactory skf = SecretKeyFactory.getInstance(ALGORITHM);
			return skf.generateSecret(spec).getEncoded();
		} catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
			throw new IllegalStateException("Password hashing failed", e);
		} finally {
			spec.clearPassword();
		}
	}
}
