package com.conn;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

public class DbConnect {

	private static final String DEFAULT_URL = "jdbc:mysql://localhost:3306/phonebook?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
	private static final String DEFAULT_USER = "root";
	private static final String DEFAULT_PASSWORD = "shubham@123";

	private static Connection conn;

	private static String resolveConfig(String sysProp, String envVar, Properties fileProps, String fileKey, String fallback) {
		String value = System.getProperty(sysProp);
		if (value != null && !value.trim().isEmpty()) {
			return value.trim();
		}
		value = System.getenv(envVar);
		if (value != null && !value.trim().isEmpty()) {
			return value.trim();
		}
		if (fileProps != null) {
			value = fileProps.getProperty(fileKey);
			if (value != null && !value.trim().isEmpty()) {
				return value.trim();
			}
		}
		return fallback;
	}

	public static synchronized Connection getConn() {
		try {
			if (conn == null || conn.isClosed()) {
				Properties props = new Properties();
				try (InputStream in = DbConnect.class.getClassLoader().getResourceAsStream("db.properties")) {
					if (in != null) {
						props.load(in);
					}
				} catch (Exception ignored) {
				}

				String url = resolveConfig("db.url", "DB_URL", props, "db.url", DEFAULT_URL);
				String user = resolveConfig("db.user", "DB_USER", props, "db.user", DEFAULT_USER);
				String password = resolveConfig("db.password", "DB_PASSWORD", props, "db.password", DEFAULT_PASSWORD);

				Class.forName("com.mysql.cj.jdbc.Driver");
				conn = DriverManager.getConnection(url, user, password);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return conn;
	}
}
