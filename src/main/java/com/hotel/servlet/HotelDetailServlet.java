package com.hotel.servlet;

import com.hotel.dao.*;
import com.hotel.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.*;

@WebServlet("/hotel")
public class HotelDetailServlet extends HttpServlet {

    private final HotelDAO  hotelDAO  = new HotelDAO();
    private final RoomDAO   roomDAO   = new RoomDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();
    private final ImageDAO  imageDAO  = new ImageDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String idStr      = req.getParameter("id");
        String checkIn    = req.getParameter("checkIn");
        String checkOut   = req.getParameter("checkOut");
        String guestsStr  = req.getParameter("guests");
        String filterType = req.getParameter("filterType");
        String sortPrice  = req.getParameter("sortPrice");

        try {
            int hotelId = Integer.parseInt(idStr);
            Hotel hotel = hotelDAO.findById(hotelId);

            if (hotel == null || !"ACTIVE".equals(hotel.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/search");
                return;
            }

            List<Room> rooms;
            Map<Integer, List<String>> bookedPeriods = new HashMap<>();

            if (checkIn != null && checkOut != null && !checkIn.isBlank()) {
                int guests = 1;
                try { guests = Integer.parseInt(guestsStr); } catch (Exception ignored) {}
                rooms = roomDAO.findAvailableByHotel(hotelId, checkIn, checkOut,
                        guests, filterType, sortPrice);
            } else {
                rooms = roomDAO.findByHotel(hotelId);
            }

            for (Room room : rooms) {
                List<String> periods = roomDAO.getBookedPeriods(room.getId());
                if (!periods.isEmpty()) bookedPeriods.put(room.getId(), periods);
            }

            // Картинки
            List<String> hotelImages = imageDAO.getHotelImages(hotelId);
            Map<Integer, List<String>> roomImages = new HashMap<>();
            for (Room room : rooms) {
                List<String> imgs = imageDAO.getRoomImages(room.getId());
                if (!imgs.isEmpty()) roomImages.put(room.getId(), imgs);
            }

            List<Review>  reviews   = reviewDAO.findByHotel(hotelId);
            List<String>  roomTypes = roomDAO.getRoomTypes(hotelId);

            HttpSession session = req.getSession(false);
            User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
            boolean canReview = false;
            Review  myReview  = null;
            if (user != null && "CUSTOMER".equals(user.getRole())) {
                canReview = reviewDAO.canReview(hotelId, user.getId());
                myReview  = reviewDAO.findByHotelAndCustomer(hotelId, user.getId());
            }

            req.setAttribute("hotel",        hotel);
            req.setAttribute("rooms",        rooms);
            req.setAttribute("bookedPeriods",bookedPeriods);
            req.setAttribute("roomTypes",    roomTypes);
            req.setAttribute("reviews",      reviews);
            req.setAttribute("canReview",    canReview);
            req.setAttribute("myReview",     myReview);
            req.setAttribute("hotelImages",  hotelImages);
            req.setAttribute("roomImages",   roomImages);
            req.setAttribute("checkIn",      checkIn);
            req.setAttribute("checkOut",     checkOut);
            req.setAttribute("guests",       guestsStr);
            req.setAttribute("filterType",   filterType);
            req.setAttribute("sortPrice",    sortPrice);
            req.getRequestDispatcher("/jsp/hotelDetail.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/search");
        }
    }
}