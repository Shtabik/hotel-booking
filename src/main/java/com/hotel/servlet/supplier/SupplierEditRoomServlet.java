package com.hotel.servlet.supplier;

import com.hotel.dao.HotelDAO;
import com.hotel.dao.RoomDAO;
import com.hotel.model.Hotel;
import com.hotel.model.Room;
import com.hotel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/supplier/edit-room")
public class SupplierEditRoomServlet extends HttpServlet {

    private final RoomDAO  roomDAO  = new RoomDAO();
    private final HotelDAO hotelDAO = new HotelDAO();

    private static final String[] ROOM_TYPES = {
            "Стандарт", "Улучшенный стандарт", "Делюкс",
            "Семейный", "Люкс", "Апартаменты", "Двухместный"
    };

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;

        try {
            int roomId = Integer.parseInt(req.getParameter("roomId"));
            Room room  = roomDAO.findById(roomId);
            if (room == null) {
                resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
                return;
            }

            // Проверяем что отель принадлежит этому поставщику
            Hotel hotel = hotelDAO.findById(room.getHotelId());
            if (hotel == null || hotel.getSupplierId() != user.getId()) {
                resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
                return;
            }

            req.setAttribute("room",      room);
            req.setAttribute("hotel",     hotel);
            req.setAttribute("roomTypes", ROOM_TYPES);
            req.getRequestDispatcher("/jsp/supplier/editRoom.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;

        req.setCharacterEncoding("UTF-8");
        try {
            int roomId  = Integer.parseInt(req.getParameter("roomId"));
            int hotelId = Integer.parseInt(req.getParameter("hotelId"));

            Room room = roomDAO.findById(roomId);
            Hotel hotel = hotelDAO.findById(hotelId);

            if (room == null || hotel == null || hotel.getSupplierId() != user.getId()) {
                resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
                return;
            }

            room.setRoomNumber(req.getParameter("roomNumber").trim());
            room.setRoomType(req.getParameter("roomType"));
            room.setPricePerNight(new BigDecimal(req.getParameter("pricePerNight")));
            room.setMaxGuests(Integer.parseInt(req.getParameter("maxGuests")));
            room.setDescription(req.getParameter("description"));
            roomDAO.update(room);

            resp.sendRedirect(req.getContextPath()
                    + "/supplier/edit-room?roomId=" + roomId + "&saved=1");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
        }
    }

    private User getSupplier(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"SUPPLIER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        return user;
    }
}