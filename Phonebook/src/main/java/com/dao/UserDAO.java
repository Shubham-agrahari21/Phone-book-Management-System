package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.entity.User;
import com.security.PasswordUtil;

public class UserDAO {
	private Connection conn;

	public UserDAO(Connection conn) {
		super();
		this.conn = conn;
	}

	public boolean emailExists(String email) {
		if (conn == null || email == null) {
			return false;
		}
		String sql = "SELECT 1 FROM user WHERE LOWER(email) = LOWER(?) LIMIT 1";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, email.trim());
			try (ResultSet rs = ps.executeQuery()) {
				return rs.next();
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean userRegister(User u) {
		if (conn == null || u == null) {
			return false;
		}
		boolean f = false;
		String sql = "INSERT INTO user(name, email, password) VALUES(?, ?, ?)";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			String rawPassword = u.getPassword();
			String hashedPassword = (rawPassword != null && rawPassword.startsWith("pbkdf2$"))
					? rawPassword
					: PasswordUtil.hashPassword(rawPassword);

			ps.setString(1, u.getName().trim());
			ps.setString(2, u.getEmail().trim().toLowerCase());
			ps.setString(3, hashedPassword);

			int i = ps.executeUpdate();
			if (i == 1) {
				f = true;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return f;
	}

	public User loginUser(String email, String plainPassword) {
		if (conn == null || email == null || plainPassword == null) {
			return null;
		}
		User matchedUser = null;
		String sql = "SELECT id, name, email, password FROM user WHERE LOWER(email) = LOWER(?)";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, email.trim());
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					int id = rs.getInt("id");
					String name = rs.getString("name");
					String dbEmail = rs.getString("email");
					String storedPassword = rs.getString("password");

					if (PasswordUtil.verifyPassword(plainPassword, storedPassword)) {
						if (PasswordUtil.needsRehash(storedPassword)) {
							upgradePasswordHash(id, plainPassword);
						}
						matchedUser = new User();
						matchedUser.setId(id);
						matchedUser.setName(name);
						matchedUser.setEmail(dbEmail);
						matchedUser.setPassword(null);
						break;
					}
				}
			}
		} catch (Exception ex) {
			ex.printStackTrace();
		}
		return matchedUser;
	}

	private void upgradePasswordHash(int userId, String plainPassword) {
		String sql = "UPDATE user SET password = ? WHERE id = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, PasswordUtil.hashPassword(plainPassword));
			ps.setInt(2, userId);
			ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
