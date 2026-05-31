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

@WebServlet("/supplier/edit-hotel")
@MultipartConfig(
        maxFileSize    = 5 * 1024 * 1024,
        maxRequestSize = 20 * 1024 * 1024
)
public class SupplierEditHotelServlet extends HttpServlet {

    private final HotelDAO hotelDAO = new HotelDAO();
    private final ImageDAO imageDAO = new ImageDAO();

    private static final String[] AMENITIES_LIST = {
            "Wi-Fi", "Завтрак", "Бассейн", "Парковка", "Спортзал"
    };

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = getSupplier(req, resp);
        if (user == null) return;

        try {
            int hotelId = Integer.parseInt(req.getParameter("hotelId"));
            Hotel hotel = hotelDAO.findById(hotelId);

            if (hotel == null || hotel.getSupplierId() != user.getId()) {
                resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
                return;
            }

            List<String[]> hotelImages = imageDAO.getHotelImagesData(hotelId);

            req.setAttribute("hotel",        hotel);
            req.setAttribute("hotelImages",  hotelImages);
            req.setAttribute("amenitiesList", AMENITIES_LIST);
            req.getRequestDispatcher("/jsp/supplier/editHotel.jsp").forward(req, resp);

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
        String action    = req.getParameter("action");
        int    hotelId   = Integer.parseInt(req.getParameter("hotelId"));

        Hotel hotel = hotelDAO.findById(hotelId);
        if (hotel == null || hotel.getSupplierId() != user.getId()) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
            return;
        }

        if ("update".equals(action)) {
            // Обновляем данные отеля
            String[] selectedAmenities = req.getParameterValues("amenities");
            String amenities = (selectedAmenities != null)
                    ? String.join(",", selectedAmenities) : "";

            hotel.setName(req.getParameter("name"));
            hotel.setCity(req.getParameter("city"));
            hotel.setAddress(req.getParameter("address"));
            hotel.setDescription(req.getParameter("description"));
            hotel.setAmenities(amenities);
            hotelDAO.update(hotel);
            resp.sendRedirect(req.getContextPath()
                    + "/supplier/edit-hotel?hotelId=" + hotelId + "&saved=1");

        } else if ("uploadImage".equals(action)) {
            // Загружаем фото
            for (Part part : req.getParts()) {
                if (!"files".equals(part.getName())) continue;
                if (part.getSize() == 0) continue;
                if (!ImageUploadUtil.isImage(part)) continue;
                String filename = ImageUploadUtil.save(part);
                imageDAO.addHotelImage(hotelId, filename);
            }
            resp.sendRedirect(req.getContextPath()
                    + "/supplier/edit-hotel?hotelId=" + hotelId + "#photos");

        } else if ("deleteImage".equals(action)) {
            // Удаляем фото
            int imageId = Integer.parseInt(req.getParameter("imageId"));
            String filename = imageDAO.deleteHotelImage(imageId);
            ImageUploadUtil.delete(filename);
            resp.sendRedirect(req.getContextPath()
                    + "/supplier/edit-hotel?hotelId=" + hotelId + "#photos");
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