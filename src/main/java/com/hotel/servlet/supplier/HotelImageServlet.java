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

@WebServlet("/supplier/hotel-images")
@MultipartConfig(
        maxFileSize    = 5 * 1024 * 1024,   // 5 МБ на файл
        maxRequestSize = 20 * 1024 * 1024   // 20 МБ на запрос
)
public class HotelImageServlet extends HttpServlet {

    private final ImageDAO imageDAO = new ImageDAO();
    private final HotelDAO hotelDAO = new HotelDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"SUPPLIER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action    = req.getParameter("action");
        String hotelIdStr = req.getParameter("hotelId");
        int hotelId = Integer.parseInt(hotelIdStr);

        // Проверяем что отель принадлежит этому поставщику
        Hotel hotel = hotelDAO.findById(hotelId);
        if (hotel == null || hotel.getSupplierId() != user.getId()) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
            return;
        }

        if ("upload".equals(action)) {
            // Загружаем все выбранные файлы
            for (Part part : req.getParts()) {
                if (!"files".equals(part.getName())) continue;
                if (part.getSize() == 0) continue;
                if (!ImageUploadUtil.isImage(part)) continue;

                String filename = ImageUploadUtil.save(part);
                imageDAO.addHotelImage(hotelId, filename);
            }

        } else if ("delete".equals(action)) {
            int imageId = Integer.parseInt(req.getParameter("imageId"));
            String filename = imageDAO.deleteHotelImage(imageId);
            ImageUploadUtil.delete(filename);
        }

        resp.sendRedirect(req.getContextPath()
                + "/supplier/rooms?hotelId=" + hotelId + "#hotel-images");
    }
}