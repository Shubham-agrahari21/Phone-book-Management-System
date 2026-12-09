package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.entity.Contact;

public class ContactDAO {

	private static final String SELECT_COLS = "id, name, email, Phno, about, userid, image, whatsapp, linkedin, instagram, twitter";
	private Connection conn;

	public ContactDAO(Connection conn) {
		super();
		this.conn = conn;
	}

	public boolean saveContact(Contact c) {
		if (conn == null || c == null) {
			return false;
		}
		String sql = "INSERT INTO contact(name, email, Phno, about, userid, image, whatsapp, linkedin, instagram, twitter) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, c.getName());
			ps.setString(2, c.getEmail());
			ps.setString(3, c.getphno());
			ps.setString(4, c.getAbout());
			ps.setInt(5, c.getUserId());
			ps.setString(6, c.getImage());
			ps.setString(7, c.getWhatsapp());
			ps.setString(8, c.getLinkedin());
			ps.setString(9, c.getInstagram());
			ps.setString(10, c.getTwitter());
			return ps.executeUpdate() == 1;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public List<Contact> getAllContact(int uId) {
		List<Contact> list = new ArrayList<>();
		if (conn == null) {
			return list;
		}
		String sql = "SELECT " + SELECT_COLS + " FROM contact WHERE userid = ? ORDER BY id DESC";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, uId);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(mapRow(rs));
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return list;
	}

	public Contact getContactByID(int cid) {
		Contact c = new Contact();
		if (conn == null) {
			return c;
		}
		String sql = "SELECT " + SELECT_COLS + " FROM contact WHERE id = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, cid);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return c;
	}

	public Contact getContactByIDAndUser(int cid, int userId) {
		if (conn == null) {
			return null;
		}
		String sql = "SELECT " + SELECT_COLS + " FROM contact WHERE id = ? AND userid = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, cid);
			ps.setInt(2, userId);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return mapRow(rs);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean updateContact(Contact c) {
		if (conn == null || c == null) {
			return false;
		}
		boolean scopedByUser = c.getUserId() > 0;
		String sql = scopedByUser
				? "UPDATE contact SET name = ?, email = ?, Phno = ?, about = ?, image = ?, whatsapp = ?, linkedin = ?, instagram = ?, twitter = ? WHERE id = ? AND userid = ?"
				: "UPDATE contact SET name = ?, email = ?, Phno = ?, about = ?, image = ?, whatsapp = ?, linkedin = ?, instagram = ?, twitter = ? WHERE id = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, c.getName());
			ps.setString(2, c.getEmail());
			ps.setString(3, c.getphno());
			ps.setString(4, c.getAbout());
			ps.setString(5, c.getImage());
			ps.setString(6, c.getWhatsapp());
			ps.setString(7, c.getLinkedin());
			ps.setString(8, c.getInstagram());
			ps.setString(9, c.getTwitter());
			ps.setInt(10, c.getId());
			if (scopedByUser) {
				ps.setInt(11, c.getUserId());
			}
			return ps.executeUpdate() == 1;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean deleteContactById(int id) {
		if (conn == null) {
			return false;
		}
		String sql = "DELETE FROM contact WHERE id = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, id);
			return ps.executeUpdate() == 1;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean deleteContactByIdAndUser(int id, int userId) {
		if (conn == null) {
			return false;
		}
		String sql = "DELETE FROM contact WHERE id = ? AND userid = ?";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, id);
			ps.setInt(2, userId);
			return ps.executeUpdate() == 1;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	private Contact mapRow(ResultSet rs) throws SQLException {
		Contact c = new Contact();
		c.setId(rs.getInt(1));
		c.setName(rs.getString(2));
		c.setEmail(rs.getString(3));
		c.setPhno(rs.getString(4));
		c.setAbout(rs.getString(5));
		c.setUserId(rs.getInt(6));
		c.setImage(rs.getString(7));
		c.setWhatsapp(rs.getString(8));
		c.setLinkedin(rs.getString(9));
		c.setInstagram(rs.getString(10));
		c.setTwitter(rs.getString(11));
		return c;
	}
}
