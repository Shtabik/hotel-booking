package com.hotel.dao;

import com.hotel.model.Booking;
import com.hotel.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    public void autoCompleteExpired() {
        String sql = "UPDATE bookings SET status = 'COMPLETED'::booking_status " +
                "WHERE status = 'CONFIRMED' AND check_out < CURRENT_DATE";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int updated = ps.executeUpdate();
            if (updated > 0) System.out.println("[BOOKING] Автозавершено: " + updated);
        } catch (SQLException e) { e.printStackTrace(); }
    }

    public int create(Booking booking) {
        String sql = "INSERT INTO bookings (customer_id, room_id, check_in, check_out, total_price) " +
                "VALUES (?,?,?,?,?) RETURNING id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, booking.getCustomerId());
            ps.setInt(2, booking.getRoomId());
            ps.setDate(3, Date.valueOf(booking.getCheckIn()));
            ps.setDate(4, Date.valueOf(booking.getCheckOut()));
            ps.setBigDecimal(5, booking.getTotalPrice());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return -1;
    }

    public boolean cancel(int bookingId, int customerId) {
        String sql = "UPDATE bookings SET status = 'CANCELLED'::booking_status " +
                "WHERE id = ? AND customer_id = ? AND status = 'CONFIRMED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            ps.setInt(2, customerId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public Booking findById(int id) {
        String sql = buildSelectSql() + " WHERE b.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public List<Booking> findByCustomer(int customerId) {
        autoCompleteExpired();
        String sql = buildSelectSql() + " WHERE b.customer_id = ? ORDER BY b.created_at DESC";
        List<Booking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Booking> findByHotel(int hotelId) {
        autoCompleteExpired();
        String sql = buildSelectSql() + " WHERE r.hotel_id = ? ORDER BY b.created_at DESC";
        List<Booking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    private String buildSelectSql() {
        return "SELECT b.*, " +
                "u.first_name||' '||u.last_name as customer_name, " +
                "r.room_type, r.room_number, " +
                "h.id as hotel_id, " +          // ← добавлено
                "h.name as hotel_name, " +
                "h.city as hotel_city " +
                "FROM bookings b " +
                "JOIN users u ON b.customer_id = u.id " +
                "JOIN rooms  r ON b.room_id    = r.id " +
                "JOIN hotels h ON r.hotel_id   = h.id";
    }

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setId(rs.getInt("id"));
        b.setCustomerId(rs.getInt("customer_id"));
        b.setCustomerName(rs.getString("customer_name"));
        b.setRoomId(rs.getInt("room_id"));
        b.setRoomType(rs.getString("room_type"));
        b.setRoomNumber(rs.getString("room_number"));
        b.setHotelId(rs.getInt("hotel_id"));       // ← добавлено
        b.setHotelName(rs.getString("hotel_name"));
        b.setHotelCity(rs.getString("hotel_city"));
        b.setCheckIn(rs.getDate("check_in").toLocalDate());
        b.setCheckOut(rs.getDate("check_out").toLocalDate());
        b.setTotalPrice(rs.getBigDecimal("total_price"));
        b.setStatus(rs.getString("status"));
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) b.setCreatedAt(ts.toLocalDateTime());
        return b;
    }
}