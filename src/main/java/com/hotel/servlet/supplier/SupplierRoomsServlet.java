package com.hotel.servlet.supplier;

import com.hotel.dao.HotelDAO;
import com.hotel.dao.ImageDAO;
import com.hotel.dao.RoomDAO;
import com.hotel.model.Hotel;
import com.hotel.model.Room;
import com.hotel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/supplier/rooms")
public class SupplierRoomsServlet extends HttpServlet {

    private final RoomDAO  roomDAO  = new RoomDAO();
    private final HotelDAO hotelDAO = new HotelDAO();
    private final ImageDAO imageDAO = new ImageDAO();

    public static final String[] ROOM_TYPES = {
            "Стандарт", "Улучшенный стандарт", "Делюкс",
            "Семейный", "Люкс", "Апартаменты", "Двухместный"
    };

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;

        int hotelId = Integer.parseInt(req.getParameter("hotelId"));
        Hotel hotel = hotelDAO.findById(hotelId);
        if (hotel == null || hotel.getSupplierId() != user.getId()) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
            return;
        }

        List<Room> rooms = roomDAO.findByHotel(hotelId);

        // Картинки отеля
        List<String[]> hotelImages = imageDAO.getHotelImagesData(hotelId);

        // Картинки каждого номера: Map<roomId, List<[id,filename]>>
        Map<Integer, List<String[]>> roomImages = new HashMap<>();
        for (Room room : rooms) {
            roomImages.put(room.getId(), imageDAO.getRoomImagesData(room.getId()));
        }

        req.setAttribute("hotel",       hotel);
        req.setAttribute("rooms",       rooms);
        req.setAttribute("roomTypes",   ROOM_TYPES);
        req.setAttribute("hotelImages", hotelImages);
        req.setAttribute("roomImages",  roomImages);
        req.getRequestDispatcher("/jsp/supplier/rooms.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;
        req.setCharacterEncoding("UTF-8");

        String action    = req.getParameter("action");
        int    hotelId   = Integer.parseInt(req.getParameter("hotelId"));

        if ("add".equals(action)) {
            Room room = new Room();
            room.setHotelId(hotelId);
            room.setRoomNumber(req.getParameter("roomNumber").trim());
            room.setRoomType(req.getParameter("roomType"));
            room.setPricePerNight(new BigDecimal(req.getParameter("pricePerNight")));
            room.setMaxGuests(Integer.parseInt(req.getParameter("maxGuests")));
            room.setDescription(req.getParameter("description"));
            roomDAO.create(room);
        } else if ("delete".equals(action)) {
            roomDAO.delete(Integer.parseInt(req.getParameter("roomId")));
        }

        resp.sendRedirect(req.getContextPath() + "/supplier/rooms?hotelId=" + hotelId);
    }

    private User getSupplier(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"SUPPLIER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        return user;
    }
}