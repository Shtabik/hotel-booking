package com.hotel.dao;

import com.hotel.model.Room;
import com.hotel.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RoomDAO {

    public int create(Room room) {
        String sql = "INSERT INTO rooms (hotel_id, room_number, room_type, price_per_night, max_guests, description) " +
                "VALUES (?,?,?,?,?,?) RETURNING id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, room.getHotelId());
            ps.setString(2, room.getRoomNumber());
            ps.setString(3, room.getRoomType());
            ps.setBigDecimal(4, room.getPricePerNight());
            ps.setInt(5, room.getMaxGuests());
            ps.setString(6, room.getDescription());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }
    public boolean update(Room room) {
        String sql = "UPDATE rooms SET room_number=?, room_type=?, price_per_night=?, " +
                "max_guests=?, description=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, room.getRoomNumber());
            ps.setString(2, room.getRoomType());
            ps.setBigDecimal(3, room.getPricePerNight());
            ps.setInt(4, room.getMaxGuests());
            ps.setString(5, room.getDescription());
            ps.setInt(6, room.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public boolean delete(int roomId) {
        String sql = "DELETE FROM rooms WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public Room findById(int id) {
        String sql = "SELECT r.*, h.name as hotel_name FROM rooms r " +
                "JOIN hotels h ON r.hotel_id = h.id WHERE r.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public List<Room> findByHotel(int hotelId) {
        String sql = "SELECT r.*, h.name as hotel_name FROM rooms r " +
                "JOIN hotels h ON r.hotel_id = h.id WHERE r.hotel_id = ? " +
                "ORDER BY r.room_number";
        List<Room> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    // Доступные номера с фильтрами по типу и сортировкой по цене
    public List<Room> findAvailableByHotel(int hotelId, String checkIn, String checkOut,
                                           int guests, String filterType, String sortPrice) {
        StringBuilder sql = new StringBuilder(
                "SELECT r.*, h.name as hotel_name FROM rooms r " +
                        "JOIN hotels h ON r.hotel_id = h.id " +
                        "WHERE r.hotel_id = ? AND r.max_guests >= ? " +
                        "AND r.id NOT IN (" +
                        "  SELECT room_id FROM bookings " +
                        "  WHERE status = 'CONFIRMED' " +
                        "  AND NOT (check_out <= ?::date OR check_in >= ?::date)" +
                        ") "
        );
        if (filterType != null && !filterType.isBlank()) {
            sql.append("AND LOWER(r.room_type) = LOWER(?) ");
        }
        if ("asc".equals(sortPrice)) {
            sql.append("ORDER BY r.price_per_night ASC");
        } else if ("desc".equals(sortPrice)) {
            sql.append("ORDER BY r.price_per_night DESC");
        } else {
            sql.append("ORDER BY r.room_number");
        }

        List<Room> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            ps.setInt(idx++, hotelId);
            ps.setInt(idx++, guests);
            ps.setString(idx++, checkIn);
            ps.setString(idx++, checkOut);
            if (filterType != null && !filterType.isBlank()) ps.setString(idx++, filterType);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    // Получить уже занятые периоды для конкретного номера (для отображения)
    public List<String> getBookedPeriods(int roomId) {
        String sql = "SELECT check_in, check_out FROM bookings " +
                "WHERE room_id = ? AND status = 'CONFIRMED' AND check_out > CURRENT_DATE " +
                "ORDER BY check_in";
        List<String> periods = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                periods.add(rs.getDate("check_in") + " → " + rs.getDate("check_out"));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return periods;
    }

    public boolean isAvailable(int roomId, String checkIn, String checkOut) {
        String sql = "SELECT COUNT(*) FROM bookings WHERE room_id = ? AND status = 'CONFIRMED' " +
                "AND NOT (check_out <= ?::date OR check_in >= ?::date)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setString(2, checkIn);
            ps.setString(3, checkOut);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) == 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    // Получить уникальные типы номеров отеля (для фильтра)
    public List<String> getRoomTypes(int hotelId) {
        String sql = "SELECT DISTINCT room_type FROM rooms WHERE hotel_id = ? ORDER BY room_type";
        List<String> types = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) types.add(rs.getString("room_type"));
        } catch (SQLException e) { e.printStackTrace(); }
        return types;
    }

    private Room mapRow(ResultSet rs) throws SQLException {
        Room r = new Room();
        r.setId(rs.getInt("id"));
        r.setHotelId(rs.getInt("hotel_id"));
        r.setHotelName(rs.getString("hotel_name"));
        r.setRoomNumber(rs.getString("room_number"));
        r.setRoomType(rs.getString("room_type"));
        r.setPricePerNight(rs.getBigDecimal("price_per_night"));
        r.setMaxGuests(rs.getInt("max_guests"));
        r.setDescription(rs.getString("description"));
        return r;
    }
}