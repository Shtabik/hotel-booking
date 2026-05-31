package com.hotel.servlet.supplier;

import com.hotel.dao.HotelDAO;
import com.hotel.dao.ImageDAO;
import com.hotel.model.Hotel;
import com.hotel.model.User;
import com.hotel.util.ImageUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/supplier/hotels")
@MultipartConfig(
        maxFileSize    = 5 * 1024 * 1024,
        maxRequestSize = 20 * 1024 * 1024
)
public class SupplierHotelsServlet extends HttpServlet {

    private final HotelDAO hotelDAO = new HotelDAO();
    private final ImageDAO imageDAO = new ImageDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;
        List<Hotel> hotels = hotelDAO.findBySupplier(user.getId());
        req.setAttribute("hotels", hotels);
        req.getRequestDispatcher("/jsp/supplier/hotels.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        if ("add".equals(action)) {
            String[] selectedAmenities = req.getParameterValues("amenities");
            String amenities = selectedAmenities != null
                    ? String.join(",", selectedAmenities) : "";

            Hotel hotel = new Hotel();
            hotel.setSupplierId(user.getId());
            hotel.setName(req.getParameter("name"));
            hotel.setCity(req.getParameter("city"));
            hotel.setAddress(req.getParameter("address"));
            hotel.setDescription(req.getParameter("description"));
            hotel.setAmenities(amenities);
            int newId = hotelDAO.create(hotel);

            // Сохраняем фотографии если были загружены
            if (newId > 0) {
                for (Part part : req.getParts()) {
                    if (!"photos".equals(part.getName())) continue;
                    if (part.getSize() == 0) continue;
                    if (!ImageUploadUtil.isImage(part)) continue;
                    String filename = ImageUploadUtil.save(part);
                    imageDAO.addHotelImage(newId, filename);
                }
            }

        } else if ("requestDelete".equals(action)) {
            int hotelId = Integer.parseInt(req.getParameter("hotelId"));
            Hotel hotel = hotelDAO.findById(hotelId);
            if (hotel != null && hotel.getSupplierId() == user.getId()) {
                if (!hotelDAO.hasActiveBookings(hotelId)) {
                    hotelDAO.setDeleteRequested(hotelId, true);
                } else {
                    resp.sendRedirect(req.getContextPath()
                            + "/supplier/hotels?error=has_bookings");
                    return;
                }
            }
        }

        resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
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