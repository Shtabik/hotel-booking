package com.hotel.dao;

import com.hotel.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ImageDAO {

    // ── Отели ──────────────────────────────────────────

    public boolean addHotelImage(int hotelId, String filename) {
        String sql = "INSERT INTO hotel_images (hotel_id, filename) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ps.setString(2, filename);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public List<String> getHotelImages(int hotelId) {
        String sql = "SELECT filename FROM hotel_images " +
                "WHERE hotel_id = ? ORDER BY uploaded_at";
        List<String> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(rs.getString("filename"));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public String deleteHotelImage(int imageId) {
        String filename = getHotelImageFilename(imageId);
        String sql = "DELETE FROM hotel_images WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return filename;
    }

    public List<int[]> getHotelImagesWithIds(int hotelId) {
        // Возвращает пары [id] — используем отдельный класс
        return new ArrayList<>();
    }

    // Возвращает List of {id, filename}
    public List<String[]> getHotelImagesData(int hotelId) {
        String sql = "SELECT id, filename FROM hotel_images " +
                "WHERE hotel_id = ? ORDER BY uploaded_at";
        List<String[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new String[]{
                        String.valueOf(rs.getInt("id")),
                        rs.getString("filename")
                });
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    private String getHotelImageFilename(int imageId) {
        String sql = "SELECT filename FROM hotel_images WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("filename");
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    // ── Номера ──────────────────────────────────────────

    public boolean addRoomImage(int roomId, String filename) {
        String sql = "INSERT INTO room_images (room_id, filename) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setString(2, filename);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public List<String> getRoomImages(int roomId) {
        String sql = "SELECT filename FROM room_images " +
                "WHERE room_id = ? ORDER BY uploaded_at";
        List<String> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(rs.getString("filename"));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<String[]> getRoomImagesData(int roomId) {
        String sql = "SELECT id, filename FROM room_images " +
                "WHERE room_id = ? ORDER BY uploaded_at";
        List<String[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new String[]{
                        String.valueOf(rs.getInt("id")),
                        rs.getString("filename")
                });
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public String deleteRoomImage(int imageId) {
        String filename = getRoomImageFilename(imageId);
        String sql = "DELETE FROM room_images WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        return filename;
    }

    private String getRoomImageFilename(int imageId) {
        String sql = "SELECT filename FROM room_images WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("filename");
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }
}