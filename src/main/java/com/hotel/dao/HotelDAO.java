package com.hotel.dao;

import com.hotel.model.Hotel;
import com.hotel.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class HotelDAO {

    public int create(Hotel hotel) {
        String sql = "INSERT INTO hotels (supplier_id, name, city, address, description, amenities) " +
                "VALUES (?,?,?,?,?,?) RETURNING id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotel.getSupplierId());
            ps.setString(2, hotel.getName());
            ps.setString(3, hotel.getCity());
            ps.setString(4, hotel.getAddress());
            ps.setString(5, hotel.getDescription());
            ps.setString(6, hotel.getAmenities() != null ? hotel.getAmenities() : "");
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    public boolean update(Hotel hotel) {
        String sql = "UPDATE hotels SET name=?, city=?, address=?, description=?, amenities=? " +
                "WHERE id=? AND supplier_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, hotel.getName());
            ps.setString(2, hotel.getCity());
            ps.setString(3, hotel.getAddress());
            ps.setString(4, hotel.getDescription());
            ps.setString(5, hotel.getAmenities() != null ? hotel.getAmenities() : "");
            ps.setInt(6, hotel.getId());
            ps.setInt(7, hotel.getSupplierId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public boolean setStatus(int hotelId, String status) {
        String sql = "UPDATE hotels SET status = ?::hotel_status WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, hotelId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    // Запрос на удаление от поставщика
    public boolean setDeleteRequested(int hotelId, boolean requested) {
        String sql = "UPDATE hotels SET delete_requested = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, requested);
            ps.setInt(2, hotelId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    // Полное удаление отеля (только для администратора)
    public boolean delete(int hotelId) {
        String sql = "DELETE FROM hotels WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    // Проверка активных броней
    public boolean hasActiveBookings(int hotelId) {
        String sql = "SELECT COUNT(*) FROM bookings b " +
                "JOIN rooms r ON b.room_id = r.id " +
                "WHERE r.hotel_id = ? AND b.status = 'CONFIRMED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public Hotel findById(int id) {
        String sql = "SELECT h.*, u.first_name||' '||u.last_name as supplier_name, " +
                "MIN(r.price_per_night) as min_price " +
                "FROM hotels h " +
                "LEFT JOIN users u ON h.supplier_id = u.id " +
                "LEFT JOIN rooms r ON r.hotel_id = h.id " +
                "WHERE h.id = ? GROUP BY h.id, supplier_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public List<Hotel> search(String city, String checkIn, String checkOut,
                              int guests, BigDecimal minPrice, BigDecimal maxPrice,
                              BigDecimal minRating, String[] amenities, String sortPrice) {
        StringBuilder sql = new StringBuilder(
                "SELECT h.*, u.first_name||' '||u.last_name as supplier_name, " +
                        "MIN(r.price_per_night) as min_price " +
                        "FROM hotels h " +
                        "JOIN users u ON h.supplier_id = u.id " +
                        "JOIN rooms r ON r.hotel_id = h.id " +
                        "WHERE h.status = 'ACTIVE' AND h.delete_requested = FALSE " +
                        "AND LOWER(TRIM(h.city)) = LOWER(TRIM(?)) " +
                        "AND r.max_guests >= ? " +
                        "AND r.id NOT IN (" +
                        "  SELECT room_id FROM bookings " +
                        "  WHERE status = 'CONFIRMED' " +
                        "  AND NOT (check_out <= ?::date OR check_in >= ?::date)) "
        );
        if (minPrice  != null) sql.append("AND r.price_per_night >= ? ");
        if (maxPrice  != null) sql.append("AND r.price_per_night <= ? ");
        if (minRating != null) sql.append("AND h.rating >= ? ");
        if (amenities != null) for (String ignored : amenities) sql.append("AND h.amenities LIKE ? ");
        sql.append("GROUP BY h.id, supplier_name ORDER BY h.rating DESC");

        List<Hotel> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            ps.setString(idx++, city);
            ps.setInt(idx++, guests);
            ps.setString(idx++, checkIn);
            ps.setString(idx++, checkOut);
            if (minPrice  != null) ps.setBigDecimal(idx++, minPrice);
            if (maxPrice  != null) ps.setBigDecimal(idx++, maxPrice);
            if (minRating != null) ps.setBigDecimal(idx++, minRating);
            if (amenities != null) for (String a : amenities) ps.setString(idx++, "%" + a + "%");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Hotel> findBySupplier(int supplierId) {
        String sql = "SELECT h.*, u.first_name||' '||u.last_name as supplier_name, " +
                "MIN(r.price_per_night) as min_price " +
                "FROM hotels h JOIN users u ON h.supplier_id = u.id " +
                "LEFT JOIN rooms r ON r.hotel_id = h.id " +
                "WHERE h.supplier_id = ? " +
                "GROUP BY h.id, supplier_name ORDER BY h.created_at DESC";
        List<Hotel> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, supplierId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Hotel> findAll() {
        String sql = "SELECT h.*, u.first_name||' '||u.last_name as supplier_name, " +
                "MIN(r.price_per_night) as min_price " +
                "FROM hotels h JOIN users u ON h.supplier_id = u.id " +
                "LEFT JOIN rooms r ON r.hotel_id = h.id " +
                "GROUP BY h.id, supplier_name ORDER BY h.delete_requested DESC, h.created_at DESC";
        List<Hotel> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    private Hotel mapRow(ResultSet rs) throws SQLException {
        Hotel h = new Hotel();
        h.setId(rs.getInt("id"));
        h.setSupplierId(rs.getInt("supplier_id"));
        h.setSupplierName(rs.getString("supplier_name"));
        h.setName(rs.getString("name"));
        h.setCity(rs.getString("city"));
        h.setAddress(rs.getString("address"));
        h.setDescription(rs.getString("description"));
        BigDecimal rating = rs.getBigDecimal("rating");
        h.setRating(rating != null ? rating : BigDecimal.ZERO);
        h.setStatus(rs.getString("status"));
        h.setAmenities(rs.getString("amenities"));
        try { h.setDeleteRequested(rs.getBoolean("delete_requested")); }
        catch (SQLException ignored) {}
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) h.setCreatedAt(ts.toLocalDateTime());
        BigDecimal minPrice = rs.getBigDecimal("min_price");
        h.setMinPrice(minPrice != null ? minPrice : BigDecimal.ZERO);
        return h;
    }
}