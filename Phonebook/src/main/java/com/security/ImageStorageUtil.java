package com.security;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

import javax.servlet.http.Part;

/**
 * Safe storage and cleanup for uploaded contact profile images.
 */
public final class ImageStorageUtil {

	private static final Set<String> ALLOWED_EXTENSIONS = new HashSet<>(
			Arrays.asList(".png", ".jpg", ".jpeg", ".gif", ".webp"));

	private ImageStorageUtil() {
	}

	public static Path getUploadDir() {
		String custom = System.getProperty("upload.dir");
		File base = (custom != null && !custom.trim().isEmpty())
				? new File(custom.trim())
				: new File(System.getProperty("app.basedir", "."), "uploads/contacts");
		if (!base.exists()) {
			base.mkdirs();
		}
		return base.toPath().toAbsolutePath().normalize();
	}

	/**
	 * Saves an uploaded image Part if present; returns null when no file was chosen.
	 * Throws IllegalArgumentException for unsupported or non-image files.
	 */
	public static String saveContactImage(Part filePart) throws IOException {
		if (filePart == null || filePart.getSize() <= 0) {
			return null;
		}
		String submitted = filePart.getSubmittedFileName();
		if (submitted == null || submitted.trim().isEmpty()) {
			return null;
		}
		String fileNameOnly = Paths.get(submitted).getFileName().toString();
		int dot = fileNameOnly.lastIndexOf('.');
		if (dot < 0) {
			throw new IllegalArgumentException("Please upload a valid image file (PNG, JPG, GIF, or WEBP).");
		}
		String ext = fileNameOnly.substring(dot).toLowerCase();
		String contentType = filePart.getContentType();
		if (!ALLOWED_EXTENSIONS.contains(ext) || contentType == null || !contentType.toLowerCase().startsWith("image/")) {
			throw new IllegalArgumentException("Only PNG, JPG, GIF, and WEBP image files are supported.");
		}

		String storedName = UUID.randomUUID().toString() + ext;
		Path target = getUploadDir().resolve(storedName).normalize();
		try (InputStream in = filePart.getInputStream()) {
			Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
		}
		return storedName;
	}

	public static Path resolveExistingImage(String fileName) {
		if (fileName == null || fileName.trim().isEmpty()) {
			return null;
		}
		String safeName = Paths.get(fileName.trim()).getFileName().toString();
		if (!safeName.equals(fileName.trim())) {
			return null;
		}
		Path uploadDir = getUploadDir();
		Path resolved = uploadDir.resolve(safeName).normalize();
		if (!resolved.startsWith(uploadDir) || !Files.isRegularFile(resolved)) {
			return null;
		}
		return resolved;
	}

	public static void deleteIfExists(String fileName) {
		Path path = resolveExistingImage(fileName);
		if (path != null) {
			try {
				Files.deleteIfExists(path);
			} catch (IOException ignored) {
			}
		}
	}
}
