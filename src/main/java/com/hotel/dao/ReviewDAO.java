package com.hotel.dao;

import com.hotel.model.Review;
import com.hotel.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ReviewDAO {

    public boolean create(int hotelId, int customerId, int rating, String comment) {
        String sql = "INSERT INTO reviews (hotel_id, customer_id, rating, comment) " +
                "VALUES (?,?,?,?) ON CONFLICT (hotel_id, customer_id) DO UPDATE " +
                "SET rating=EXCLUDED.rating, comment=EXCLUDED.comment, created_at=NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ps.setInt(2, customerId);
            ps.setInt(3, rating);
            ps.setString(4, comment);
            ps.executeUpdate();
            updateHotelRating(conn, hotelId);
            return true;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    private void updateHotelRating(Connection conn, int hotelId) throws SQLException {
        String sql = "UPDATE hotels SET rating = " +
                "(SELECT COALESCE(ROUND(AVG(rating)::numeric,1), 0) " +
                " FROM reviews WHERE hotel_id = ?) WHERE id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ps.setInt(2, hotelId);
            ps.executeUpdate();
        }
    }

    public List<Review> findByHotel(int hotelId) {
        String sql = "SELECT r.*, u.first_name||' '||u.last_name as customer_name " +
                "FROM reviews r JOIN users u ON r.customer_id = u.id " +
                "WHERE r.hotel_id = ? ORDER BY r.created_at DESC";
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    // Все отзывы клиента: Map<hotelId, Review>
    public Map<Integer, Review> getCustomerReviewsMap(int customerId) {
        String sql = "SELECT r.*, u.first_name||' '||u.last_name as customer_name " +
                "FROM reviews r JOIN users u ON r.customer_id = u.id " +
                "WHERE r.customer_id = ?";
        Map<Integer, Review> map = new HashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Review rev = mapRow(rs);
                map.put(rev.getHotelId(), rev);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return map;
    }

    public boolean canReview(int hotelId, int customerId) {
        String sql = "SELECT COUNT(*) FROM bookings b " +
                "JOIN rooms r ON b.room_id = r.id " +
                "WHERE r.hotel_id = ? AND b.customer_id = ? " +
                "AND b.status != 'CANCELLED' AND b.check_in <= CURRENT_DATE";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ps.setInt(2, customerId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public Review findByHotelAndCustomer(int hotelId, int customerId) {
        String sql = "SELECT r.*, u.first_name||' '||u.last_name as customer_name " +
                "FROM reviews r JOIN users u ON r.customer_id = u.id " +
                "WHERE r.hotel_id = ? AND r.customer_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ps.setInt(2, customerId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public List<Integer> getReviewableHotelIds(int customerId) {
        String sql = "SELECT DISTINCT h.id FROM bookings b " +
                "JOIN rooms r ON b.room_id = r.id " +
                "JOIN hotels h ON r.hotel_id = h.id " +
                "WHERE b.customer_id = ? AND b.status != 'CANCELLED' " +
                "AND b.check_in <= CURRENT_DATE";
        List<Integer> ids = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) ids.add(rs.getInt(1));
        } catch (SQLException e) { e.printStackTrace(); }
        return ids;
    }

    private Review mapRow(ResultSet rs) throws SQLException {
        Review rev = new Review();
        rev.setId(rs.getInt("id"));
        rev.setHotelId(rs.getInt("hotel_id"));
        rev.setCustomerId(rs.getInt("customer_id"));
        rev.setRating(rs.getInt("rating"));
        rev.setComment(rs.getString("comment"));
        rev.setCustomerName(rs.getString("customer_name"));
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) rev.setCreatedAt(ts.toLocalDateTime());
        return rev;
    }
}