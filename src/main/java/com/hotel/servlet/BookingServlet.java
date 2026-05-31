package com.hotel.servlet;

import com.hotel.dao.BookingDAO;
import com.hotel.dao.RoomDAO;
import com.hotel.model.Booking;
import com.hotel.model.Room;
import com.hotel.model.User;
import com.hotel.util.EmailService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

@WebServlet("/booking")
public class BookingServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final BookingDAO bookingDAO = new BookingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user == null || !"CUSTOMER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String roomIdStr = req.getParameter("roomId");
        String checkIn   = req.getParameter("checkIn");
        String checkOut  = req.getParameter("checkOut");

        if (roomIdStr == null || checkIn == null || checkOut == null
                || checkIn.isBlank() || checkOut.isBlank()) {
            req.setAttribute("error", "Не указаны даты. Вернитесь и выберите даты.");
            req.getRequestDispatcher("/jsp/customer/bookingConfirm.jsp").forward(req, resp);
            return;
        }

        try {
            int roomId = Integer.parseInt(roomIdStr);
            Room room = roomDAO.findById(roomId);
            if (room == null) { resp.sendRedirect(req.getContextPath() + "/search"); return; }

            LocalDate in  = LocalDate.parse(checkIn);
            LocalDate out = LocalDate.parse(checkOut);

            if (!out.isAfter(in)) {
                req.setAttribute("error", "Дата выезда должна быть позже даты заезда.");
                req.setAttribute("room", room);
                req.setAttribute("checkIn", checkIn);
                req.setAttribute("checkOut", checkOut);
                req.getRequestDispatcher("/jsp/customer/bookingConfirm.jsp").forward(req, resp);
                return;
            }

            long nights = ChronoUnit.DAYS.between(in, out);
            BigDecimal total = room.getPricePerNight().multiply(BigDecimal.valueOf(nights));

            req.setAttribute("room", room);
            req.setAttribute("checkIn", checkIn);
            req.setAttribute("checkOut", checkOut);
            req.setAttribute("nights", nights);
            req.setAttribute("total", total);
            req.getRequestDispatcher("/jsp/customer/bookingConfirm.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Ошибка: " + e.getMessage());
            req.getRequestDispatcher("/jsp/customer/bookingConfirm.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user == null || !"CUSTOMER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        req.setCharacterEncoding("UTF-8");
        String roomIdStr = req.getParameter("roomId");
        String checkIn   = req.getParameter("checkIn");
        String checkOut  = req.getParameter("checkOut");

        try {
            int roomId = Integer.parseInt(roomIdStr);
            Room room = roomDAO.findById(roomId);

            if (!roomDAO.isAvailable(roomId, checkIn, checkOut)) {
                req.setAttribute("error", "Номер больше не доступен на выбранные даты.");
                req.setAttribute("room", room);
                req.setAttribute("checkIn", checkIn);
                req.setAttribute("checkOut", checkOut);
                req.getRequestDispatcher("/jsp/customer/bookingConfirm.jsp").forward(req, resp);
                return;
            }

            LocalDate in  = LocalDate.parse(checkIn);
            LocalDate out = LocalDate.parse(checkOut);
            long nights   = ChronoUnit.DAYS.between(in, out);
            BigDecimal total = room.getPricePerNight().multiply(BigDecimal.valueOf(nights));

            Booking booking = new Booking();
            booking.setCustomerId(user.getId());
            booking.setRoomId(roomId);
            booking.setCheckIn(in);
            booking.setCheckOut(out);
            booking.setTotalPrice(total);

            int bookingId = bookingDAO.create(booking);
            booking.setId(bookingId);

            // Отправка email в фоновом потоке (BOOK-4)
            final Room finalRoom = room;
            final User finalUser = user;
            new Thread(() -> EmailService.sendBookingConfirmation(
                    finalUser.getEmail(),
                    booking,
                    finalRoom.getRoomType(),
                    finalRoom.getHotelName(),
                    finalRoom.getRoomNumber()
            )).start();

            resp.sendRedirect(req.getContextPath() + "/customer/bookings?success=" + bookingId);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/search");
        }
    }
}