package com.hotel.servlet.supplier;

import com.hotel.dao.BookingDAO;
import com.hotel.dao.HotelDAO;
import com.hotel.model.Booking;
import com.hotel.model.Hotel;
import com.hotel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/supplier/bookings")
public class SupplierBookingsServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final HotelDAO hotelDAO = new HotelDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user == null || !"SUPPLIER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String hotelIdStr = req.getParameter("hotelId");
        try {
            int hotelId = Integer.parseInt(hotelIdStr);
            Hotel hotel = hotelDAO.findById(hotelId);

            if (hotel == null || hotel.getSupplierId() != user.getId()) {
                resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
                return;
            }

            List<Booking> bookings = bookingDAO.findByHotel(hotelId);
            req.setAttribute("hotel", hotel);
            req.setAttribute("bookings", bookings);
            req.getRequestDispatcher("/jsp/supplier/bookings.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
        }
    }
}