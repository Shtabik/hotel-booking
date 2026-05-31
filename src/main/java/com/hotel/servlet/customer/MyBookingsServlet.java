package com.hotel.servlet.customer;

import com.hotel.dao.BookingDAO;
import com.hotel.dao.ReviewDAO;
import com.hotel.model.Booking;
import com.hotel.model.Review;
import com.hotel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/customer/bookings")
public class MyBookingsServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final ReviewDAO  reviewDAO  = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user == null || !"CUSTOMER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        List<Booking> bookings = bookingDAO.findByCustomer(user.getId());
        List<Integer> reviewableHotelIds = reviewDAO.getReviewableHotelIds(user.getId());

        // Map: hotelId → уже оставленный отзыв (если есть)
        Map<Integer, Review> customerReviews = reviewDAO.getCustomerReviewsMap(user.getId());

        req.setAttribute("bookings",           bookings);
        req.setAttribute("reviewableHotelIds", reviewableHotelIds);
        req.setAttribute("customerReviews",    customerReviews);
        req.getRequestDispatcher("/jsp/customer/myBookings.jsp").forward(req, resp);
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

        String action       = req.getParameter("action");
        String bookingIdStr = req.getParameter("bookingId");

        if ("cancel".equals(action) && bookingIdStr != null) {
            try {
                bookingDAO.cancel(Integer.parseInt(bookingIdStr), user.getId());
            } catch (NumberFormatException ignored) {}
        }

        resp.sendRedirect(req.getContextPath() + "/customer/bookings");
    }
}