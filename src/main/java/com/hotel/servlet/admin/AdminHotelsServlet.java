package com.hotel.servlet.admin;

import com.hotel.dao.HotelDAO;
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

@WebServlet("/admin/hotels")
public class AdminHotelsServlet extends HttpServlet {

    private final HotelDAO hotelDAO = new HotelDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req, resp)) return;
        List<Hotel> hotels = hotelDAO.findAll();
        req.setAttribute("hotels", hotels);
        req.getRequestDispatcher("/jsp/admin/hotels.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req, resp)) return;

        String action     = req.getParameter("action");
        String hotelIdStr = req.getParameter("hotelId");
        int hotelId = Integer.parseInt(hotelIdStr);

        switch (action) {
            case "approve":
            case "reject":
            case "pending":
                // Смена статуса модерации
                String status = "approve".equals(action) ? "ACTIVE"
                        : "reject".equals(action)  ? "REJECTED" : "PENDING";
                hotelDAO.setStatus(hotelId, status);
                break;

            case "approveDelete":
                // Одобрить удаление — удаляем отель полностью
                hotelDAO.delete(hotelId);
                break;

            case "rejectDelete":
                // Отклонить запрос на удаление — снимаем флаг
                hotelDAO.setDeleteRequested(hotelId, false);
                break;
        }

        resp.sendRedirect(req.getContextPath() + "/admin/hotels");
    }

    private boolean isAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"ADMIN".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return false;
        }
        return true;
    }
}