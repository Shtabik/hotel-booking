package com.hotel.servlet;

import com.hotel.dao.ReviewDAO;
import com.hotel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/review")
public class ReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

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
        String hotelIdStr = req.getParameter("hotelId");
        String ratingStr  = req.getParameter("rating");
        String comment    = req.getParameter("comment");
        String fromPage   = req.getParameter("fromPage"); // "hotel" или "bookings"

        try {
            int hotelId = Integer.parseInt(hotelIdStr);
            int rating  = Integer.parseInt(ratingStr);
            if (rating < 1) rating = 1;
            if (rating > 5) rating = 5;

            if (reviewDAO.canReview(hotelId, user.getId())) {
                reviewDAO.create(hotelId, user.getId(), rating, comment);
            }

            // Возвращаем на нужную страницу
            if ("bookings".equals(fromPage)) {
                resp.sendRedirect(req.getContextPath() + "/customer/bookings?reviewDone=1");
            } else {
                resp.sendRedirect(req.getContextPath() + "/hotel?id=" + hotelId + "&reviewDone=1");
            }

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/search");
        }
    }
}